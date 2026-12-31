<div align="center">
  <a href="../../Resources/FuwaPortrait.png"><img src="https://cdn.jsdelivr.net/gh/yuxino/Fuwa@a1ad1ba75fcf94772ac55286f7b2316b5d2eb201/docs/brand/product-icon.png" width="96" alt="Fuwa"></a>
  <h1>Fuwa</h1>
  <p>Une app libre et gratuite pour épingler des fenêtres sur Mac.</p>
  <p>
    <a href="https://fuwa.yuxino.cn/fr.html#playground"><strong>Épingler un modèle et dessiner dans le navigateur</strong></a>
    · <a href="https://github.com/yuxino/fuwa/releases/latest">Télécharger pour Mac</a>
    · <a href="../floating-reference.md#english">Guide en anglais et en chinois</a>
  </p>
  <p>
    <a href="../../README.md">English</a>
    · <a href="zh-CN.md">简体中文</a>
    · <a href="zh-TW.md">繁體中文</a>
    · <a href="ja.md">日本語</a>
    · <a href="ko.md">한국어</a>
    · <strong>Français</strong>
    · <a href="de.md">Deutsch</a>
  </p>
</div>

[![Fenêtre épinglée dans la démo en ligne de Fuwa](../images/readme-preview-fr.webp)](https://fuwa.yuxino.cn/fr.html#playground)

Dans Terminal, appuyez sur `⌥⌘P` pour suivre la sortie de vos commandes pendant que vous codez. Figez un tutoriel sur une étape délicate ou gardez un modèle à côté de votre dessin.

## Installation et utilisation

1. Téléchargez le DMG sur [GitHub Releases](https://github.com/yuxino/fuwa/releases/latest), ouvrez-le et faites glisser Fuwa dans Applications. Ouvrez Fuwa et autorisez l’**enregistrement de l’écran** dans **Premiers pas**. Le point d’interrogation en haut à droite permet de rouvrir ce guide. Les images restent sur votre Mac. Aucune autorisation d’accessibilité n’est requise.
2. Placez Terminal au premier plan et appuyez sur `⌥⌘P`. Vous pouvez aussi ouvrir **Fuwa → Choisir une fenêtre** dans la barre des menus, chercher le nom de l’app ou le titre de la fenêtre, puis sélectionner le résultat avec ↑ et ↓ et appuyer sur Retour.
3. Par défaut, la vue suit la fenêtre d’origine et laisse passer les clics. Dans la liste de Fuwa, repérez la ligne de Terminal et cliquez sur **Fenêtre de référence** (icône d’incrustation). Cliquez sur le titre de la fenêtre, puis sur **Choisir une zone**. Sélectionnez les dernières lignes et faites glisser la vue à côté de votre éditeur.
4. Cliquez sur le cadenas dans la liste pour laisser passer les clics. Déverrouillez la vue dans la liste ou la barre des menus pour la déplacer, la redimensionner ou revenir à Terminal par un double-clic.

**Vous avez réduit ou fermé la fenêtre ?** Si vous réaffichez la même fenêtre, la vue reprend généralement dès que l’app fournit de nouvelles images. Si vous la fermez, Fuwa garde la dernière image sans basculer vers une fenêtre du même nom.

Rouvrez le document et cliquez sur **Changer de source** dans la liste de Fuwa. Choisissez la fenêtre et appuyez sur Retour. La fenêtre de référence reste en place et le cadrage s’adapte aux dimensions de la nouvelle fenêtre. En mode **Suivre l’original**, la vue suit la nouvelle fenêtre. Réaffichez d’abord les vues masquées. Cette option ne s’applique pas aux zones d’écran.

## Raccourcis par défaut

| Raccourci | Action |
| --- | --- |
| `⌥⌘P` | Épingler ou détacher la fenêtre active. Si le pointeur survole une vue épinglée, le raccourci détache cette vue. |
| `⇧⌘R` | Tracer une zone et la déplacer avec les flèches, ou appuyer sur `⌘A` pour sélectionner tout l’écran où se trouve le pointeur. Confirmer avec Retour ou annuler avec Échap. |
| `⌥⇧⌘P` | Masquer ou réafficher toutes les vues en conservant les pauses. |
| `⌥⌘G` | Grouper les fenêtres de référence actuelles en un tableau magnétique. |

Cliquez sur la roue dentée en haut à droite pour modifier les raccourcis d’épinglage, de zone et de masquage dans **Réglages**. Vous pouvez épingler jusqu’à 8 vues, fenêtres et zones confondues. Faites glisser une référence près d’une autre pour les aimanter en tableau, puis faites glisser les gouttières pour redimensionner les vues voisines ensemble. Faites glisser une référence groupée pour déplacer tout le tableau ; maintenez Option et tirez une vue au-delà du seuil pour la détacher. Les fenêtres qui passent sur une zone apparaissent dans la vue. La pause fige l’image pendant que l’app d’origine continue de fonctionner. Les vidéos protégées peuvent rester noires.

## Téléchargement et mises à jour

Fuwa fonctionne sous macOS 14 ou version ultérieure, sur Mac à puce Apple ou à processeur Intel. L’app est signée avec un certificat local. Elle n’a ni signature Apple Developer ID ni notarisation Apple. Si macOS bloque son ouverture, vérifiez la provenance du fichier et sa somme de contrôle SHA-256 pour cette version.

Ouvrez **Réglages → Rechercher une mise à jour**, confirmez le téléchargement et redémarrez Fuwa à l’invite. Pour revenir en arrière, quittez Fuwa et téléchargez le DMG Mac de la [version souhaitée](https://github.com/yuxino/fuwa/releases). Vérifiez sa somme de contrôle avant de remplacer Fuwa dans Applications.

---

[Confidentialité](../privacy.md#english) · [Signaler un problème](https://github.com/yuxino/fuwa/issues) · [Contribuer](../../.github/CONTRIBUTING.md) · [Licence MIT](../../LICENSE) · [CI](https://github.com/yuxino/fuwa/actions/workflows/ci.yml)
