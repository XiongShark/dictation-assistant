# 智声默学 · 默写助手

「能帮我念一下这几个单词吗？」

有时家长还没下班，有时身边就没有人能陪着练。两个人好不容易坐下来，可能一个还没写完，另一个已经念到下一题了。遇上家里没人会念的外语单词，还得先去查发音。

我做智声默学，就是想让一个人也能开始练习。打开自己的词表，听着写。没听清就再听一遍，没写完就多留几秒。孩子可以自己练明天要默写的词，大人自学外语时，也能用它练刚学的生词。

## 直接下载

- [下载 macOS 版](https://github.com/XiongShark/dictation-assistant/releases/download/preview-1/dictation-assistant-macos.zip) · macOS 13 及以上，支持 Apple 芯片和 Intel 芯片
- [下载 Windows 版](https://github.com/XiongShark/dictation-assistant/releases/download/preview-1/dictation-assistant-windows.zip) · Windows 11，**实机待验证**

<img src="docs/images/macos-main-window.png" alt="macOS 版默写助手，已载入英语示例词表，右侧可设置朗读语言和循环方式" width="700">

## 开始练习

- **Windows 11**。解压 `dictation-assistant-windows.zip` 后双击「默写助手.exe」。点击「文件导入」，打开随包提供的 `examples/english.txt`，选择「英语」后点击「开始」。Windows 11 自带所需的 .NET Framework 运行环境。[Microsoft 运行环境说明](https://learn.microsoft.com/zh-cn/dotnet/framework/install/on-windows-and-server)
- **macOS 13 及以上**。解压 `dictation-assistant-macos.zip` 后打开「默写助手.app」。在「示例词表」中选择「英语」，点击「开始朗读」。试用包同时支持 Apple 芯片和 Intel 芯片。

朗读使用系统已安装的语音。更多操作和语音设置见[使用说明](docs/usage.md)。

## 练习方式

- 手动录入临时要练的内容，或导入每行一条的 UTF-8 文本，反复使用同一份词表。
- 使用中文、英文或日文系统语音朗读。每条间隔可设为 2–10 秒，循环次数可设为 2–10 次，练习中可以停止朗读。
- 逐条重复适合听清当前词汇，整表循环适合做完一轮后再复习。[设计说明](docs/design.md)

## 从源码构建

**Windows**。用带「.NET 桌面开发」组件的 Visual Studio 打开 [默写助手.sln](src/默写助手.sln)，还原 NuGet 包后构建并运行。工程使用 C#、Windows Forms 和 .NET Framework 4.6.1，编译所需的参考程序集由 NuGet 提供。

**macOS**。安装 Xcode 命令行工具后，在项目目录运行 `bash scripts/build_macos.sh`。压缩包生成在 `dist/`，使用 ad hoc 签名。若默认 SDK 与已安装的 Swift 工具链版本不匹配，可用 `DICTATION_MACOS_SDK` 指定已安装的兼容 SDK 路径。本次构建使用 macOS 15.4 SDK。

- [`src/`](src) 包含 Windows Forms 工程。
- [`macos/`](macos) 包含 SwiftUI 版源码。
- [`examples/`](examples) 包含可导入的练习词表。
- [`docs/`](docs) 包含[使用说明](docs/usage.md)和[设计说明](docs/design.md)。

推送 `v` 开头的版本标签后，[发布工作流](.github/workflows/windows-release.yml)会构建 Windows 版并把下载包附到对应的 GitHub Release。也可以从 Actions 手动运行工作流，获取构建产物用于试用。

## 验证状态

- **macOS** 已在 Apple 芯片的 Mac 上验证解压启动、导入 UTF-8 词表、完成朗读和中途停止。中文、英文和日文均已通过语音合成检查。
- **Windows** 已通过 Release 构建与试用包检查。Windows 实机上的启动、导入和朗读待验证。
