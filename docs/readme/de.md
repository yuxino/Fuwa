<div align="center">
  <img src="../images/app-icon.png" width="112" alt="Fuwa-App-Symbol">
  <h1>Fuwa</h1>
  <p>Ein kostenloses Open-Source-Werkzeug zum Anheften von Fenstern auf dem Mac.<br>Drücke <code>⌥⌘P</code>, um das Bild des aktiven Fensters im Vordergrund anzuheften.</p>
  <p>
    <a href="https://github.com/yuxino/fuwa/releases/latest"><img src="https://img.shields.io/github/v/release/yuxino/fuwa?style=flat&amp;logo=github&amp;logoColor=white" alt="Neueste Version"></a>
    <a href="https://github.com/yuxino/fuwa/releases"><img src="https://img.shields.io/github/downloads/yuxino/fuwa/total?style=flat&amp;labelColor=a85f82&amp;color=e889b5" alt="Downloads insgesamt"></a>
    <a href="https://github.com/yuxino/fuwa/releases/latest"><img src="https://img.shields.io/badge/macOS-14%2B-555?style=flat&amp;logo=apple&amp;logoColor=white" alt="macOS 14+"></a>
  </p>
  <p>
    <a href="https://github.com/yuxino/fuwa/actions/workflows/ci.yml?query=branch%3Amain"><img src="https://img.shields.io/github/actions/workflow/status/yuxino/fuwa/ci.yml?style=flat&amp;logo=githubactions&amp;logoColor=white&amp;branch=main&amp;event=push&amp;label=CI" alt="CI-Status auf main"></a>
    <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-green?style=flat&amp;logo=opensourceinitiative&amp;logoColor=white" alt="MIT-Lizenz"></a>
    <a href="https://github.com/yuxino/fuwa/releases/latest"><img src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2F%20Intel-555?style=flat&amp;logo=apple&amp;logoColor=white" alt="Universal-Binary: Apple Silicon und Intel"></a>
  </p>
  <p>
    <a href="https://github.com/yuxino/fuwa/releases/latest"><strong>Fuwa herunterladen</strong></a>
    · <a href="https://fuwa.yuxino.cn">Online-Demo</a>
    · <a href="../floating-reference.md">Anleitung</a>
  </p>
  <p>
    <a href="../../README.md">简体中文</a>
    · <a href="zh-TW.md">繁體中文</a>
    · <a href="en.md">English</a>
    · <a href="ja.md">日本語</a>
    · <a href="ko.md">한국어</a>
    · <a href="fr.md">Français</a>
    · <strong>Deutsch</strong>
  </p>
</div>

![Fuwa-Browser-Demo: Ein Referenzbild ist über einer Zeichenfläche angeheftet](../images/readme-preview-de.webp)

## Funktionen

- **Folgen oder frei platzieren**: Standardmäßig bewegt sich das Bild mit dem Originalfenster und ändert mit ihm seine Größe. Wechsle zum Referenzfenster, um es selbst zu verschieben, es an der unteren rechten Ecke proportional zu skalieren oder im Steuerungsbereich mit dem Regler „Skalierung“ auf 40–200 % einzustellen. Neue Referenzen werden automatisch versetzt angeordnet, statt sich exakt zu überlagern.
- **Bildschirmbereich anheften**: Drücke `⇧⌘R`, ziehe auf einem beliebigen Display ein Rechteck und hefte diesen Bildschirmbereich als Live-Referenz an. Return bestätigt, Escape bricht ab.
- **Hover-Werkzeugleiste**: Zeige auf ein Referenzbild, um eine kapselförmige Leiste einzublenden: Wiedergabe/Pause, Bildrate, Deckkraft, Eckenradius, Spaces und immer im Vordergrund.
- **Zuschneiden und durchklicken**: Zeige nur einen ausgewählten Ausschnitt. Klicks gehen durch das angeheftete Bild hindurch, sodass du die App darunter weiter bedienen kannst.
- **Vorübergehend ausblenden**: Drücke `⌥⇧⌘P`, um alle Bilder aus- oder wieder einzublenden, ohne sie zu lösen.

## Installation und Bedienung

1. [Lade Fuwa herunter](https://github.com/yuxino/fuwa/releases/latest), öffne die `.dmg`-Datei und ziehe Fuwa in den Ordner „Programme“. Du benötigst macOS 14 oder neuer.
2. Öffne Fuwa und erlaube die Bildschirmaufnahme, wenn du dazu aufgefordert wirst. Die Fensterbilder werden auf deinem Mac verarbeitet und nicht hochgeladen.
3. Hole das gewünschte Fenster in den Vordergrund und drücke `⌥⌘P`. Zum Lösen bewegst du den Zeiger über das angeheftete Bild und drückst die Tastenkombination erneut.

Um einen Teil des Bildschirms statt eines ganzen Fensters anzuheften, drücke `⇧⌘R`, ziehe ein Rechteck und drücke Return. Du kannst das Fenster auch über das Fuwa-Symbol in der Menüleiste auswählen.

Pull Requests und KI-gestützte Beiträge sind willkommen. Weitere Informationen stehen im [Leitfaden für Beiträge](../../.github/CONTRIBUTING.md).

---

[Datenschutz](../privacy.md) · [Problem melden](https://github.com/yuxino/fuwa/issues) · [LINUX DO](https://linux.do)
