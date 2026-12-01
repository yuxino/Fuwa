<div align="center">
  <img src="../images/app-icon.png" width="112" alt="Fuwa アプリアイコン">
  <h1>Fuwa</h1>
  <p>無料のオープンソース Mac ウインドウ固定ツールです。<br><code>⌥⌘P</code> を押して、現在のウインドウの映像を最前面に固定できます。</p>
  <p>
    <a href="https://github.com/yuxino/fuwa/releases/latest"><img src="https://img.shields.io/github/v/release/yuxino/fuwa?style=flat&amp;logo=github&amp;logoColor=white" alt="最新バージョン"></a>
    <a href="https://github.com/yuxino/fuwa/releases"><img src="https://img.shields.io/github/downloads/yuxino/fuwa/total?style=flat&amp;labelColor=a85f82&amp;color=e889b5" alt="総ダウンロード数"></a>
    <a href="https://github.com/yuxino/fuwa/releases/latest"><img src="https://img.shields.io/badge/macOS-14%2B-555?style=flat&amp;logo=apple&amp;logoColor=white" alt="macOS 14+"></a>
  </p>
  <p>
    <a href="https://github.com/yuxino/fuwa/actions/workflows/ci.yml?query=branch%3Amain"><img src="https://img.shields.io/github/actions/workflow/status/yuxino/fuwa/ci.yml?style=flat&amp;logo=githubactions&amp;logoColor=white&amp;branch=main&amp;event=push&amp;label=CI" alt="main ブランチの CI ステータス"></a>
    <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-green?style=flat&amp;logo=opensourceinitiative&amp;logoColor=white" alt="MIT ライセンス"></a>
    <a href="https://github.com/yuxino/fuwa/releases/latest"><img src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2F%20Intel-555?style=flat&amp;logo=apple&amp;logoColor=white" alt="ユニバーサルバイナリ：Apple Silicon と Intel"></a>
  </p>
  <p>
    <a href="https://github.com/yuxino/fuwa/releases/latest"><strong>Fuwa をダウンロード</strong></a>
    · <a href="https://fuwa.yuxino.cn">オンラインデモ</a>
    · <a href="../floating-reference.md">使い方</a>
  </p>
  <p>
    <a href="../../README.md">简体中文</a>
    · <a href="zh-TW.md">繁體中文</a>
    · <a href="en.md">English</a>
    · <strong>日本語</strong>
    · <a href="ko.md">한국어</a>
    · <a href="fr.md">Français</a>
    · <a href="de.md">Deutsch</a>
  </p>
</div>

![Fuwa ブラウザデモ：キャンバスの上に参考画像ウインドウを固定した状態](../images/readme-preview-ja.webp)

## 機能

- **追従と独立配置**：デフォルトでは、元のウインドウの移動とリサイズに映像が追従します。「独立した参考ウインドウ」に切り替えると自由に移動でき、右下のハンドルをドラッグして縦横比を保ったままリサイズするか、コントロールパネルの「スケール」スライダーで 40〜200% に設定できます。新しい参考ウインドウは自動的にずれて配置され、完全に重なりません。
- **画面領域の固定**：`⇧⌘R` を押して任意のディスプレイ上で矩形をドラッグすると、その画面領域をライブ参考ウインドウとして固定できます。Return で確定、Esc でキャンセル。
- **ホバーツールバー**：参考映像にポインタを乗せるとカプセル型ツールバーが現れ、再生／一時停止、フレームレート、不透明度、角の丸み、スペース、常に最前面を操作できます。
- **範囲選択とクリックの通過**：選択した範囲だけを表示できます。クリックは固定した映像を通り抜けるため、下のアプリを操作できます。
- **一時的な非表示**：`⌥⇧⌘P` を押すと、固定を解除せずにすべての映像を非表示・再表示できます。

## インストールと使い方

1. [Fuwa をダウンロード](https://github.com/yuxino/fuwa/releases/latest)し、`.dmg` を開いて Fuwa を「アプリケーション」フォルダにドラッグします。macOS 14 以降が必要です。
2. Fuwa を開き、案内に従って「画面収録」を許可します。ウインドウの映像はこの Mac 内だけで処理され、アップロードされません。
3. 固定したいウインドウを手前に出して `⌥⌘P` を押します。解除するには、固定した映像にポインタを合わせてもう一度押します。

ウインドウ全体ではなく画面の一部を固定するには、`⇧⌘R` でドラッグ選択して Return を押します。メニューバーの Fuwa アイコンから、固定したいウインドウを選ぶこともできます。

PR や AI を活用した貢献を歓迎します。詳しくは[貢献ガイド](../../.github/CONTRIBUTING.md)をご覧ください。

---

[プライバシー](../privacy.md) · [問題を報告](https://github.com/yuxino/fuwa/issues) · [LINUX DO](https://linux.do)
