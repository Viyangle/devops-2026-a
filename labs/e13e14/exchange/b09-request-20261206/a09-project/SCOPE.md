# A09 项目适配范围（供 B09 反向执行）

项目：A09 库存补货判定（C / GNU Make），base `0ef512bc6b3b4b4363045deb13033b2f7e28e692` →
target `62770bc46cf558cbbf5858bfc327ba04b7c8da42`；预期输出 `1`。

## 支持

- 双 C 源文件（`main.c`、`helper.c`）＋显式 GNU Make 规则，构建入口 `make app`；
- `profile: course`（默认）要求项目根有 `config.h`；本仓库满足；
- 请求需 `base`、`target` 完整 40 位 SHA、`candidate`、`expected_output`；
- 项目位于仓库根，无需 `project_subdir`；
- 候选镜像须含 `gcc`、`make`、`git`、`strace`；随包 `candidate.Dockerfile` 已包含
  （`python:3.13-slim@sha256:70729b46…` + `build-essential git strace`），SHA-256
  `584e5a98463d399c07a71fc8b8f3826e0369c4b773e825b3a1fb44b52b3bc521`；
- 下游容器禁用网络；若基础镜像不可达，用 `draft_image_override` 指向同一摘要的可达引用，
  该字段只替换首个 `FROM`。

## 不支持

- 非 GNU Make 构建（CMake/脚本/自定义构建）；
- 构建期需要外网依赖、私有源或凭据的项目；
- 多阶段候选 Dockerfile（`draft_image_override` 只替换首个 `FROM`）；
- 非 C 语言项目；
- `course` profile 下缺少 `config.h` 的项目；
- 运行日志扫描跳过二进制文件，占位符规则可能漏报“代码内拼接的 token”，只能算文本日志层面的检查。

## 若 B09 无法执行

请返回显式失败，不要写通过：

- `UNSUPPORTED_PROJECT`：项目形态不在上方“支持”清单内，请附具体原因（例如缺 `config.h`、
  非 Make、多阶段 Dockerfile、需要外网依赖）；
- `INVALID_REQUEST`：请求字段缺失或 SHA 不是完整 40 位；
- 运行失败用真实状态（`FAILED` / `TIMED_OUT` / `DRAFT_FAILED`）并在回执里贴原始错误码。

回执请写清：接收方 `job_id`/`trace_id`、报告 SHA-256、失败码或通过结论、镜像 ID、执行者与时间。
