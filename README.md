# 智声默学 · 默写助手

“妈妈，今晚有空帮我默写吗？”
“爸爸，我听不懂你念的词。”

学校经常布置听写任务，这是一件需要家长协作的事。
学生往往需要等家长下班、等他们忙完，才能开始听写。
新的问题出现了，听写节奏和家长的口音又成为了孩子的障碍。

例如：孩子还没写完，下一题就已经念出来了。碰到家长也不熟悉的外语单词，念出来和孩子在课上听到的不一样，两个人还得停下来确认到底是哪个词。光是把这项听写作业就要花不少时间。

此外，成人自学外语时也会遇到这个麻烦。想听写几个刚学的词，身边却未必有人能帮忙念。

所以我做了智声默学。手边有一份词表，一个人也能练起来。节奏合适，发音标准，单人友好。

## 直接下载

- [下载 macOS 版](https://github.com/XiongShark/dictation-assistant/releases/download/preview-1/dictation-assistant-macos.zip) · macOS 13 及以上，支持 Apple 芯片和 Intel 芯片
- [下载 Windows 版](https://github.com/XiongShark/dictation-assistant/releases/download/preview-1/dictation-assistant-windows.zip) · Windows 11

<img src="docs/images/macos-main-window.png" alt="macOS 版默写助手，已载入英语示例词表，右侧可设置朗读语言和循环方式" width="700">

## 开始练习

- **Windows 11**。解压 `dictation-assistant-windows.zip` 后双击「默写助手.exe」。点击「文件导入」，打开随包提供的 `examples/english.txt`，选择「英语」后点击「开始」。Windows 11 自带所需的 .NET Framework 运行环境。[Microsoft 运行环境说明](https://learn.microsoft.com/zh-cn/dotnet/framework/install/on-windows-and-server)
- **macOS 13 及以上**。解压 `dictation-assistant-macos.zip` 后打开「默写助手.app」。在「示例词表」中选择「英语」，点击「开始朗读」。试用包同时支持 Apple 芯片和 Intel 芯片。

朗读使用系统已安装的语音。更多操作和语音设置见[使用说明](docs/usage.md)。

## 按自己的节奏练

只想练几个词，就在窗口里一条条加。手上已经有词表，也可以直接导入 UTF-8 的 `.txt` 文件，每行放一个词或一句话。选好中文、英语或日语，电脑就会用系统语音念给你听。

想听清每个词，可以让它先把这个词多念几遍，再念下一条。想像课堂默写那样从头到尾写一轮，就选整表循环。两条之间可以留 2–10 秒，重复次数也可以设为 2–10 次。写得慢就多留几秒，想结束这一轮，点「停止」就行。[设计说明](docs/design.md)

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
