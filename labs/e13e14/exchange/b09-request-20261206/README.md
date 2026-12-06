# A09 → B09：E13 交叉测试证据与回执（2026-12-06）

对应 B09 在 `Lee-bx-06/devops-2026#65` 提出的四项要求。逐条给出**已交付**或**无法交付 + 原因 + 解锁条件**；
凡是 A09 没有实际执行过的，不写成通过。

发起：A09 组长 殷晓瑞 241250014（组员 谢浩天 241250033）。

## 0. 摘要

| B09 要求 | 状态 | 位置 |
| --- | --- | --- |
| 1. A09 项目 URL、base/target、候选 Dockerfile、预期输出、限制与不支持范围 | 已交付 | §1、`a09-project/` |
| 2. A09 对 B09 target `1829fa2…` 的 E11-A 完整结果 | **无法交付**：该 target 不在公开仓库，A09 无对象；已对可公开获取的 B09 项目 `a7e3b64…` 跑出真实 E11-A | §2、`e11a-241250014-b09-01/`、`TARGET-1829fa2-UNAVAILABLE.md` |
| 3. A09 对 B09 项目执行 C1/C5/C7 及可执行 C2–C8 的原始证据、前后 SHA、测试人 | 已交付（target `a7e3b64…`，8/8） | §3、`c1-c8-b09-a7e3b64/` |
| 4. A09 实际项目供 B09 反向执行；不支持则返回 `UNSUPPORTED_PROJECT` | 已交付项目包与请求模板 | §4、`a09-project/` |

**三个 target 先对齐，不要把 `a7e3b64…` 当成 `1829fa2…`：**

| base → target | 来源 | A09 是否执行 | 本包证据 |
| --- | --- | --- | --- |
| `30ffe4c…` → `a7e3b644…` | `llxxy-cn/devops-b09` 的 `fixtures/e11e12-b1-real`（公开） | 是 | §2、§3 |
| `dddee029…` → `1829fa2593…` | B09 241250052 本地重建 `data/e3-real-241250052/repo`（未公开） | **否** | 无（见 `TARGET-1829fa2-UNAVAILABLE.md`） |
| `0ef512bc…` → `62770bc4…` | A09 自建项目（公开分支） | 是（A09 自测） | §1、§4 |

## 1. 要求 1：A09 项目元数据

| 项 | 值 |
| --- | --- |
| 仓库 URL | `https://github.com/Viyangle/devops-2026-a`，分支 `student/241250033/e13-a09-project`，target `62770bc46cf558cbbf5858bfc327ba04b7c8da42` |
| 本地包 | `a09-project/a09-project.bundle`（base `0ef512bc6b3b4b4363045deb13033b2f7e28e692` → target `62770bc46cf558cbbf5858bfc327ba04b7c8da42`） |
| 语言/构建 | C，GNU Make，入口 `make app`，产物 `./app` |
| 预期输出 | `1`（`./app` 无参数） |
| 候选 Dockerfile | `a09-project/candidate.Dockerfile`，SHA-256 `584e5a98463d399c07a71fc8b8f3826e0369c4b773e825b3a1fb44b52b3bc521`；含 `gcc`、`make`、`git`、`strace` |
| 运行限制 | 下游容器禁网；`draft_image_override` 只替换首个 `FROM`；`course` profile 要求 `config.h` |
| 不支持范围 | 非 Make、需外网依赖、多阶段 Dockerfile、非 C、缺 `config.h`；详见 `a09-project/SCOPE.md` |

## 2. 要求 2：E11-A 实测（target `a7e3b64…`，2026-12-06）

- 执行者：A09 / 241250014；主机 `Linux devops 6.8.0-136-generic`，Docker 29.1.3；
  镜像 `course-e11e12:241250014` = `sha256:8820cd5a108e532a3a908e069f0a98e06f17e071234862b5a4d9cf9ed2513e03`
  （`image.json` 记录了 Id、RepoDigest、Created）。
- 请求：`e11a-241250014-b09-01/request.json`（`mode: e11-a`、base `30ffe4c…`、target `a7e3b64…`、
  `project_subdir: fixtures/e11e12-b1-real`、`profile: b09-greeting`、`expected_output: hello E3`）。
- 结果：`SUCCEEDED`，job `job-ace292da47774b658471105065363628`，trace
  `trace-84ba1bf910864f74bc9c42ea3368920e`，111 个产物，阶段 `full-check → incremental-check`。
- 关键读数（`incremental-check.json` / `incremental-report.json`）：

| 字段 | 值 |
| --- | --- |
| base 全量 findings | `[]`（`full-check.json`，`elapsed_ms=388`） |
| target 新增 | `MISSING(main.o → extra.h)`，`added` 一条 |
| 刷新 | `refreshed: main.o, helper.o` |
| 复用 | `reused: []`（见下） |
| 增量耗时 | `0.0127 s` |

- 说明：“头文件变化 → 刷新”已实测；“函数体变化 → 复用”需要 `base=a7e3b64…` 的下一个提交，
  属 B09 项目历史，A09 不修改对方仓库，因此**没有**这一项，也没有把它写成通过。
- 完整目录（除两个项目 checkout 外）：`e11a-241250014-b09-01/`，含 `result.json`、`full-check.json`、
  `incremental-check.json`、`incremental-report.json`、`baseline-cache.json`、`baseline-full/`、
  `target-full/`、`logs/`、`console.log`、`image.json`。

## 3. 要求 3：C1/C5/C7 及 C2–C8 原始证据（target `a7e3b64…`，2026-11-27）

- 测试人：A09 / 241250014；镜像同 §2；`source_unchanged=true`；前后 HEAD 均为 `a7e3b64…`，
  Makefile SHA-256 前后均为 `1cadea74…`（`source-state.json`、`c5-rejected-patch/source-state.json`）。
- 汇总：`c1-c8-b09-a7e3b64/summary.json`，8 项全部 `PASS`，`all_passed=true`。

| 用例 | 结果 | 关键证据 |
| --- | --- | --- |
| C1 正常 A→B | PASS | A `job-a7d60a84…` → B `job-f26c7a8b…`，报告 SHA `1ed0be10…`，信封 `b429b06b…`；`c1-a/`、`c1-b/`、`handoff/` |
| C2 旧报告 | PASS | `STALE_REPORT`，`stages=[]`；`c2-stale/result.json` |
| C3 传输字节变化 | PASS | `b429b06b…` → `1bd9d9d7…`，`ARTIFACT_HASH_MISMATCH`；`c3-tampered/result.json` |
| C4 构建超时 | PASS | 外层/内层 `TIMED_OUT`、`DRAFT_FAILED`，无残留；`c4-timeout/`、`c4-timeout-residuals.json` |
| C5 错误补丁回滚 | PASS | `accepted=false`、`rollback=true`、`source_unchanged=true`；`c5-rejected-patch/validation/validation.json`、`wrong.patch` |
| C6 假密钥 | PASS | 命中退出 1，清理后退出 0；`c6-secret-log/` |
| C7 失败隔离 | PASS | 失败 `job-73f56bde…`，成功 `job-8d78d65a…`，成功任务 111 产物；`c7-failed/`、`c7-normal/` |
| C8 幂等冲突 | PASS | 同键同输入 HTTP 202 同一 job；不同输入 HTTP 409 `IDEMPOTENCY_CONFLICT`；`c8-idempotency/` |

## 4. 要求 4：A09 项目供 B09 反向执行

1. 取包：`git clone a09-project/a09-project.bundle repo`（或直接 clone 公开分支）。
2. 请求模板：`a09-project/request-e12.json`（把 `repo` 路径改成你方挂载点即可）。
3. 候选：`a09-project/candidate.Dockerfile`（SHA 见 §1）；若你的基础镜像不可达，用
   `draft_image_override` 指向同一摘要的可达引用。
4. 预期：`make app` 成功，`./app` 输出 `1`；`course` profile 依赖 `config.h`。
5. 无法执行时：返回 `UNSUPPORTED_PROJECT`（附原因）或 `INVALID_REQUEST`，**不要写通过**。

A09 的对口径说明：这一步正是 Issue #16 要求的“B09 对本轮 A09 项目与报告的独立复测回执”。

## 5. 反向执行结果（2026-12-06 晚，B09 口径 B）

B09 随后按口径 B 发布了 `e13/exchange-b09/`（`course` profile，base `c1df3fe…` → target `fd712ba…`，
预期输出 `12`）并对 A09 项目出具了反向回执（SUPPORTED、C1–C8 8/8）。A09 已完成 B09 一侧：

| 项 | 结果 |
| --- | --- |
| E11-A | `SUCCEEDED`，job `job-03ba411144124c39a9113ea3a4f765a9`，85 产物；新增 `MISSING(main.o→feature.h)`，复用 `main.o/helper.o` |
| E12 | `SUCCEEDED`，job `job-7e53f4a4e1704ad290f281ac123db2b8`，161 产物，五阶段，`validation` 六项全 true |
| C1–C8 | 8/8 `PASS`，`source_unchanged=true` |

证据、原始/派生请求与适配说明见 [`reverse-20261206/`](reverse-20261206/README.md)。

## 6. 校验

```bash
sha256sum -c SHA256SUMS
bash verify.sh
```

`verify.sh` 会校验：A09 bundle 可克隆且含 `0ef512b`/`62770bc`、候选 SHA、E11-A 的 job/trace 与
`MISSING(main.o→extra.h)`、C1–C8 `all_passed=true`、以及本目录清单。
