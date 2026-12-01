<div align="center">
  <img src="docs/images/app-icon.png" width="112" alt="Fuwa 应用图标">
  <h1>Fuwa</h1>
  <p>免费开源的 Mac 窗口置顶工具。<br>按 <code>⌥⌘P</code>，把当前窗口的画面固定在最前面。</p>
  <p>
    <a href="https://github.com/yuxino/fuwa/releases/latest"><img src="https://img.shields.io/github/v/release/yuxino/fuwa?style=flat&amp;logo=github&amp;logoColor=white" alt="最新版本"></a>
    <a href="https://github.com/yuxino/fuwa/releases"><img src="https://img.shields.io/github/downloads/yuxino/fuwa/total?style=flat&amp;labelColor=a85f82&amp;color=e889b5" alt="总下载量"></a>
    <a href="https://github.com/yuxino/fuwa/releases/latest"><img src="https://img.shields.io/badge/macOS-14%2B-555?style=flat&amp;logo=apple&amp;logoColor=white" alt="macOS 14+"></a>
  </p>
  <p>
    <a href="https://github.com/yuxino/fuwa/actions/workflows/ci.yml?query=branch%3Amain"><img src="https://img.shields.io/github/actions/workflow/status/yuxino/fuwa/ci.yml?style=flat&amp;logo=githubactions&amp;logoColor=white&amp;branch=main&amp;event=push&amp;label=CI" alt="main 分支 CI 状态"></a>
    <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-green?style=flat&amp;logo=opensourceinitiative&amp;logoColor=white" alt="MIT 许可证"></a>
    <a href="https://github.com/yuxino/fuwa/releases/latest"><img src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2F%20Intel-555?style=flat&amp;logo=apple&amp;logoColor=white" alt="通用二进制：Apple Silicon 和 Intel"></a>
  </p>
  <p>
    <a href="https://github.com/yuxino/fuwa/releases/latest"><strong>下载 Fuwa</strong></a>
    · <a href="https://fuwa.yuxino.cn">在线演示</a>
    · <a href="docs/floating-reference.md">使用说明</a>
  </p>
  <p>
    <strong>简体中文</strong>
    · <a href="docs/readme/zh-TW.md">繁體中文</a>
    · <a href="docs/readme/en.md">English</a>
    · <a href="docs/readme/ja.md">日本語</a>
    · <a href="docs/readme/ko.md">한국어</a>
    · <a href="docs/readme/fr.md">Français</a>
    · <a href="docs/readme/de.md">Deutsch</a>
  </p>
</div>

![Fuwa 网页演示：参考图窗口置顶在画板上方](docs/images/readme-preview-zh-CN.webp)

## 功能

- **跟随或独立摆放**：默认跟随原窗口移动和缩放；切换到「独立参考窗」后，可以自由拖动；拖右下角手柄等比调整大小，或在控件面板用「缩放」滑杆设为 40–200%。新参考窗自动错开摆放，不会完全叠在一起。
- **区域置顶**：按 `⇧⌘R` 在任意显示器上拖出矩形，把这块屏幕区域固定为实时参考窗；回车确认，Esc 取消。
- **悬停工具栏**：鼠标移到参考画面上即出现胶囊工具栏，可暂停／播放、调帧率、不透明度、圆角、跨空间与始终置顶。
- **裁剪与点击穿透**：可以只显示选中的区域；点击可穿透置顶画面，继续操作下面的应用。
- **临时隐藏**：按 `⌥⇧⌘P` 隐藏或显示全部画面，不必取消置顶。

## 安装与使用

1. [下载 Fuwa](https://github.com/yuxino/fuwa/releases/latest)，打开 `.dmg`，把 Fuwa 拖进「应用程序」。需要 macOS 14 或更高版本。
2. 打开 Fuwa，按提示允许「屏幕录制」。窗口画面只在这台 Mac 上处理，不会上传。
3. 切到要置顶的窗口，按 `⌥⌘P`。把鼠标移到置顶画面上，再按一次即可取消。

想固定屏幕上的某块区域而不是整个窗口时，按 `⇧⌘R` 拖选后回车。也可以点菜单栏里的 Fuwa 图标，选择要置顶的窗口。

欢迎提交 PR，也欢迎使用 AI 辅助贡献。详见[贡献指南](.github/CONTRIBUTING.md)。

---

[隐私说明](docs/privacy.md) · [问题反馈](https://github.com/yuxino/fuwa/issues) · [LINUX DO](https://linux.do)
