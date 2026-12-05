# IslandAnswer（灵动答题）

个人自用的 iOS 工具原型：**系统级屏幕取帧 → Vision OCR → 本地题库匹配 / 在线接口兜底 → 灵动岛 Live Activity 展示**。

`Resources/questions.jsonl` 已内置你提供的 300 道「内燃机车钳工练习题库」，无需联网即可匹配答案。

> 请只在合法合规、已获授权的场景使用；不要用于考试、面试等作弊场景。

## 工程结构

- `IslandAnswer/`：主 App（SwiftUI），负责启动灵动岛、查看结果、配置接口。
- `BroadcastExtension/`：ReplayKit 广播上传扩展，负责系统级取帧与 OCR，并本地匹配答案。
- `WidgetExtension/`：Widget 扩展，提供 Live Activity 在灵动岛/锁屏上的 UI。
- `Shared/`：App Group 共享存储、Vision OCR、题库匹配、答案接口、Darwin 通知桥接。

三个 target 通过 App Group `group.com.islandanswer.261206a1` 通信（已设为默认值，可按需修改）。

## 生成并侧载（有 Mac）

工程用 [XcodeGen](https://github.com/yonaskolb/XcodeGen) 管理，需要在 **macOS** 上操作：

```bash
brew install xcodegen
cd IslandAnswer
xcodegen generate
open IslandAnswer.xcodeproj
```

在 Xcode 中：

1. 三个 target 的 `Bundle Identifier` 已默认是 `com.islandanswer.261206a1` 系列，可按需改成你自己的（前缀保持一致即可）。
2. 默认 App Group 是 `group.com.islandanswer.261206a1`；如需修改，请同步修改 `Shared/AppGroup.swift` 与三个 `.entitlements` 文件。
3. 在 `Signing & Capabilities` 里选择你的 Apple ID / Team。
   - 免费 Apple ID 签名有效期 7 天，需要定期重签。
   - 真机需在 `设置 → 隐私与安全性 → 开发者模式` 中开启。
4. 选择你的 iPhone（需 iPhone 14 Pro 或更新机型才有灵动岛），`Cmd + R` 安装。

## 没有 Mac：云端构建 + Windows 侧载

工程已带 `.github/workflows/build-ipa.yml`，可用 GitHub Actions 的 macOS runner 在云端编译：

1. 把这个目录推到你的 GitHub 仓库（公有仓库最省事；私有仓库也可用免费额度）。
2. 默认 Bundle ID 与 App Group 已设成不冲突的值，通常无需改；如果要改，请同步修改 `project.yml`、`Shared/AppGroup.swift` 和三个 `.entitlements`。
3. 在仓库 Actions 页面手动运行 **Build unsigned IPA**，或在 `main` 分支 push 时自动触发。
4. 构建完成后，在本次运行的 Artifacts 里下载 `IslandAnswer-unsigned`，解压得到 `IslandAnswer.ipa`。
5. 在 Windows 上安装 [Sideloadly](https://sideloadly.io/)，用你的 Apple ID 对这个未签名 IPA 重新签名并 USB 安装到 iPhone。
   - 免费 Apple ID 签名 7 天有效，过期后重签即可。
   - 如果扩展间共享失败，在 Sideloadly 的高级选项里保留/注入 `com.apple.security.application-groups`  entitlements，值必须与代码里一致。
6. iPhone 上开启 `设置 → 隐私与安全性 → 开发者模式`。

如果 GitHub Actions 构建遇到签名/能力问题，也可以临时租一台云 Mac（MacinCloud 等）按上面的「有 Mac」流程生成 IPA。

> Windows 本地无法原生编译 SwiftUI / ActivityKit / ReplayKit 工程；云端 macOS 是绕不开的一步。

## 使用流程

1. （可选）如果题目不在内置题库里，进入 **API 设置** 填写兼容 Chat Completions 的接口地址、API Key 与模型；只用内置 300 题时可不填。
2. 进入 **灵动岛显示设置** 调整字号、行数、标签/时间/图标，页面内可直接预览。
3. 点击 **启动灵动岛**。
4. 在 App 首页 **取帧** 区点 **启动取帧广播**，在系统面板里选择 **灵动答题**；不依赖控制中心的广播列表。
5. 广播扩展按设定间隔做 OCR，优先在 `questions.jsonl` 内置题库里模糊匹配；匹配不到且配置了 API 时才走在线接口。
6. 主 App 在前台时会收到通知并实时更新灵动岛；点击灵动岛可跳回 App。

## 重要限制

- iOS 不允许普通 App 静默截取其他 App 的屏幕；本工程使用 ReplayKit 广播扩展实现系统级取帧，系统会显示广播/录屏指示，且 DRM 或系统保护的内容可能无法被捕获。
- Live Activity 只能由主 App 本地更新；App 处于后台挂起时，扩展写入的答案会在 App 回到前台后刷新到灵动岛。若需要真正的后台实时更新，需要接入 APNs Live Activity push，并把答案通过你自己的服务端下发。
- 灵动岛 UI 依赖 iOS 16.1+ 且机型支持 Dynamic Island；工程部署目标设为 iOS 17.0。
- `NSAllowsArbitraryLoads` 已开启，方便你连本地 HTTP 服务调试；自用没问题，提交上架前应关闭。

## 可替换点

- `Resources/questions.jsonl`：替换为你自己的题库，格式保持每行一个 JSON：`{"q":"题干","a":["A.…","B.…"],"ans":"B"}`。
- `Shared/QuestionBank.swift`：调整归一化规则、匹配阈值或相似度算法。
- `Shared/AnswerProvider.swift`：替换 `DefaultAnswerProvider` / `OpenAICompatibleAnswerProvider` 即可接入你自己的模型、本地服务或规则答案。
- `Shared/OCRService.swift`：可调整识别语言、识别精度或增加预处理。
- `WidgetExtension/IslandAnswerLiveActivity.swift`：自定义灵动岛展开/紧凑/minimal 样式。
