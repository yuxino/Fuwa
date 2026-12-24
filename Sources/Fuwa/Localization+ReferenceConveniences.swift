import Foundation

extension FuwaCopy {
    static func referenceConvenienceTranslations(_ language: FuwaLanguage) -> [FuwaString: String] {
        switch language {
        case .english: [
            .lockReference: "Lock & pass clicks through", .unlockReference: "Unlock reference", .lockedReference: "Locked",
            .lockReferenceHelp: "Clicks go to the app underneath. Dragging and hover controls are off until you unlock the view in Fuwa or the menu bar.",
            .openSourceApplication: "Open Source App",
            .openSourceApplicationHelp: "Bring the app behind this picture to the front. If it has several windows, the app chooses which one appears.",
            .hoverPreview: "Enlarge on hover",
            .hoverPreviewHelp: "Point at the reference to see a larger, read-only preview. It follows the picture’s live or paused state. Move the pointer away to dismiss it.",
            .opacity: "Opacity",
            .opacityHelp: "Make this reference more transparent to see your work underneath. Hover to make it fully clear. The original window and enlarged preview are unchanged.",
            .referenceSize: "Reference Size",
            .referenceSizeSmall: "Small", .referenceSizeMedium: "Medium", .referenceSizeLarge: "Large",
            .holdToHide: "Hold ⌃⌥ to hide pictures",
            .holdToHideNote: "Hold Control and Option together to hide all pictures temporarily. Release either key to restore their visibility. Other keyboard actions remain unchanged."
        ]
        case .simplifiedChinese: [
            .lockReference: "锁定并允许点击穿透", .unlockReference: "解锁参考窗", .lockedReference: "已锁定",
            .lockReferenceHelp: "锁定后，点击会穿透到下方的应用。要重新拖动参考窗或使用悬停工具栏，请在置顶列表或菜单栏中解锁。",
            .openSourceApplication: "切回来源应用",
            .openSourceApplicationHelp: "切回提供画面的应用。如果它有多个窗口，由应用决定显示哪一个。",
            .hoverPreview: "悬停时放大预览",
            .hoverPreviewHelp: "把指针移到未锁定的参考窗上可放大预览，移开后收起。预览不能直接操作，会跟着参考窗一起暂停或更新。",
            .opacity: "不透明度",
            .opacityHelp: "调低不透明度可看清下方的内容。参考窗未锁定时，移入指针会暂时恢复完全不透明。原窗口和放大预览不受影响。",
            .referenceSize: "参考窗大小",
            .referenceSizeSmall: "小", .referenceSizeMedium: "中", .referenceSizeLarge: "大",
            .holdToHide: "按住 ⌃⌥ 暂时隐藏浮窗",
            .holdToHideNote: "只按住 Control 和 Option 时隐藏全部浮窗，松开任一键即可恢复原来的显示状态。不会拦截其他按键。"
        ]
        case .traditionalChinese: [
            .lockReference: "鎖定並允許點按穿透", .unlockReference: "解鎖參考視窗", .lockedReference: "已鎖定",
            .lockReferenceHelp: "鎖定後可直接點按下方的 App。若要再次拖曳參考視窗或使用浮動工具列，請在置頂清單或選單列解鎖。",
            .openSourceApplication: "切回來源 App",
            .openSourceApplicationHelp: "切回提供畫面的 App。若有多個視窗，由 App 決定顯示哪一個。",
            .hoverPreview: "停留時放大預覽",
            .hoverPreviewHelp: "將指標移到未鎖定的參考視窗上即可放大預覽，移開後收起。預覽無法直接操作，會跟著參考視窗一起暫停或更新。",
            .opacity: "不透明度",
            .opacityHelp: "調低不透明度可看清下方的內容。參考視窗未鎖定時，移入指標會暫時恢復完全不透明。原視窗和放大預覽不受影響。",
            .referenceSize: "參考視窗大小",
            .referenceSizeSmall: "小", .referenceSizeMedium: "中", .referenceSizeLarge: "大",
            .holdToHide: "按住 ⌃⌥ 暫時隱藏浮窗",
            .holdToHideNote: "只按住 Control 和 Option 時會隱藏所有浮窗，放開任一鍵即可恢復原本的顯示狀態。不會攔截其他按鍵。"
        ]
        case .japanese: [
            .lockReference: "固定してクリックを透過", .unlockReference: "ロックを解除", .lockedReference: "ロック中",
            .lockReferenceHelp: "下のアプリをクリックできます。移動やホバー操作を使うには、Fuwa またはメニューバーでロックを解除します。",
            .openSourceApplication: "元のアプリを開く",
            .openSourceApplicationHelp: "この映像の元のアプリを最前面に表示します。複数のウィンドウがある場合、どれを表示するかはアプリが決めます。",
            .hoverPreview: "ポインタを重ねて拡大",
            .hoverPreviewHelp: "参考ウィンドウにポインタを重ねると、操作できない拡大プレビューを表示します。映像の再生・一時停止の状態に従います。ポインタを離すと閉じます。",
            .opacity: "不透明度",
            .opacityHelp: "参考ウィンドウを半透明にして、下の作業内容を見やすくします。ポインタを重ねると不透明になり、離すと設定値に戻ります。元のウィンドウと拡大プレビューは変わりません。",
            .referenceSize: "参考ウィンドウのサイズ",
            .referenceSizeSmall: "小", .referenceSizeMedium: "中", .referenceSizeLarge: "大",
            .holdToHide: "⌃⌥ を押している間は映像を隠す",
            .holdToHideNote: "Control と Option を同時に押している間、すべての映像を一時的に隠します。どちらかを離すと元の表示状態に戻ります。ほかのキー操作は妨げません。"
        ]
        case .korean: [
            .lockReference: "잠그고 클릭 통과", .unlockReference: "참고 창 잠금 해제", .lockedReference: "잠김",
            .lockReferenceHelp: "아래에 있는 앱을 클릭할 수 있습니다. 창을 움직이거나 도구 막대를 사용하려면 Fuwa 창이나 메뉴 막대에서 잠금을 해제하세요.",
            .openSourceApplication: "원본 앱 열기",
            .openSourceApplicationHelp: "이 화면의 원본 앱을 앞으로 가져옵니다. 창이 여러 개면 어떤 창을 표시할지는 앱에서 결정합니다.",
            .hoverPreview: "마우스를 올리면 확대",
            .hoverPreviewHelp: "참고 창에 마우스를 올리면 조작할 수 없는 확대 미리보기를 표시합니다. 화면의 재생 또는 일시 정지 상태를 따릅니다. 마우스를 떼면 닫힙니다.",
            .opacity: "불투명도",
            .opacityHelp: "참고 창을 반투명하게 하여 아래 작업을 볼 수 있습니다. 마우스를 올리면 선명해지고 떼면 설정값으로 돌아갑니다. 원래 창과 확대 미리보기는 바뀌지 않습니다.",
            .referenceSize: "참고 창 크기",
            .referenceSizeSmall: "작게", .referenceSizeMedium: "중간", .referenceSizeLarge: "크게",
            .holdToHide: "⌃⌥를 누르는 동안 화면 숨기기",
            .holdToHideNote: "Control과 Option을 함께 누르면 모든 화면을 잠시 숨깁니다. 둘 중 하나를 놓으면 이전 표시 상태로 돌아갑니다. 다른 키보드 동작은 차단하지 않습니다."
        ]
        case .french: [
            .lockReference: "Verrouiller et laisser passer les clics", .unlockReference: "Déverrouiller la vue", .lockedReference: "Verrouillée",
            .lockReferenceHelp: "Les clics atteignent l’app en dessous. Déverrouillez la vue dans Fuwa ou dans la barre des menus pour la déplacer ou utiliser les commandes au survol.",
            .openSourceApplication: "Ouvrir l’app source",
            .openSourceApplicationHelp: "Place l’app à l’origine de cette image au premier plan. Si elle a plusieurs fenêtres, l’app choisit celle à afficher.",
            .hoverPreview: "Agrandir au survol",
            .hoverPreviewHelp: "Survolez la référence pour afficher un aperçu agrandi, sans interaction. Il suit l’état de lecture ou de pause de l’image. Éloignez le pointeur pour le fermer.",
            .opacity: "Opacité",
            .opacityHelp: "Rendez la référence transparente pour voir votre travail en dessous. Le survol la rend opaque ; éloigner le pointeur rétablit le réglage. L’original et l’aperçu agrandi ne changent pas.",
            .referenceSize: "Taille de la référence",
            .referenceSizeSmall: "Petite", .referenceSizeMedium: "Moyenne", .referenceSizeLarge: "Grande",
            .holdToHide: "Maintenir ⌃⌥ pour masquer les images",
            .holdToHideNote: "Maintenez Contrôle et Option ensemble pour masquer temporairement toutes les images. Relâchez l’une des touches pour rétablir leur visibilité. Les autres actions du clavier restent disponibles."
        ]
        case .german: [
            .lockReference: "Sperren und Klicks durchlassen", .unlockReference: "Referenz entsperren", .lockedReference: "Gesperrt",
            .lockReferenceHelp: "Klicks erreichen die App darunter. Entsperre die Ansicht in Fuwa oder in der Menüleiste, um sie zu verschieben oder die Schwebesteuerung zu nutzen.",
            .openSourceApplication: "Quell-App öffnen",
            .openSourceApplicationHelp: "Holt die App hinter diesem Bild in den Vordergrund. Bei mehreren Fenstern entscheidet die App, welches angezeigt wird.",
            .hoverPreview: "Beim Darüberfahren vergrößern",
            .hoverPreviewHelp: "Bewege den Mauszeiger über die Referenz, um eine größere Vorschau ohne Bedienung zu sehen. Sie folgt dem Live- oder Pausenzustand des Bildes. Bewege den Mauszeiger weg, um sie zu schließen.",
            .opacity: "Deckkraft",
            .opacityHelp: "Mache die Referenz transparent, um deine Arbeit darunter zu sehen. Beim Darüberfahren wird sie klar, danach gilt wieder der eingestellte Wert. Original und vergrößerte Vorschau bleiben unverändert.",
            .referenceSize: "Referenzgröße",
            .referenceSizeSmall: "Klein", .referenceSizeMedium: "Mittel", .referenceSizeLarge: "Groß",
            .holdToHide: "⌃⌥ gedrückt halten, um Bilder auszublenden",
            .holdToHideNote: "Halte Control und Option gleichzeitig gedrückt, um alle Bilder vorübergehend auszublenden. Lass eine Taste los, um die vorherige Sichtbarkeit wiederherzustellen. Andere Tastaturaktionen bleiben unverändert."
        ]
        }
    }
}
