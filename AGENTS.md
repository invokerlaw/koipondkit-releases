# AGENTS.md — `invokerlaw/koipondkit-releases`

- 本仓库仅承载 `KoiPondKit`（输入法小组件与《锦池窃鱼记》五端共用的真 3D 宋瓷荷池与水体光学引擎包）公开 GitHub Actions 持续构建、`KoiPondKitTests` 单元测试门禁与四端（macOS / iOS / tvOS / visionOS）编译验证工作流，不存放任何私有源码或贴图资源。
- **本地零编译铁律**：严禁在本地开发机执行 `swift build`、`swift test`、`xcodebuild` 或 `xcodegen` 等任何编译或单测命令；一律通过更新 `source-target.json` 触发本仓库 GitHub Actions 执行远程验收。
- **私有源码擦除红线**：所有针对私有仓 `invokerlaw/KoiPondKit` 的检出目录（`koipondkit-source`）必须在每个 Job 末尾通过 `if: always()` 强制删除（`rm -rf -- koipondkit-source`），且检出步骤必须显式声明 `persist-credentials: false`。
