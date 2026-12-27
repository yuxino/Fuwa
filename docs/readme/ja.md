<div align="center">
  <a href="../../Resources/FuwaPortrait.png"><img src="https://cdn.jsdelivr.net/gh/yuxino/Fuwa@a1ad1ba75fcf94772ac55286f7b2316b5d2eb201/docs/brand/product-icon.png" width="96" alt="Fuwa"></a>
  <h1>Fuwa</h1>
  <p>Mac のウィンドウを手前に固定できる無料のオープンソースアプリ。</p>
  <p>
    <a href="https://fuwa.yuxino.cn/ja.html#playground"><strong>ブラウザで画像を固定して描いてみる</strong></a>
    · <a href="https://github.com/yuxino/fuwa/releases/latest">Mac 版をダウンロード</a>
    · <a href="../floating-reference.md#english">使い方（英語・中国語）</a>
  </p>
  <p>
    <a href="../../README.md">English</a>
    · <a href="zh-CN.md">简体中文</a>
    · <a href="zh-TW.md">繁體中文</a>
    · <strong>日本語</strong>
    · <a href="ko.md">한국어</a>
    · <a href="fr.md">Français</a>
    · <a href="de.md">Deutsch</a>
  </p>
</div>

[![Fuwa のブラウザデモでウィンドウを固定した様子](../images/readme-preview-ja.webp)](https://fuwa.yuxino.cn/ja.html#playground)

<br>ターミナルで `⌥⌘P` を押すと、コードを書きながら実行結果を確認できます。解説動画を手順の途中で止めたり、資料の画像をキャンバスの横に置いたりできます。

## インストールと使い方

1. [GitHub Releases](https://github.com/yuxino/fuwa/releases/latest) から DMG をダウンロードして開き、Fuwa を「アプリケーション」にドラッグします。Fuwa を開き、「使い方」で「画面収録」を許可します。右上の「？」からいつでも「使い方」を開けます。映像は Mac 内で処理します。「アクセシビリティ」の許可は不要です。
2. ターミナルを手前に出して `⌥⌘P` を押します。メニューバーの Fuwa →「ウィンドウを選択」からアプリ名やウィンドウのタイトルで検索し、↑ と ↓ で選んで Return で固定することもできます。
3. 初期設定では映像が元のウィンドウに追従し、下のウィンドウをクリックできます。Fuwa の一覧でターミナルの行にある「独立した参考ウィンドウ」（ピクチャ・イン・ピクチャのアイコン）をクリックします。タイトルをクリックし、「範囲を選択」でログの最後の数行を切り取ってエディタの横に移動します。
4. 一覧の鍵のボタンを押すと、参考ウィンドウの下をクリックできます。一覧かメニューバーでロックを解除すると、移動やサイズ変更ができ、ダブルクリックでターミナルに戻れます。

**最小化したときや閉じたときは？** 同じウィンドウを元に戻すと、通常はアプリが画面を更新した時点でライブ表示が再開します。閉じた場合は最後の映像が残り、同じタイトルの別のウィンドウに自動で切り替わることはありません。

書類を開き直したら、Fuwa の一覧で「表示元を変更」をクリックし、ウィンドウを選んで Return を押します。参考ウィンドウは位置と切り取り範囲の比率を保ち、追従モードでは新しいウィンドウに追従します。非表示の場合は先に再表示してください。固定した画面領域の表示元は変更できません。

## 初期設定のショートカット

| キー | 操作 |
| --- | --- |
| `⌥⌘P` | 使用中のウィンドウを固定または解除。固定した映像にポインタが重なっているときは、その映像の固定を解除します。 |
| `⇧⌘R` | ドラッグで範囲を選び、矢印キーで位置を調整します。`⌘A` でポインタのある画面全体を選べます。Return で確定、Esc でキャンセルします。 |
| `⌥⇧⌘P` | すべての映像を隠す、または再表示。一時停止の状態は変わりません。 |

右上の歯車から「設定」を開くと、3 つのショートカットを変更できます。固定できるのはウィンドウと画面の領域を合わせて最大 8 件です。画面の領域には、そこに重なった別のウィンドウも映ります。一時停止しても元のアプリは動き続けます。保護された動画は表示されない場合があります。

## 配布形式とアップデート

macOS 14 以降の Apple シリコン搭載 Mac と Intel 搭載 Mac に対応しています。Fuwa はローカル証明書で署名しています。Apple Developer ID による署名と Apple の公証はありません。起動がブロックされたら、配布元とそのバージョンの SHA-256 チェックサムを確認してください。

「設定」→「更新を確認」でダウンロードを承認し、案内に従って Fuwa を再起動します。旧バージョンに戻すには、Fuwa を終了し、[リリース一覧](https://github.com/yuxino/fuwa/releases)から目的の Mac 版 DMG をダウンロードします。チェックサムを確認してから「アプリケーション」の Fuwa を置き換えてください。

---

[プライバシー](../privacy.md#english) · [問題を報告](https://github.com/yuxino/fuwa/issues) · [開発に参加](../../.github/CONTRIBUTING.md) · [MIT ライセンス](../../LICENSE) · [CI](https://github.com/yuxino/fuwa/actions/workflows/ci.yml)
