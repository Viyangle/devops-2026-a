# E13 跨组交换包（A09 → B09）

本目录发布 A09 提供给配对组 B09 的 E13 交换包，避免对方依赖 A09 课程服务器（`60.204.240.40`
未对校外开放）。

| 文件 | SHA-256 |
| --- | --- |
| `E13-A09-exchange-241250033-r2.tar.gz` | `e64a06174bbb095f66d50d83bf9eeb8ea289a9f63170f9dca41f96063a09a696` |
| `E13-A09-exchange-241250033-r2.tar.gz.sha256` | 同上，供 `sha256sum -c` 使用 |

- 来源：课程服务器 `/root/devops-submissions/241250033/e13-e14-20261127/`，2026-12-06 原样复制（59,185 字节）。
- 内容：`a09-project.bundle`、`fixed-md.json`、`request-b09.json`、`input-manifest.json`、
  `candidate*.Dockerfile`、`c1-a/` 当次执行证据、`SHA256SUMS`、包内 `README.md`。
- 项目版本：base `0ef512bc6b3b4b4363045deb13033b2f7e28e692` →
  target `62770bc46cf558cbbf5858bfc327ba04b7c8da42`。
- A 当次报告：`job-f08a83417b734410b59cd9c359edb0aa` /
  `trace-e92709489d7b4bd5b25e708184e12415`，SHA-256 `86cfb084…`，2748 字节。
- 交接信封 SHA-256：`23a0ea1cd7e081c49e839923e84d58e444f3a147261f5e4cec46f93b2ee3dd8d`
  （`request-b09.json` 的 `fixed_report_sha256` 固定此值）。

## 校验

```bash
sha256sum -c E13-A09-exchange-241250033-r2.tar.gz.sha256
tar -xzf E13-A09-exchange-241250033-r2.tar.gz
cd E13-A09-exchange-241250033-r2 && sha256sum -c SHA256SUMS
```

## 给 B09 的请求

请求正文与回执字段见 [`docs/E13-E14-跨组回执请求.md`](../../docs/E13-E14-跨组回执请求.md)。
回执落在 A09 [Issue #16](https://github.com/Viyangle/devops-2026-a/issues/16) 与
B09 [Issue #65](https://github.com/Lee-bx-06/devops-2026/issues/65)。
