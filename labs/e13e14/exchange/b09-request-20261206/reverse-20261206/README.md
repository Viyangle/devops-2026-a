# A09 对 B09 交换项目的反向执行证据（2026-12-06）

按 B09 `e13/exchange-b09/` 的口径 B 执行：`course` profile，base `c1df3fe91dbde25cc466a73278b7c8490151a473` →
target `fd712bafa8403f6073bed6297b4bf999b0b3de98`，预期输出 `12`。

- 执行人：A09 / 241250014（殷晓瑞）
- 执行时间：2026-12-06 21:30–21:40 +08:00
- 环境：Linux `devops` 6.8.0-136-generic，Docker 29.1.3
- 镜像：`course-e11e12:241250014` = `sha256:8820cd5a108e532a3a908e069f0a98e06f17e071234862b5a4d9cf9ed2513e03`
- 源码：B09 `e13/exchange-b09/b09-project.bundle`（SHA-256 `2e2eaa99…`），`data/b09-exchange/repo` HEAD =
  `fd712bafa8403f6073bed6297b4bf999b0b3de98`，测试前后 `git status` 均为空。

## E11-A（`request-e11-a.json` 原样）

| 项 | 值 |
| --- | --- |
| 状态 | `SUCCEEDED` |
| job / trace | `job-03ba411144124c39a9113ea3a4f765a9` / `trace-5b6039bfad264930a70528286e977348` |
| 阶段 | `full-check → incremental-check` |
| 产物 | 85 |
| base 全量 | findings `[]` |
| target 增量 | `MISSING(main.o→feature.h)`、`MISSING(main.o→helper.h)`；`added` 仅 `feature.h`；`refreshed=[]`、`reused=main.o,helper.o` |
| 解释 | base 已存在 `helper.h` 缺失，target 又在声明中去掉 `feature.h`；声明变化但构建键未变，故复用实际图并重算差异，与 B09 预期一致 |

证据：`e11-a/`（原始请求、result、full-check、incremental-check、incremental-report、baseline-cache、image.json、console.log）。

## E12（五阶段）

| 项 | 值 |
| --- | --- |
| 状态 | `SUCCEEDED` |
| job / trace | `job-7e53f4a4e1704ad290f281ac123db2b8` / `trace-9567b65d501d4fcc8c9cb18eaf29ca56` |
| 阶段 | `draft → full-check → incremental-check → repair → recheck` |
| 产物 | 161 |
| 修复补丁 | `candidate.patch`（SHA-256 `b5cafdca…`），补 `feature.h`、`helper.h` 到 `main.o` 依赖 |
| 校验 | `accepted=true`：`patch_applies/build/test/header_change/header_test/no_missing` 全 true |
| recheck | 无 `MISSING` |

证据：`e12/`。

## C1–C8

`c1-c8/summary.json`：8 项全部 `PASS`，`all_passed=true`，`source_unchanged=true`；
前后 HEAD 均为 `fd712ba…`，Makefile SHA-256 前后均为 `9e76b790…`。

| 用例 | 关键结果 |
| --- | --- |
| C1 正常 A→B | A `job-4a0433d0…` → B `job-6292cde2…`；增量报告 SHA-256 `62245e1a…`，信封 `ff85f909…` |
| C2 旧报告 | `STALE_REPORT`（`job-49658ff1…`） |
| C3 传输篡改 | `ff85f909…` → `d77a9338…`，`ARTIFACT_HASH_MISMATCH` |
| C4 构建超时 | 外层/内层 `TIMED_OUT`，`DRAFT_FAILED`，无残留 |
| C5 错误补丁 | `accepted=false`、`rollback=true`、源未变 |
| C6 假密钥 | 命中退出 1，清理后退出 0 |
| C7 失败隔离 | 失败 `job-08c73f6d…`，成功 `job-5981a5b3…`，成功任务 85 产物 |
| C8 幂等 | 同键同输入同 job；不同输入 `IDEMPOTENCY_CONFLICT`（`job-85e7541b…`） |

## 为跑通所做的适配（均为 opt-in，默认行为不变）

1. **`?=` 条件赋值**：`labs/e8e10/lab.py` 的 Makefile 解析原只认 `CFLAGS =`，B09 用 `CFLAGS ?= -O0` 被判
   `UNSUPPORTED_FLAGS`。已修（PR #26，合并 `82ba1fa`），并加回归测试。
2. **`rebuild_header`**：`course` 校验原固定重写 `config.h` 为 `#define VALUE 2`，只适配课程 fixture；
   B09 项目用 `BASE/FEATURE`，被重写后编译失败。新增可选请求字段 `rebuild_header`（PR #27）：不传时行为不变，
   传时改为“触碰已声明头文件 → 要求产出重建且输出不变”。本证据使用 `feature.h`。
3. **`draft_image_override`**：服务器无法直连 Docker Hub，把 `python:3.13-slim@sha256:70729b46…`
   替换为同一内容的 `m.daocloud.io` 可及引用；仅改基础镜像引用，不改项目与候选逻辑。
4. **候选补 `git`、`strace`**：B09 `candidate.Dockerfile` 只装 `build-essential`，A09 流水线在 DRAFT 镜像内
   继续执行 BuildChecker/EChecker，需要 `git`、`strace`；`candidate-local.Dockerfile` 仅在这两项上追加，
   其余（镜像、apt 源、COPY、构建、运行）逐字保留。原始候选仍在 `../candidate.Dockerfile`。

原始请求 `request-e11-a.json`、`request-e12.json` 未改动；派生请求 `request-e12-local2.json`、
`request-e12-local3.json` 一并保留以便复现。
