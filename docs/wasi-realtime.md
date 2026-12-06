# Tabletwo WASI Realtime 架构与验证说明

`tabletwo` 在保留既有 `:default`（浏览器客户端）与 `:server`（原生服务端）入口的同时，新增 `:wasi-server` 与 `:wasi-host` 入口：通过 `calcit wasi --world realtime` 直接编译出 `calcit:realtime@0.1.0` WASM Component（产物输出至未入库的 `.calcit/wasi-out/program.wasm`），并由 `calcit-wss` 提供的 `wss.wasi/wss-serve-realtime-component!` 原生宿主提供 WebSocket、HTTP `/health` 与 `storage.cirru` 原子持久化。业务仓库中不包含任何 `.rs`、`Cargo.toml`、`.wit` 或预编译 `.wasm` 文件。

## 架构与协议对齐

1. **生态共享闭合能力**（`calcit 0.61.0`、`calcit.std 0.2.72`、`calcit-wss 0.3.0`、`recollect 0.3.22`、`cumulo-reel.calcit 0.3.19`、`bisection-key 0.0.62`）
   - `calcit.std.cirru-edn`：纯 Static Core Cirru EDN 索引解析与格式化辅助函数，处理客户端 `ws-edn` 报文与持久化 `storage.cirru`。
   - `calcit.std.pure`：`md5` 与 `hex-color-from-seed`，兼容 Native / JS / WASM。
   - `cumulo-reel.core` & `cumulo-reel.realtime`：`TypedReelState`、`reel-reducer-pure`、`CredentialsPair`、`RouterState`、`UserRecord`、`twig-user-view`、`twig-profile-map`。
   - `recollect.edn-diff`：`TwigVal`、`diff-twig-val`、`fmt-change-list`，生成与既有前端 `app.client/on-server-data` 对齐的 `{} (:kind :patch) (:data ...)` 增量映射报文。
   - `bisection-key.util`：`key-prepend`、`key-before`、`key-after`，维护段落排序键。
   - `wss.realtime` & `wss.wasi`：定义 `OutboundFrame`、`StepResult`、`EngineError` 与 Wasmtime 原生宿主能力。
2. **`app.wasi-model`**
   - 闭合建模 `TabletwoDb`、`TabletwoSession`、`ArticleRecord`、`ParagraphRecord`、`MoveKeys`、`ArticleTitleEdit`、`ParagraphContentEdit`、`WireOp` 与 `ApplyOutcome`。
   - 解码 `{} (:kind :op) (:op ...) (:data ...)` 客户端消息及 `:reel/reset` / `:reel/merge`，并按既定 `:home` / `:article` / `:profile` 视图规则投影文章列表、段落内容、协作焦点（`:focuses`）与在线成员。
3. **`app.wasi-server`**
   - 导出 5 个同步实时组件接口：`init-state`、`on-connect`、`on-message`、`on-disconnect`、`export-snapshot`。
4. **`app.wasi-host`**
   - 通过 `wss.wasi/wss-serve-realtime-component!` 启动宿主，支持 `TABLETWO_COMPONENT`、`TABLETWO_STORAGE`、`HOST` 与 `PORT`（默认 `11003`）环境变量与 Ctrl-C 优雅退出。

## 构建与验证命令

```bash
calcit calcit.cirru --entry wasi-server --check-only --ns app.wasi-model --ns app.wasi-server
calcit calcit.cirru --entry wasi-host --check-only
calcit calcit.cirru --entry wasi-server test app.wasi-model --require-match
calcit calcit.cirru --entry wasi-server test app.wasi-server --require-match
yarn build-wasi
node scripts/check-wasi-realtime.mjs
# 本地启动 WASI 实时服务
yarn run-wasi-server
```

## 限制

- `node scripts/check-wasi-realtime.mjs` 需 Node.js 24（或 Node.js 20 加 `--experimental-websocket`），且本地构建 `calcit-wss` 原生宿主扩展需可用 Rust `1.100.0` 工具链。
- 为兼容既有前端与 `storage.cirru` 存档，`app.wasi-model` 保留对 `{} (:kind :patch) (:data ...)` 报文及普通 `{}` Cirru EDN 文章/段落映射的自定义读写。
