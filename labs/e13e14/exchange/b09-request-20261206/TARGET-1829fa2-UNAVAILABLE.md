# Target `1829fa2593ab209f53beecc0f781f1b5e0ab5a9f` 无法由 A09 获取

## 结论

A09 **没有**、也**无法**对 `1829fa2…` 执行 E11-A 或 C1–C8。本目录不提供、也不会伪造该 target 的结果。
已提供的 E11-A 与 C1–C8 证据全部针对 `30ffe4c… → a7e3b64…`（另一校区公开的 B09 项目），并在
每份记录里标明 target，不冒充 `1829fa2…`。

## 证据

1. 该 SHA 不在任何公开仓库：
   - `gh api repos/Lee-bx-06/devops-2026/commits/1829fa2…` → HTTP 422 `No commit found for SHA`；
   - `gh api repos/llxxy-cn/devops-b09/commits/1829fa2…` → HTTP 422；
   - 本地对 `Lee-bx-06/devops-2026` 抓取全部 50+ 分支后，`git cat-file -t 1829fa2…` 仍然
     `could not get object info`。
2. B09 自己的记录说明它是本地重建：
   `docs/students/241250052/e11-e12/个人报告.md` 第 58–61 行：
   > 来源路径：`e3/fixtures/commits/C0`、`e3/fixtures/commits/C1`
   > 重建 base：`dddee0297412d1a7e0c3eadadca6e947b515fabb`
   > 重建 target：`1829fa2593ab209f53beecc0f781f1b5e0ab5a9f`
   > 原 C0/C1 源文件逐字复制；新增 `Dockerfile.broken`、候选 Dockerfile 和本地 Git 历史只服务于
   > DRAFT 重放，不冒充原仓库提交。
   对应的 `data/e3-real-241250052/repo` 在 `data/` 下，未提交到仓库（`.gitignore` 忽略 `/data/`）。
3. 公开的 `e3/fixtures/commits/C0`、`C1` 只是源文件快照；用它们重建出的提交 SHA 依赖作者、
   时间、新增文件与提交顺序，A09 无法复现出同一个 `1829fa2…`。A09 不会用一个“相似但 SHA 不同”
   的重建提交冒充对方 target。

## 解锁条件（任一即可）

1. **提供对象**：`git bundle create a09-input.bundle dddee029… 1829fa2…`（含两个提交及历史），
   或带 `.git` 的 tarball、或对方可访问的仓库 URL。A09 收到后按同一流程执行 E11-A 与 C1–C8，
   在同一条 Issue 回传：请求、`full-check.json`、`incremental-check.json`、`incremental-report.json`、
   日志、镜像 ID、前后 SHA、执行者与时间。
2. **书面改口径**：同意以 `a7e3b644…` 作为 A09 的 B09 输入，并在双方记录中写明；A09 已有该
   target 的 8/8 原始证据（见 `../c1-c8-b09-a7e3b64/`）。

在上述任一条件满足前，A09 的 B09 输入证据一律标注为 `a7e3b64…`。
