#!/usr/bin/env bash
# A09 → B09 E13 证据包自检
set -u
cd "$(dirname "$0")"

PY=$(command -v python3 || command -v python || true)
fail=0
ok()  { printf 'PASS  %s\n' "$1"; }
bad() { printf 'FAIL  %s\n' "$1"; fail=1; }

# 1. 清单
if [ -f SHA256SUMS ] && sha256sum -c SHA256SUMS >/dev/null 2>&1; then
  ok "SHA256SUMS 清单"
else
  bad "SHA256SUMS 清单不一致"
fi

# 2. A09 项目包
tmp=$(mktemp -d)
if git clone -q a09-project/a09-project.bundle "$tmp/repo" 2>/dev/null; then
  ok "A09 bundle 可克隆"
  for c in 0ef512bc6b3b4b4363045deb13033b2f7e28e692 62770bc46cf558cbbf5858bfc327ba04b7c8da42; do
    git -C "$tmp/repo" cat-file -e "$c^{commit}" 2>/dev/null && ok "A09 提交 $c" || bad "A09 提交 $c 缺失"
  done
  if git -C "$tmp/repo" ls-tree 62770bc46cf558cbbf5858bfc327ba04b7c8da42 | grep -q 'main.c'; then
    ok "A09 target 含 main.c"
  else
    bad "A09 target 缺 main.c"
  fi
else
  bad "A09 bundle 无法克隆"
fi
rm -rf "$tmp"

cand=$(sha256sum a09-project/candidate.Dockerfile | cut -d' ' -f1)
[ "$cand" = "584e5a98463d399c07a71fc8b8f3826e0369c4b773e825b3a1fb44b52b3bc521" ] \
  && ok "候选 Dockerfile SHA-256" || bad "候选 Dockerfile SHA-256 不符"

# 3. E11-A 证据
if [ -n "$PY" ]; then
  "$PY" - <<'PYCODE'
import json, sys
r = json.load(open("e11a-241250014-b09-01/result.json", encoding="utf-8"))
assert r["status"] == "SUCCEEDED", r["status"]
assert r["job_id"] == "job-ace292da47774b658471105065363628"
assert r["trace_id"] == "trace-84ba1bf910864f74bc9c42ea3368920e"
assert r["base_commit"].startswith("30ffe4c") and r["target_commit"].startswith("a7e3b64")
inc = json.load(open("e11a-241250014-b09-01/incremental-check.json", encoding="utf-8"))
f = [(x["type"], x["target"], x["dependency"]) for x in inc["data"]["findings"]]
assert ("MISSING", "main.o", "extra.h") in f, f
assert inc["data"]["refreshed"] == ["main.o", "helper.o"], inc["data"]["refreshed"]
img = json.load(open("e11a-241250014-b09-01/image.json", encoding="utf-8"))[0]
assert img["Id"] == "sha256:8820cd5a108e532a3a908e069f0a98e06f17e071234862b5a4d9cf9ed2513e03", img["Id"]
PYCODE
  [ $? -eq 0 ] && ok "E11-A 结果与镜像 ID" || bad "E11-A 结果校验失败"

  # 4. C1–C8
  "$PY" - <<'PYCODE'
import json
s = json.load(open("c1-c8-b09-a7e3b64/summary.json", encoding="utf-8"))
assert s["all_passed"] is True, s["all_passed"]
assert s["source_unchanged"] is True
assert sorted(s["cases"]) == [f"C{i}" for i in range(1, 9)], sorted(s["cases"])
assert all(c["status"] == "PASS" for c in s["cases"].values())
PYCODE
  [ $? -eq 0 ] && ok "C1–C8 全部 PASS" || bad "C1–C8 汇总校验失败"
else
  bad "缺少 python，解释器校验跳过"
fi

# 5. 关键文件
for f in README.md TARGET-1829fa2-UNAVAILABLE.md a09-project/SCOPE.md \
         c1-c8-b09-a7e3b64/summary.json c1-c8-b09-a7e3b64/source-state.json \
         e11a-241250014-b09-01/full-check.json e11a-241250014-b09-01/incremental-check.json \
         e11a-241250014-b09-01/image.json; do
  [ -f "$f" ] && ok "存在 $f" || bad "缺失 $f"
done

# 6. 反向执行证据（2026-12-06）
PYBIN=$(command -v python3 || command -v python || true)
if [ -n "$PYBIN" ]; then
  "$PYBIN" - <<'PYCODE'
import json
e11 = json.load(open("reverse-20261206/e11-a/result.json", encoding="utf-8"))
assert e11["status"] == "SUCCEEDED", e11["status"]
assert e11["job_id"] == "job-03ba411144124c39a9113ea3a4f765a9"
assert [s["name"] for s in e11["stages"]] == ["full-check", "incremental-check"]
e12 = json.load(open("reverse-20261206/e12/result.json", encoding="utf-8"))
assert e12["status"] == "SUCCEEDED", e12["status"]
assert [s["name"] for s in e12["stages"]] == ["draft", "full-check", "incremental-check", "repair", "recheck"]
v = json.load(open("reverse-20261206/e12/validation/validation.json", encoding="utf-8"))
assert v["accepted"] and all(v["checks"].values()), v
c = json.load(open("reverse-20261206/c1-c8/summary.json", encoding="utf-8"))
assert c["all_passed"] is True and c["source_unchanged"] is True
assert all(x["status"] == "PASS" for x in c["cases"].values())
PYCODE
  [ $? -eq 0 ] && ok "反向执行结果（E11-A/E12/C1–C8）" || bad "反向执行结果校验失败"
else
  bad "缺少 python，反向结果校验跳过"
fi

echo
if [ "$fail" -eq 0 ]; then echo "ALL CHECKS PASSED"; else echo "SOME CHECKS FAILED"; fi
exit "$fail"
