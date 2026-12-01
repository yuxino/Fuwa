<div align="center">
  <img src="../images/app-icon.png" width="112" alt="Fuwa app icon">
  <h1>Fuwa</h1>
  <p>A free, open-source window pinning tool for Mac.<br>Press <code>⌥⌘P</code> to pin the current window’s picture on top.</p>
  <p>
    <a href="https://github.com/yuxino/fuwa/releases/latest"><img src="https://img.shields.io/github/v/release/yuxino/fuwa?style=flat&amp;logo=github&amp;logoColor=white" alt="Latest release"></a>
    <a href="https://github.com/yuxino/fuwa/releases"><img src="https://img.shields.io/github/downloads/yuxino/fuwa/total?style=flat&amp;labelColor=a85f82&amp;color=e889b5" alt="Total downloads"></a>
    <a href="https://github.com/yuxino/fuwa/releases/latest"><img src="https://img.shields.io/badge/macOS-14%2B-555?style=flat&amp;logo=apple&amp;logoColor=white" alt="macOS 14+"></a>
  </p>
  <p>
    <a href="https://github.com/yuxino/fuwa/actions/workflows/ci.yml?query=branch%3Amain"><img src="https://img.shields.io/github/actions/workflow/status/yuxino/fuwa/ci.yml?style=flat&amp;logo=githubactions&amp;logoColor=white&amp;branch=main&amp;event=push&amp;label=CI" alt="CI status on main"></a>
    <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-green?style=flat&amp;logo=opensourceinitiative&amp;logoColor=white" alt="MIT license"></a>
    <a href="https://github.com/yuxino/fuwa/releases/latest"><img src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2F%20Intel-555?style=flat&amp;logo=apple&amp;logoColor=white" alt="Universal binary: Apple Silicon and Intel"></a>
  </p>
  <p>
    <a href="https://github.com/yuxino/fuwa/releases/latest"><strong>Download Fuwa</strong></a>
    · <a href="https://fuwa.yuxino.cn">Online demo</a>
    · <a href="../floating-reference.md">User guide</a>
  </p>
  <p>
    <a href="../../README.md">简体中文</a>
    · <a href="zh-TW.md">繁體中文</a>
    · <strong>English</strong>
    · <a href="ja.md">日本語</a>
    · <a href="ko.md">한국어</a>
    · <a href="fr.md">Français</a>
    · <a href="de.md">Deutsch</a>
  </p>
</div>

![Fuwa browser demo: a reference image pinned above a drawing canvas](../images/readme-preview-en.webp)

## Features

- **Follow or place independently**: By default, the picture moves and resizes with the original window. Switch to Reference Window to move it yourself, drag its lower-right corner to resize it in proportion, or set 40–200% with the Scale slider in the controls panel. New references stagger automatically instead of stacking exactly on top of each other.
- **Pin a screen region**: Press `⇧⌘R`, drag a rectangle on any display, and pin that part of the screen as a live reference. Return confirms, Escape cancels.
- **Hover toolbar**: Point at a reference picture to reveal a capsule toolbar for playback, frame rate, opacity, corner radius, Spaces and always-on-top.
- **Crop and click through**: Show only a selected area. Clicks pass through the pinned picture, so you can keep using the app underneath.
- **Hide temporarily**: Press `⌥⇧⌘P` to hide or show all pictures without unpinning them.

## Install and use

1. [Download Fuwa](https://github.com/yuxino/fuwa/releases/latest), open the `.dmg`, and drag Fuwa into Applications. Requires macOS 14 or later.
2. Open Fuwa and allow Screen Recording when prompted. Window images are processed on your Mac and never uploaded.
3. Bring the window you want to pin to the front and press `⌥⌘P`. To unpin it, point at the pinned picture and press the shortcut again.

To pin part of the screen instead of a whole window, press `⇧⌘R`, drag a rectangle, then press Return. You can also pick a window from Fuwa’s menu bar icon.

Pull requests and AI-assisted contributions are welcome. See the [contribution guide](../../.github/CONTRIBUTING.md).

---

[Privacy](../privacy.md) · [Report an issue](https://github.com/yuxino/fuwa/issues) · [LINUX DO](https://linux.do)
