<div align="center">
  <img src="../images/app-icon.png" width="112" alt="Fuwa 應用程式圖示">
  <h1>Fuwa</h1>
  <p>免費開源的 Mac 視窗置頂工具。<br>按 <code>⌥⌘P</code>，把目前視窗的畫面固定在最前面。</p>
  <p>
    <a href="https://github.com/yuxino/fuwa/releases/latest"><img src="https://img.shields.io/github/v/release/yuxino/fuwa?style=flat&amp;logo=github&amp;logoColor=white" alt="最新版本"></a>
    <a href="https://github.com/yuxino/fuwa/releases"><img src="https://img.shields.io/github/downloads/yuxino/fuwa/total?style=flat&amp;labelColor=a85f82&amp;color=e889b5" alt="總下載量"></a>
    <a href="https://github.com/yuxino/fuwa/releases/latest"><img src="https://img.shields.io/badge/macOS-14%2B-555?style=flat&amp;logo=apple&amp;logoColor=white" alt="macOS 14+"></a>
  </p>
  <p>
    <a href="https://github.com/yuxino/fuwa/actions/workflows/ci.yml?query=branch%3Amain"><img src="https://img.shields.io/github/actions/workflow/status/yuxino/fuwa/ci.yml?style=flat&amp;logo=githubactions&amp;logoColor=white&amp;branch=main&amp;event=push&amp;label=CI" alt="main 分支 CI 狀態"></a>
    <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-green?style=flat&amp;logo=opensourceinitiative&amp;logoColor=white" alt="MIT 授權條款"></a>
    <a href="https://github.com/yuxino/fuwa/releases/latest"><img src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2F%20Intel-555?style=flat&amp;logo=apple&amp;logoColor=white" alt="通用二進位：Apple Silicon 和 Intel"></a>
  </p>
  <p>
    <a href="https://github.com/yuxino/fuwa/releases/latest"><strong>下載 Fuwa</strong></a>
    · <a href="https://fuwa.yuxino.cn">線上示範</a>
    · <a href="../floating-reference.md">使用說明</a>
  </p>
  <p>
    <a href="../../README.md">简体中文</a>
    · <strong>繁體中文</strong>
    · <a href="en.md">English</a>
    · <a href="ja.md">日本語</a>
    · <a href="ko.md">한국어</a>
    · <a href="fr.md">Français</a>
    · <a href="de.md">Deutsch</a>
  </p>
</div>

![Fuwa 網頁示範：參考圖視窗置頂在畫板上方](../images/readme-preview-zh-TW.webp)

## 功能

- **跟隨或獨立擺放**：預設跟隨原視窗移動和縮放；切換到「獨立參考視窗」後，可以自由拖動；拖曳右下角控點等比例調整大小，或在控制面板用「縮放」滑桿設為 40–200%。新增的參考視窗會自動錯開擺放，不會完全疊在一起。
- **區域置頂**：按 `⇧⌘R` 在任一顯示器上拖曳出矩形，把這塊螢幕區域固定為即時參考視窗；Return 確認，Esc 取消。
- **懸停工具列**：滑鼠移到參考畫面上即出現膠囊工具列，可暫停／播放、調整影格率、不透明度、圓角、跨空間與永遠置頂。
- **裁剪與點擊穿透**：可以只顯示選取的區域；點擊可穿透置頂畫面，繼續操作下方的 App。
- **暫時隱藏**：按 `⌥⇧⌘P` 隱藏或顯示全部畫面，不必取消固定。

## 安裝與使用

1. [下載 Fuwa](https://github.com/yuxino/fuwa/releases/latest)，打開 `.dmg`，把 Fuwa 拖進「應用程式」。需要 macOS 14 或以上版本。
2. 打開 Fuwa，依提示允許「螢幕錄製」。視窗畫面只在這台 Mac 上處理，不會上傳。
3. 切到要固定的視窗，按 `⌥⌘P`。把游標移到置頂畫面上，再按一次即可取消。

想固定螢幕上的某塊區域而不是整個視窗時，按 `⇧⌘R` 拖選後按 Return。也可以點選單列裡的 Fuwa 圖示，選擇要固定的視窗。

歡迎提交 PR，也歡迎使用 AI 輔助貢獻。詳見[貢獻指南](../../.github/CONTRIBUTING.md)。

---

[隱私說明](../privacy.md) · [問題回報](https://github.com/yuxino/fuwa/issues) · [LINUX DO](https://linux.do)
