import Foundation

extension FuwaCopy {
    static func regionCaptureTranslations(_ language: FuwaLanguage) -> [FuwaString: String] {
        switch language {
        case .english: [
            .selectRegion: "Select Region",
            .regionShortcut: "Select-region shortcut",
            .regionShortcutNote: "Press this shortcut to drag a rectangle on any display and pin it as a live reference.",
            .regionOverlayInstructions: "Drag to select · Return to pin · Esc to cancel",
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
            .selectRegion: "固定屏幕区域",
            .regionShortcut: "固定屏幕区域快捷键",
            .regionShortcutNote: "按下此快捷键，在任意显示器上拖出矩形区域，并固定为实时参考窗。",
            .regionOverlayInstructions: "拖动选择 · 回车固定 · Esc 取消",
            .regionPin: "区域",
            .regionDisplayTitle: "显示器 {number}",
            .cornerRadius: "圆角",
            .cornerRadiusHelp: "为这幅参考画面设置圆角。",
            .referenceScale: "缩放",
            .referenceScaleHelp: "只改变浮窗大小，不改变截取的内容。",
            .alwaysOnTop: "始终置顶",
            .alwaysOnTopHelp: "让画面保持在其他窗口之上。关闭后画面可以被其他窗口遮挡。",
            .errorRegionDisplayUnavailable: "该显示器已不可用。",
            .errorRegionSelectionInvalid: "所选区域太小，无法捕获。"
        ]
        case .traditionalChinese: [
            .selectRegion: "釘選螢幕區域",
            .regionShortcut: "釘選螢幕區域快捷鍵",
            .regionShortcutNote: "按下此快捷鍵，在任一顯示器上拖曳出矩形區域，並釘選為即時參考視窗。",
            .regionOverlayInstructions: "拖曳選擇 · 換行鍵釘選 · Esc 取消",
            .regionPin: "區域",
            .regionDisplayTitle: "顯示器 {number}",
            .cornerRadius: "圓角",
            .cornerRadiusHelp: "為這幅參考畫面設定圓角。",
            .referenceScale: "縮放",
            .referenceScaleHelp: "只改變浮窗大小，不改變擷取的內容。",
            .alwaysOnTop: "永遠置頂",
            .alwaysOnTopHelp: "讓畫面保持在其他視窗之上。關閉後畫面可以被其他視窗遮住。",
            .errorRegionDisplayUnavailable: "該顯示器已無法使用。",
            .errorRegionSelectionInvalid: "所選區域太小，無法擷取。"
        ]
        case .japanese: [
            .selectRegion: "領域を選択",
            .regionShortcut: "領域選択のショートカット",
            .regionShortcutNote: "このショートカットを押すと、任意のディスプレイ上で矩形をドラッグして、ライブ参考ウィンドウとして固定できます。",
            .regionOverlayInstructions: "ドラッグで選択 · リターンで固定 · Esc でキャンセル",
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
            .regionOverlayInstructions: "드래그로 선택 · 리턴으로 고정 · Esc로 취소",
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
            .regionOverlayInstructions: "Glisser pour sélectionner · Retour pour épingler · Échap pour annuler",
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
            .regionOverlayInstructions: "Ziehen zum Auswählen · Zeilenschalter zum Anheften · Esc zum Abbrechen",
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