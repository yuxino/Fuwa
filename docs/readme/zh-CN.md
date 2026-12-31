<div align="center">
  <a href="../../Resources/FuwaPortrait.png"><img src="https://cdn.jsdelivr.net/gh/yuxino/Fuwa@a1ad1ba75fcf94772ac55286f7b2316b5d2eb201/docs/brand/product-icon.png" width="96" alt="Fuwa"></a>
  <h1>Fuwa</h1>
  <p>免费开源的 Mac 窗口置顶工具。</p>
  <p>
    <a href="https://fuwa.yuxino.cn/?lang=zh-Hans#playground"><strong>试试把参考图置顶，再画几笔</strong></a>
    · <a href="https://github.com/yuxino/fuwa/releases/latest">下载 Mac 版</a>
    · <a href="../floating-reference.md#中文">使用指南</a>
  </p>
  <p>
    <a href="../../README.md">English</a>
    · <strong>简体中文</strong>
    · <a href="zh-TW.md">繁體中文</a>
    · <a href="ja.md">日本語</a>
    · <a href="ko.md">한국어</a>
    · <a href="fr.md">Français</a>
    · <a href="de.md">Deutsch</a>
  </p>
</div>

[![Fuwa 网页演示中的置顶窗口](../images/readme-preview-zh-CN.webp)](https://fuwa.yuxino.cn/?lang=zh-Hans#playground)

在终端按 `⌥⌘P`，切回编辑器也能看到新日志。跟教程时，把画面停在关键一步。画图时，把参考图放到画布旁边。

## 安装与使用

1. 从 [GitHub Releases](https://github.com/yuxino/fuwa/releases/latest) 下载 DMG，打开后把 Fuwa 拖进「应用程序」。打开 Fuwa，在「使用指南」中允许「屏幕录制」。点主窗口右上角的问号，随时可以重看指南。无需辅助功能权限，画面只在本机处理。
2. 切到终端，按 `⌥⌘P`。也可以点菜单栏的 Fuwa →「选择窗口」，搜索应用名或窗口标题，用 ↑ ↓ 选择，回车置顶。
3. 浮窗默认跟随原窗口，点击会穿透到下方。在 Fuwa 的置顶列表里，点终端那一行的画中画按钮「独立参考窗」。点窗口标题，选「裁剪画面」，留下最后几行，再把参考窗拖到编辑器旁。
4. 点同一行的锁，就能直接点击参考窗下方的应用。在列表或菜单栏解锁后，可以拖动、缩放，也可以双击参考窗回到终端。

**原窗口最小化或关闭了？** 还原同一窗口后，原应用一旦更新画面，浮窗通常就会自动恢复。关闭窗口后，Fuwa 会保留最后一帧，不会自动切换到同名窗口。

重新打开文档，在置顶列表点「更换来源」，用 ↑ ↓ 选中窗口，回车确认。独立参考窗保留位置和相对裁剪范围，跟随模式则跟着新窗口移动。浮窗已隐藏时请先显示。屏幕区域不支持更换来源。

## 默认快捷键

| 快捷键 | 操作 |
| --- | --- |
| `⌥⌘P` | 置顶或取消置顶当前窗口。指针在浮窗上时，取消该浮窗的置顶。 |
| `⇧⌘R` | 拖动框选屏幕区域，方向键微调位置。也可按 `⌘A` 选中指针所在的整块屏幕。回车确认，Esc 取消。 |
| `⌥⇧⌘P` | 隐藏或显示全部浮窗，保留暂停状态。 |
| `⌥⌘G` | 把当前参考窗组合成一块磁吸参考板。 |

点主窗口右上角的齿轮，进入「设置」即可更改置顶、选区和隐藏这三组快捷键。窗口和区域合计最多置顶 8 个。把一个参考窗拖到另一个旁边即可吸附成参考板，再拖动中间的缝隙可一起调整相邻画面。拖动已组合的参考窗会移动整块板；按住 Option 再拉出其中一块即可分离。移入选区的其他窗口也可能出现在画面里。暂停浮窗画面时，原应用照常运行。受保护的视频可能无法显示。

## 安装包与更新

需要 macOS 14 或更高版本，支持 Apple 芯片和 Intel。应用使用本地证书签名，未使用 Apple Developer ID，也未经过 Apple 公证。若系统拦截，请先核对下载来源和对应版本的 SHA-256 校验值。

在「设置」里点「检查更新」，确认下载，按提示重启 Fuwa。需要回退时，退出 Fuwa，从[历史版本](https://github.com/yuxino/fuwa/releases)下载并核对旧版 DMG，再替换「应用程序」中的 Fuwa。

---

[隐私说明](../privacy.md#中文) · [反馈问题](https://github.com/yuxino/fuwa/issues) · [参与贡献](../../.github/CONTRIBUTING.md) · [MIT 许可](../../LICENSE) · [CI](https://github.com/yuxino/fuwa/actions/workflows/ci.yml)
