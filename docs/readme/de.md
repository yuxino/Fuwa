<div align="center">
  <a href="../../Resources/FuwaPortrait.png"><img src="https://cdn.jsdelivr.net/gh/yuxino/Fuwa@a1ad1ba75fcf94772ac55286f7b2316b5d2eb201/docs/brand/product-icon.png" width="96" alt="Fuwa"></a>
  <h1>Fuwa</h1>
  <p>Kostenlose Open-Source-App zum Anheften von Fenstern auf dem Mac.</p>
  <p>
    <a href="https://fuwa.yuxino.cn/de.html#playground"><strong>Im Browser eine Vorlage anheften und zeichnen</strong></a>
    · <a href="https://github.com/yuxino/fuwa/releases/latest">Für Mac laden</a>
    · <a href="../floating-reference.md#english">Anleitung auf Englisch und Chinesisch</a>
  </p>
  <p>
    <a href="../../README.md">English</a>
    · <a href="zh-CN.md">简体中文</a>
    · <a href="zh-TW.md">繁體中文</a>
    · <a href="ja.md">日本語</a>
    · <a href="ko.md">한국어</a>
    · <a href="fr.md">Français</a>
    · <strong>Deutsch</strong>
  </p>
</div>

[![Angeheftetes Fenster in der Browserdemo von Fuwa](../images/readme-preview-de.webp)](https://fuwa.yuxino.cn/de.html#playground)

Drücke im Terminal `⌥⌘P`, um die Ausgabe beim Programmieren im Blick zu behalten. Halte ein Tutorial an einer kniffligen Stelle an oder lege deine Vorlage neben die Zeichenfläche.

## Installation und Bedienung

1. Lade die DMG-Datei von [GitHub Releases](https://github.com/yuxino/fuwa/releases/latest), öffne sie und ziehe Fuwa in den Ordner „Programme“. Öffne Fuwa und erlaube unter **Erste Schritte** die **Bildschirmaufnahme**. Über das Fragezeichen oben rechts öffnest du die Anleitung erneut. Die Bilder bleiben auf deinem Mac. Der Zugriff auf Bedienungshilfen ist nicht erforderlich.
2. Hol das Terminal in den Vordergrund und drücke `⌥⌘P`. Über **Fuwa → Fenster auswählen** in der Menüleiste kannst du auch nach dem App-Namen oder Fenstertitel suchen. Wähle das Fenster mit ↑ und ↓ aus und drücke die Eingabetaste.
3. Standardmäßig folgt das Bild dem Originalfenster und lässt Klicks durch. Klicke in der Terminal-Zeile der Fuwa-Liste auf **Referenzfenster** (Bild-in-Bild-Symbol). Klicke auf den Fenstertitel, schneide das Bild mit **Bereich wählen** auf die letzten Zeilen zu und ziehe es neben deinen Editor.
4. Klicke in der Liste auf das Schloss, um die Inhalte darunter anzuklicken. Entsperre die Ansicht in der Liste oder Menüleiste. Jetzt kannst du sie verschieben, ihre Größe ändern oder per Doppelklick zum Terminal zurückkehren.

**Fenster minimiert oder geschlossen?** Stellst du dasselbe Fenster wieder her, läuft die Ansicht meist weiter, sobald die App neue Bilder liefert. Schließt du das Fenster, bleibt das letzte Bild stehen. Fuwa wechselt nie allein aufgrund des Titels zu einem anderen Fenster.

Öffne das Dokument erneut und klicke in der Fuwa-Liste auf **Quelle ändern**. Wähle das Fenster aus und drücke die Eingabetaste. Das Referenzfenster bleibt an seinem Platz, der Ausschnitt passt sich proportional an. Im Modus **Original folgen** folgt die Ansicht dem neuen Fenster. Blende die Ansicht bei Bedarf zuerst ein. Bei Bildschirmbereichen lässt sich die Quelle nicht ändern.

## Standardkurzbefehle

| Kurzbefehl | Aktion |
| --- | --- |
| `⌥⌘P` | Das aktive Fenster anheften oder lösen. Liegt der Zeiger auf einer angehefteten Ansicht, wird diese gelöst. |
| `⇧⌘R` | Ein Rechteck aufziehen und mit den Pfeiltasten verschieben oder mit `⌘A` den gesamten Bildschirm unter dem Zeiger auswählen. Mit der Eingabetaste bestätigen oder mit Esc abbrechen. |
| `⌥⇧⌘P` | Alle Ansichten aus- oder einblenden. Angehaltene Bilder bleiben angehalten. |
| `⌥⌘G` | Die aktuellen Referenzfenster zu einer magnetischen Tafel gruppieren. |

Über das Zahnrad oben rechts öffnest du die **Einstellungen** und kannst die Kurzbefehle für Anheften, Bereich und Ausblenden ändern. Insgesamt lassen sich bis zu 8 Fenster und Bereiche anheften. Ziehe eine Referenz neben eine andere, damit sie zu einer Tafel einrastet, und ziehe die Zwischenräume, um benachbarte Kacheln gemeinsam zu skalieren. Ziehe eine gruppierte Referenz, um die ganze Tafel zu bewegen; halte Option gedrückt und ziehe eine Kachel über die Lösschwelle hinaus, um sie zu lösen. Schiebst du ein Fenster über einen ausgewählten Bereich, erscheint es im Bild. Bei einer Pause läuft die ursprüngliche App weiter. Geschützte Videos bleiben möglicherweise schwarz.

## Download und Updates

Fuwa läuft ab macOS 14 auf Macs mit Apple-Chip oder Intel-Prozessor. Die App ist mit einem lokalen Zertifikat signiert. Sie trägt keine Signatur mit einer Apple Developer ID und wurde von Apple nicht notarisiert. Falls macOS den Start blockiert, prüfe die Downloadquelle und die SHA-256-Prüfsumme dieser Version.

Wähle **Einstellungen → Nach Updates suchen**, bestätige den Download und starte Fuwa nach Aufforderung neu. Um zu einer früheren Version zurückzukehren, beende Fuwa und lade die entsprechende Mac-DMG-Datei aus den [Releases](https://github.com/yuxino/fuwa/releases). Vergleiche die Prüfsumme und ersetze Fuwa im Ordner „Programme“.

---

[Datenschutz](../privacy.md#english) · [Problem melden](https://github.com/yuxino/fuwa/issues) · [Mitwirken](../../.github/CONTRIBUTING.md) · [MIT-Lizenz](../../LICENSE) · [CI](https://github.com/yuxino/fuwa/actions/workflows/ci.yml)
