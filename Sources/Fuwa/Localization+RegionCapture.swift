import Foundation

extension FuwaCopy {
    static func regionCaptureTranslations(_ language: FuwaLanguage) -> [FuwaString: String] {
        switch language {
        case .english: [
            .selectRegion: "Select Region",
            .regionShortcut: "Select-region shortcut",
            .regionShortcutNote: "Press this shortcut to drag a rectangle on any display and pin it as a live reference.",
            .regionOverlayInstructions: "Drag to select · ⌘A for the display under the pointer · Arrow keys to move · Return to pin · Esc to cancel",
            .regionPin: "Region",
            .regionDisplayTitle: "Display {number}",
            .cornerRadius: "Corner Radius",
            .cornerRadiusHelp: "Round the corners of this reference picture.",
            .referenceScale: "Scale",
            .referenceScaleHelp: "Resize the mirror without changing what it captures.",
            .alwaysOnTop: "Always on Top",
            .alwaysOnTopHelp: "Keep this picture above other windows. Turn off to let it sit behind them.",
            .errorRegionDisplayUnavailable: "That display is no longer available.",
            .errorRegionSelectionInvalid: "The selected region is too small to capture."
        ]
        case .simplifiedChinese: [
            .selectRegion: "置顶屏幕区域",
            .regionShortcut: "置顶屏幕区域的快捷键",
            .regionShortcutNote: "在任一显示器上拖动框选，或按 ⌘A 选中指针所在的整块屏幕。按回车即可在独立参考窗中显示选区。",
            .regionOverlayInstructions: "拖动框选 · ⌘A 选中指针所在的整块屏幕 · 方向键微调位置 · 回车置顶 · Esc 取消",
            .regionPin: "区域",
            .regionDisplayTitle: "显示器 {number}",
            .cornerRadius: "圆角",
            .cornerRadiusHelp: "调整参考窗的圆角大小。",
            .referenceScale: "缩放",
            .referenceScaleHelp: "只调整浮窗大小，不改变画面范围。",
            .alwaysOnTop: "始终置顶",
            .alwaysOnTopHelp: "让浮窗保持在其他窗口上方。关闭后，其他窗口可以遮住浮窗。",
            .errorRegionDisplayUnavailable: "该显示器已不可用。",
            .errorRegionSelectionInvalid: "所选区域太小，请重新框选。"
        ]
        case .traditionalChinese: [
            .selectRegion: "置頂螢幕區域",
            .regionShortcut: "置頂螢幕區域的快速鍵",
            .regionShortcutNote: "在任一顯示器上拖曳框選，或按 ⌘A 選取指標所在的整個螢幕。按 Return 即可用獨立參考視窗顯示選取的範圍。",
            .regionOverlayInstructions: "拖曳框選 · ⌘A 選取指標所在的整個螢幕 · 方向鍵微調位置 · Return 置頂 · Esc 取消",
            .regionPin: "區域",
            .regionDisplayTitle: "顯示器 {number}",
            .cornerRadius: "圓角",
            .cornerRadiusHelp: "調整參考視窗的圓角大小。",
            .referenceScale: "縮放",
            .referenceScaleHelp: "只調整浮窗大小，不改變畫面範圍。",
            .alwaysOnTop: "永遠置頂",
            .alwaysOnTopHelp: "讓浮窗保持在其他視窗上方。關閉後，其他視窗可以遮住浮窗。",
            .errorRegionDisplayUnavailable: "該顯示器已無法使用。",
            .errorRegionSelectionInvalid: "選取的區域太小，請重新框選。"
        ]
        case .japanese: [
            .selectRegion: "領域を選択",
            .regionShortcut: "領域選択のショートカット",
            .regionShortcutNote: "このショートカットを押すと、任意のディスプレイ上で矩形をドラッグして、ライブ参考ウィンドウとして固定できます。",
            .regionOverlayInstructions: "ドラッグで選択 · ⌘A でポインタのある画面全体を選択 · 矢印キーで移動 · Return で固定 · Esc でキャンセル",
            .regionPin: "領域",
            .regionDisplayTitle: "ディスプレイ {number}",
            .cornerRadius: "角の丸み",
            .cornerRadiusHelp: "この参考映像の角を丸くします。",
            .referenceScale: "スケール",
            .referenceScaleHelp: "キャプチャ内容を変えずに参考ウィンドウのサイズを変更します。",
            .alwaysOnTop: "常に最前面",
            .alwaysOnTopHelp: "この映像をほかのウィンドウより前面に保ちます。オフにすると背面に回せます。",
            .errorRegionDisplayUnavailable: "そのディスプレイは使用できなくなりました。",
            .errorRegionSelectionInvalid: "選択した領域が小さすぎてキャプチャできません。"
        ]
        case .korean: [
            .selectRegion: "화면 영역 고정",
            .regionShortcut: "화면 영역 고정 단축키",
            .regionShortcutNote: "이 단축키를 누르면 아무 디스플레이에서나 사각형을 드래그해 실시간 참고 창으로 고정할 수 있습니다.",
            .regionOverlayInstructions: "드래그로 선택 · ⌘A로 포인터가 있는 화면 전체 선택 · 방향키로 이동 · Return으로 고정 · Esc로 취소",
            .regionPin: "영역",
            .regionDisplayTitle: "디스플레이 {number}",
            .cornerRadius: "모서리 둥글기",
            .cornerRadiusHelp: "이 참고 화면의 모서리를 둥글게 만듭니다.",
            .referenceScale: "크기 조절",
            .referenceScaleHelp: "캡처 내용은 그대로 두고 참고 창 크기만 바꿉니다.",
            .alwaysOnTop: "항상 위에",
            .alwaysOnTopHelp: "이 화면을 다른 창 위에 유지합니다. 끄면 다른 창 뒤로 보낼 수 있습니다.",
            .errorRegionDisplayUnavailable: "해당 디스플레이를 더 이상 사용할 수 없습니다.",
            .errorRegionSelectionInvalid: "선택한 영역이 너무 작아 캡처할 수 없습니다."
        ]
        case .french: [
            .selectRegion: "Sélectionner une région",
            .regionShortcut: "Raccourci de sélection de région",
            .regionShortcutNote: "Appuyez sur ce raccourci pour tracer un rectangle sur n’importe quel écran et l’épingler comme référence en direct.",
            .regionOverlayInstructions: "Glisser pour sélectionner · ⌘A pour tout l’écran sous le pointeur · Flèches pour déplacer · Retour pour épingler · Échap pour annuler",
            .regionPin: "Région",
            .regionDisplayTitle: "Écran {number}",
            .cornerRadius: "Rayon des coins",
            .cornerRadiusHelp: "Arrondit les coins de cette image de référence.",
            .referenceScale: "Échelle",
            .referenceScaleHelp: "Redimensionne le miroir sans changer ce qu’il capture.",
            .alwaysOnTop: "Toujours au premier plan",
            .alwaysOnTopHelp: "Garde cette image au-dessus des autres fenêtres. Désactivez pour la laisser passer derrière.",
            .errorRegionDisplayUnavailable: "Cet écran n’est plus disponible.",
            .errorRegionSelectionInvalid: "La région sélectionnée est trop petite pour être capturée."
        ]
        case .german: [
            .selectRegion: "Bereich auswählen",
            .regionShortcut: "Kurzbefehl für Bereichsauswahl",
            .regionShortcutNote: "Drücke diesen Kurzbefehl, um auf einem beliebigen Display ein Rechteck zu ziehen und es als Live-Referenz anzuheften.",
            .regionOverlayInstructions: "Ziehen zum Auswählen · ⌘A für den Bildschirm unter dem Zeiger · Pfeiltasten zum Verschieben · Eingabetaste zum Anheften · Esc zum Abbrechen",
            .regionPin: "Bereich",
            .regionDisplayTitle: "Bildschirm {number}",
            .cornerRadius: "Eckenradius",
            .cornerRadiusHelp: "Rundet die Ecken dieses Referenzbilds ab.",
            .referenceScale: "Skalierung",
            .referenceScaleHelp: "Ändert die Größe des Spiegels, nicht den erfassten Inhalt.",
            .alwaysOnTop: "Immer im Vordergrund",
            .alwaysOnTopHelp: "Hält dieses Bild über anderen Fenstern. Schalte es aus, damit andere Fenster es verdecken können.",
            .errorRegionDisplayUnavailable: "Dieses Display ist nicht mehr verfügbar.",
            .errorRegionSelectionInvalid: "Der ausgewählte Bereich ist zu klein für die Aufnahme."
        ]
        }
    }
}
