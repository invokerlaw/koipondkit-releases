# KoiPondKit Releases & Cloud Source CI (`invokerlaw/koipondkit-releases`)

本仓库为私有 3D 锦鲤池引擎包 **`invokerlaw/KoiPondKit`** 的公开持续集成、光学与骨骼蒙皮回归门禁及多端编译发布仓库，不包含任何私有 Swift 源码或纹理资源。

## 核心门禁与验收范围（`macos-15` / Swift 6.0）

每次更新 [`source-target.json`](source-target.json) 或手动触发 [`koipondkit-source-ci.yml`](.github/workflows/koipondkit-source-ci.yml) 时，云端 Runner 通过只读 Deploy Key（`KOIPONDKIT_SOURCE_KEY`）检出锁定 SHA，依次执行以下门禁并在末尾通过 `if: always()` 强制擦除私有源码目录：

1. **提交祖先与包清单审计**：校验 `source_sha` 为 40 位小写十六进制且位于 `invokerlaw/KoiPondKit` 目标分支祖先链，验证 `Package.swift`（`KoiPondCore` / `KoiBiomeLotus` / `KoiBiomeStream` / `KoiPondKitTests`）完整性。
2. **五项同源 3D GPU 与光学单测门禁（`swift test`）**：
   - **常驻硬景 GPU 缓冲 + 8 关节矩阵蒙皮**：`buildWorldPosedMesh` 与 `computeJointMatrices8` + `skinBindVertex8` 顶点最大欧氏误差 `< 0.05pt`。
   - **程序化 `256×256` 高度差分微法线图集（`KoiProceduralNormalAtlas`）**：宋瓷开片冰裂纹 + 水面线 `worldZ = 2.4pt` 湿润低粗糙度釉沿（`roughness = 0.06`）、青苔鹅卵石、锦鲤菱形鳞片倾角与木纹叶脉四象限无缝打包。
   - **预烘焙 `128×128` 5 级 Mipmap 庭院天穹环境光（`KoiCourtyardPMREM`）**：八面体映射日间天光竹影与夜间月色灯笼双套 HDR 环境反射（`< 96 KB` VRAM）。
   - **轻量 `64×64` 双缓冲二维阻尼波动方程（`KoiWaterWaveField64`）**：实时高度场、中心差分斜率梯度与拉普拉斯焦散汇聚。
   - **半分辨率双 Pass Kawase 选择性辉光（`KoiSelectiveKawaseBloom`）**：夜间墨玉池、极光冰海与深渊微光高光提取（`.appex` 输入法扩展严格禁用零额外内存开销）。
3. **Apple 四端 Release 编译验证**：
   - `macOS 14.0+`（`arm64` Release）
   - `iOS / iPadOS 17.0+`（`generic/platform=iOS Simulator` Release）
   - `tvOS 17.0+`（`generic/platform=tvOS Simulator` Release）
   - `visionOS 2.0+`（`generic/platform=visionOS Simulator` Release）

## 常用脚本

- 首次初始化双仓与只读 Deploy Key：`./scripts/bootstrap-github-repos.sh`
- 推送私有源码并触发云端门禁：`./scripts/push-source-and-trigger-ci.sh "备注说明"`
