# Table Two

两人实时协作编辑 Markdown 表格的应用，基于 Calcium Workflow。

- 应用页面：http://repo.topix.im/tabletwo/
- 源码浏览：<a href="https://repo.calcit-lang.org/calcit-viewer/?repo=TopixIM/tabletwo" target="_blank" rel="noopener noreferrer">Calcit Viewer</a>
- 框架：https://github.com/Cumulo/calcium-workflow

## 开发与构建

使用 Node.js 24、Yarn 4.18.0 和 Caps 0.1.2。
先安装 `deps.cirru :calcit-version` 指定的已发布 Calcit CLI（`0.62.0`），
`package.json` 中的 `@calcit/procs` 必须与它精确配对。
模块使用 `deps.cirru` 中的正式 tag，npm 新包安装保留一小时隔离。

CLI 与 `@calcit/procs` 配对使用 Calcit 0.62.0，WASI 实时服务端说明见 [docs/wasi-realtime.md](docs/wasi-realtime.md)。升级后请重新安装依赖、构建并刷新页面。
本地可通过 `yarn build-wasi` 与 `yarn run-wasi-server` 启动零 Rust 的 WASI 实时服务端。
客户端使用 RespoEvent 读取输入，状态游标使用 CoordKey union，文章、段落和登录操作保留各自载荷类型。
客户端每次渲染仍将开放 store 解码为 StoreView，twig 和 updater 在读取处校验字段。
客户端连接使用按事件区分的类型化回调；前后端沿用原 Cirru EDN 消息和存储格式。无载荷操作在发送时仍编码为 `:data nil`，Number session key 保持原合同。

正式依赖图同时对齐 Cumulo Reel 0.3.17、WS-EDN 0.3.10、Alerts 0.14.17、Recollect 0.3.18 与 JS-FFI 0.2.31；前后端需配套更新。拖拽事件在浏览器宿主边界受检，原有数据传输行为保持。

正式依赖包括 Markdown 0.9.20、Bisection Key 0.0.66、标准库 0.2.78、Recollect 0.4.1、Cumulo Reel 0.4.0、WS-EDN 0.3.21 和 WSS 0.3.4，均配对 Calcit 0.62.0。服务端与 WASI 宿主扩展构建需匹配的 Rust `1.100.0` 工具链，当前依赖图见 `deps.cirru`。前端资源和服务端脚本使用各自的原部署入口。

```sh
caps --strict --ci
yarn install --immutable
caps verify --toolchain
calcit calcit.cirru --check-only --warn-dyn-method
calcit calcit.cirru --entry server --check-only --warn-dyn-method
calcit calcit.cirru --entry wasi-server --check-only --ns app.wasi-model --ns app.wasi-server
calcit calcit.cirru --entry wasi-host --check-only
calcit calcit.cirru fix --workflow strict --verify --format edn
calcit calcit.cirru analyze weak-types --only deprecated-call --format json
calcit calcit.cirru test --exclude-tag server-effect --exclude-tag wasi-server --require-match --summary-only --format edn
calcit calcit.cirru --entry server test --tag server-effect --require-match --summary-only --format edn
calcit calcit.cirru --entry wasi-server test app.wasi-model --require-match --summary-only --format edn
calcit calcit.cirru --entry wasi-server test app.wasi-server --require-match --summary-only --format edn
node scripts/check-wasi-realtime.mjs
calcit calcit.cirru js
yarn release-page
```

`yarn watch-page` 显式监听源码变化。生成的 `js-out/`、`dist/`、
`dist-server/` 和 `.calcit/` 缓存不提交。
CI 通过官方命名空间查询枚举应用定义：浏览器检查除 app.server 外的全部命名空间，
native 入口检查 app.server；不要求浏览器加载服务端 WSS。

`calcit.cirru` 是结构化程序，修改前先读取当前 CLI 的 mutation contract，
用 query 定位，再通过结构化命令和 revision 守卫写入：

```sh
calcit docs agents --contract
calcit query context app.client/main! --format edn
```

`:require` 规则和 `:refer` 名称列表直接使用 Cirru syntax list，不加前导 `[]`。

## 类型与运行合同

前端以单个 Enum 派发操作，服务端保留原 `op` / `data` envelope；
消息和存储默认使用 Cirru EDN。Recollect 的发布版 codec 还原 patch 的名义值，
开放 wire Map 不直接断言成已验证的业务类型。

客户端 store 是 `Ref<Option<Map<Tag, Dynamic>>>`：离线为 None，连接后为 Some。
session key 保持 Number；路由、消息、标题、正文、凭据和时间在具体使用处验证。
成员计数的缺失与 nil 保持空值显示，0 仍显示为 0。

组件 props、拖放事件和 storage/time/DOM 等宿主方法具有明确合同。
渲染与服务端 effect callback 返回 Unit，Reel 未变化的分支同样遵守该合同；
不把 `reset!` 或连接函数的赋值结果当作 Unit，也不在尾 recur 后补 Unit。
升级已运行的页面时完整刷新，避免保留旧状态或 watcher。

Markdown 高亮回调保持 String 输入和输出。Text 导出通过类型化 MapEntry
保留段落 key/value，按 key 排序后验证正文；输出保留标题、分隔符与 Unicode，
写入弹窗前转义 HTML。

## 验证

语义测试保存在定义的 `:tests` 中，涵盖空值、Unicode、0、访客、
时间选择、段落和消息顺序、文本导出及错误输入拒绝。
`server-effect` 测试在 native server entry 下验证 Unit 和进程内状态，
并恢复测试修改的 Reel；共同语义回放复用 Calcit 仓库已有的
`scripts/run-core-tests.mjs`，比较 native / JS 的原断言与日志。

验收还包括双入口完整 strict、严格依赖图、生产构建、
隔离 WebSocket 与持久化，以及真实浏览器交互。
测试使用合成数据库和独立服务，不连接生产存储。
此前 alpha.4 迁移的原有共同测试 native / JS 各 51/51（无排除），server-effect 2/2；
完整 strict 无诊断，应用废弃调用为零。真实浏览器双客户端验证登录、
含 HTML 字面量和 Unicode 的段落修改同步，以及删除 Confirm 的取消、确认和同步。
隔离 native 服务验证访客 patch、未知消息分支、回调实际 Unit、断连、持久化及 SIGINT 正常退出。
Dynamic / unsafe 数量基线已退役，不以统计预算代替类型和业务语义门槛。

alpha.5 复验覆盖全部 28 个应用命名空间（浏览器 115、native server 16 个定义）、
双入口 strict、共同原生测试 63/63、server-effect 2/2、不可变依赖安装和生产构建。
其中浏览器/共享命名空间的 62 项测试也在生成 JS 回放中通过，断言和日志与 native 一致；
Node 回放使用临时宿主初始化适配，不等于真实 DOM 验收。app.server 的 1 项 wire 测试
及 2 项 effect 测试仅计为 native 通过，不替换原生 FFI 以制造 JS 通过结果。
这些结果不替代上述 alpha.4 双客户端与持久化验收，也不证明服务器已升级。

## 部署

COS 只接收前端 `dist/` 资产。生产前缀为 `TopixIM/tabletwo/`；
PR 前缀包含编号、run 和 attempt，使用 COS Action 的公共 URL 校验。
上传按事件和分支排队，job / 上传分别限制为 15 / 10 分钟。

只有 main 触发原网页与 `/servers/tabletwo/` 的 rsync 部署。
`dist-server/` 保存 Snapshot 与依赖清单；服务器安装匹配工具和模块后运行：

```sh
calcit calcit.cirru --entry server
```

## 限制

- 服务端也必须安装匹配的 Calcit 0.58.2 CLI 与模块，不能只升级网页后继续运行旧服务。
  生产服务器的准备情况需要在部署前确认。
- Text 导出的排序、标题和 Unicode 原断言通过，但本地浏览器点击后未暴露可读取的弹窗，
  完整弹窗内容与 HTML 转义的浏览器验收仍未完成，不计作通过。
- 框架 state、投影和宿主的开放边界仍存在，不宣称全应用已静态化。
- Highlight.js 保留原 legacy 调用及弃用提示，依赖中仍有旧 require 写法告警。
- Vite 保留大 chunk 提示，未通过放宽阈值掩盖。

## License

MIT
