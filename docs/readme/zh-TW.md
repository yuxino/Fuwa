<div align="center">
  <a href="../../Resources/FuwaPortrait.png"><img src="https://cdn.jsdelivr.net/gh/yuxino/Fuwa@a1ad1ba75fcf94772ac55286f7b2316b5d2eb201/docs/brand/product-icon.png" width="96" alt="Fuwa"></a>
  <h1>Fuwa</h1>
  <p>免費開源的 Mac 視窗置頂工具。</p>
  <p>
    <a href="https://fuwa.yuxino.cn/zh-Hant.html#playground"><strong>試著把參考圖置頂，再畫幾筆</strong></a>
    · <a href="https://github.com/yuxino/fuwa/releases/latest">下載 Mac 版</a>
    · <a href="../floating-reference.md#中文">使用指南</a>
  </p>
  <p>
    <a href="../../README.md">English</a>
    · <a href="zh-CN.md">简体中文</a>
    · <strong>繁體中文</strong>
    · <a href="ja.md">日本語</a>
    · <a href="ko.md">한국어</a>
    · <a href="fr.md">Français</a>
    · <a href="de.md">Deutsch</a>
  </p>
</div>

[![Fuwa 網頁示範中的置頂視窗](../images/readme-preview-zh-TW.webp)](https://fuwa.yuxino.cn/zh-Hant.html#playground)

在終端機按 `⌥⌘P`，切回編輯器也能看見最新輸出。跟著教學操作時，讓畫面停在關鍵步驟。畫圖時，把參考圖放在畫布旁邊。

## 安裝與使用

1. 從 [GitHub Releases](https://github.com/yuxino/fuwa/releases/latest) 下載 DMG，開啟後將 Fuwa 拖入「應用程式」。開啟 Fuwa，在「使用指南」中允許「螢幕錄製」。點按主視窗右上角的問號，隨時可以再看指南。無須輔助使用權限，畫面只在本機處理。
2. 切換到終端機，按 `⌥⌘P`。也可以從選單列的 Fuwa →「選擇視窗」搜尋 App 名稱或視窗標題，按 ↑ ↓ 選擇，再按 Return 置頂。
3. 浮窗預設會跟隨原視窗，仍可點按下方的內容。在 Fuwa 的置頂清單中，找到終端機那一列，點按子母畫面按鈕「獨立參考視窗」。點按視窗標題，選擇「裁切畫面」，只留下最後幾行，再把參考視窗拖到編輯器旁。
4. 點按同一列的鎖頭，就能直接操作參考視窗下方的 App。在清單或選單列解除鎖定後，可以拖曳、縮放，也可以按兩下參考視窗回到終端機。

**原視窗縮到最小或關閉了嗎？** 還原同一個視窗後，只要原 App 繼續更新畫面，浮窗通常就會自動恢復。關閉視窗後，Fuwa 會保留最後一格畫面，不會自動切換到同名視窗。

重新打開文件，在置頂清單點按「更換來源」，用 ↑ ↓ 選取視窗，按 Return 確認。獨立參考視窗會保留位置和相對裁切範圍，跟隨模式則會跟著新視窗移動。若浮窗已隱藏，請先顯示。螢幕區域不支援更換來源。

## 預設快速鍵

| 快速鍵 | 操作 |
| --- | --- |
| `⌥⌘P` | 置頂目前的視窗或取消置頂。指標停在浮窗上時，取消該浮窗的置頂。 |
| `⇧⌘R` | 拖曳框選螢幕區域，用方向鍵微調位置。也可按 `⌘A` 選取指標所在的整個螢幕。按 Return 確認或 Esc 取消。 |
| `⌥⇧⌘P` | 隱藏或顯示所有浮窗，保留暫停狀態。 |
| `⌥⌘G` | 把目前的參考視窗組成一塊磁吸參考板。 |

點按主視窗右上角的齒輪，開啟「設定」即可更改置頂、選取範圍和隱藏這三組快速鍵。視窗與區域合計最多置頂 8 個。把一個參考視窗拖到另一個旁邊即可吸附成參考板，再拖曳中間的縫隙可一起調整相鄰畫面。拖曳已組合的參考視窗會移動整塊板；按住 Option 再拉出其中一塊即可分離。螢幕區域也會顯示移入選取範圍的其他視窗。暫停畫面時原本的 App 繼續執行。受保護的影片可能無法顯示。

## 安裝檔與更新

需要 macOS 14 或以上版本，支援 Apple 晶片與 Intel。Fuwa 使用本機憑證簽署，未使用 Apple Developer ID，也未經 Apple 公證。若系統阻擋開啟，請先核對下載來源和同版本的 SHA-256 校驗值。

在「設定」中按「檢查更新」，確認下載後依提示重新啟動 Fuwa。要還原舊版，請結束 Fuwa，從[歷次版本](https://github.com/yuxino/fuwa/releases)下載並核對舊版 DMG，再取代「應用程式」中的 Fuwa。

---

[隱私權說明](../privacy.md#中文) · [回報問題](https://github.com/yuxino/fuwa/issues) · [參與貢獻](../../.github/CONTRIBUTING.md) · [MIT 授權條款](../../LICENSE) · [CI](https://github.com/yuxino/fuwa/actions/workflows/ci.yml)
