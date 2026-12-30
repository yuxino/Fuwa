<div align="center">
  <a href="Resources/FuwaPortrait.png"><img src="https://cdn.jsdelivr.net/gh/yuxino/Fuwa@a1ad1ba75fcf94772ac55286f7b2316b5d2eb201/docs/brand/product-icon.png" width="96" alt="Fuwa"></a>
  <h1>Fuwa</h1>
  <p>Free, open-source window pinning for Mac.</p>
  <p>
    <a href="https://fuwa.yuxino.cn/en.html#playground"><strong>Pin a reference and sketch in your browser</strong></a>
    · <a href="https://github.com/yuxino/fuwa/releases/latest">Download for Mac</a>
    · <a href="docs/floating-reference.md#english">User guide</a>
  </p>
  <p>
    <strong>English</strong>
    · <a href="docs/readme/zh-CN.md">简体中文</a>
    · <a href="docs/readme/zh-TW.md">繁體中文</a>
    · <a href="docs/readme/ja.md">日本語</a>
    · <a href="docs/readme/ko.md">한국어</a>
    · <a href="docs/readme/fr.md">Français</a>
    · <a href="docs/readme/de.md">Deutsch</a>
  </p>
</div>

[![A pinned window in the Fuwa browser demo](docs/images/readme-preview-en.webp)](https://fuwa.yuxino.cn/en.html#playground)

Press `⌥⌘P` in Terminal and watch the output as you code. Pause a tutorial on a tricky step, or keep a reference image beside your canvas.

<a name="安装与使用"></a>

## Install and use

1. Download the DMG from [GitHub Releases](https://github.com/yuxino/fuwa/releases/latest), open it and drag Fuwa to Applications. Open Fuwa and allow **Screen Recording** in **Getting Started**. Reopen the guide with the question mark at the top right of Fuwa. Images stay on your Mac. No Accessibility permission is required.
2. Bring Terminal forward and press `⌥⌘P`. Or open **Fuwa → Choose a Window** in the menu bar, search by app name or window title, use ↑ and ↓ to select a result and press Return.
3. The live view follows its source and lets clicks through. Find Terminal in Fuwa’s list and click its **Reference Window** button with the picture-in-picture icon. Click the window title, use **Choose Area** to keep the last few lines and drag the view beside your editor.
4. Click the lock in the list to let clicks pass through the reference. Unlock it in the list or menu bar to move it, resize it or double-click it to return to Terminal.

**Minimized or closed a window?** Restore the same window and the live view usually resumes when the app sends new frames. Close it and Fuwa keeps the last available frame. It never switches to another window based on the title alone.

Reopen the document, click **Change Source** in the pin list, select the window and press Return. The reference keeps its position and relative crop. **Follow Original** tracks the new window. Show hidden pins first. This works only for window pins.

<a name="默认快捷键"></a>

## Default shortcuts

| Shortcut | Action |
| --- | --- |
| `⌥⌘P` | Pin or unpin the active window. If the pointer is over a pinned view, unpin that view. |
| `⇧⌘R` | Drag to select a region and use the arrows to adjust it, or press `⌘A` to select the entire display under the pointer. Press Return to confirm or Esc to cancel. |
| `⌥⇧⌘P` | Hide or show all views. Paused views stay paused. |
| `⌥⌘G` | Group the current reference windows into a magnetic board. |

Click the gear at the top right of Fuwa to change the pin, region and hide shortcuts in **Settings**. Pin up to 8 windows and regions in total. Drag one reference beside another to snap them into a board, then drag the gutters to resize neighbouring tiles together. Drag a grouped reference to move the board; hold Option and pull one tile out to detach it. Other windows can appear in a region as they move over it. Pausing holds a frame while the source app keeps running. Protected video may be blank.

<a name="安装包与更新"></a>

## Downloads and updates

Requires macOS 14 or later on Apple silicon or Intel. Fuwa uses a local signing certificate. It has no Apple Developer ID signature or Apple notarization. If macOS blocks it, check the download source and the SHA-256 checksum for that release.

Open **Settings → Check for Updates**, confirm the download and restart Fuwa when prompted. To roll back, quit Fuwa, download the earlier Mac DMG from [Releases](https://github.com/yuxino/fuwa/releases), verify its checksum and replace Fuwa in Applications.

---

[Privacy](docs/privacy.md#english) · [Report an issue](https://github.com/yuxino/fuwa/issues) · [Contribute](.github/CONTRIBUTING.md) · [MIT license](LICENSE) · [CI](https://github.com/yuxino/fuwa/actions/workflows/ci.yml)
