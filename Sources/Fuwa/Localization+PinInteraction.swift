import Foundation

extension FuwaCopy {
    static func pinInteractionTranslations(_ language: FuwaLanguage) -> [FuwaString: String] {
        switch language {
        case .english: [
            .windowExample: "Watch Terminal output as you edit code.",
            .regionExample: "Keep a few rows of a table in view.",
            .frontShortcutHint: "In the window, press", .moreActions: "More Actions",
            .captureArea: "Picture Area", .rechooseArea: "Choose Again",
            .pickerPin: "Pin", .pickerPinned: "Pinned",
            .pickerKeyboardHelp: "↑ ↓ to choose · Return to pin",
            .optionOn: "On", .optionOff: "Off",
            .pinShortcutAction: "Pin or unpin a window", .visibilityShortcutAction: "Show or hide all pins"
        ]
        case .simplifiedChinese: [
            .windowExample: "切回编辑器，也能看到终端的新日志。",
            .regionExample: "只看表格里的几行，或屏幕上的一小块。",
            .frontShortcutHint: "在目标窗口中按", .moreActions: "更多操作",
            .captureArea: "画面范围", .rechooseArea: "重新选择",
            .pickerPin: "置顶", .pickerPinned: "已置顶",
            .pickerKeyboardHelp: "↑ ↓ 选择窗口 · 回车置顶",
            .optionOn: "开启", .optionOff: "关闭",
            .pinShortcutAction: "置顶或取消置顶", .visibilityShortcutAction: "显示或隐藏全部浮窗"
        ]
        case .traditionalChinese: [
            .windowExample: "切回編輯器，也看得到終端機的最新輸出。",
            .regionExample: "只看表格中的幾列，或螢幕上的一小塊。",
            .frontShortcutHint: "在要置頂的視窗按", .moreActions: "更多操作",
            .captureArea: "畫面範圍", .rechooseArea: "重新選擇",
            .pickerPin: "置頂", .pickerPinned: "已置頂",
            .pickerKeyboardHelp: "↑ ↓ 選擇視窗 · 按 Return 置頂",
            .optionOn: "開啟", .optionOff: "關閉",
            .pinShortcutAction: "置頂或取消置頂", .visibilityShortcutAction: "顯示或隱藏所有浮窗"
        ]
        case .japanese: [
            .windowExample: "コードを書きながらターミナルのログを確認。",
            .regionExample: "表の数行など、画面の一部だけを表示。",
            .frontShortcutHint: "固定したいウィンドウで", .moreActions: "その他の操作",
            .captureArea: "表示範囲", .rechooseArea: "範囲を選び直す",
            .pickerPin: "固定", .pickerPinned: "固定済み",
            .pickerKeyboardHelp: "↑ ↓ で選択 · Return で固定",
            .optionOn: "オン", .optionOff: "オフ",
            .pinShortcutAction: "ウィンドウを固定・解除", .visibilityShortcutAction: "すべての固定画面を表示・非表示"
        ]
        case .korean: [
            .windowExample: "코드를 작성하며 터미널 로그를 확인하세요.",
            .regionExample: "표에서 몇 줄만 골라 띄워 보세요.",
            .frontShortcutHint: "고정할 창에서", .moreActions: "추가 동작",
            .captureArea: "표시 영역", .rechooseArea: "영역 다시 선택",
            .pickerPin: "고정", .pickerPinned: "고정됨",
            .pickerKeyboardHelp: "↑ ↓로 창 선택 · Return으로 고정",
            .optionOn: "켬", .optionOff: "끔",
            .pinShortcutAction: "창 고정 또는 해제", .visibilityShortcutAction: "고정한 창 모두 표시 또는 숨기기"
        ]
        case .french: [
            .windowExample: "Gardez le Terminal en vue en codant.",
            .regionExample: "Gardez quelques lignes d’un tableau en vue.",
            .frontShortcutHint: "Dans la fenêtre, appuyez sur", .moreActions: "Autres actions",
            .captureArea: "Zone affichée", .rechooseArea: "Choisir à nouveau",
            .pickerPin: "Épingler", .pickerPinned: "Épinglée",
            .pickerKeyboardHelp: "↑ ↓ pour choisir · Retour pour épingler",
            .optionOn: "Activé", .optionOff: "Désactivé",
            .pinShortcutAction: "Épingler ou détacher une fenêtre", .visibilityShortcutAction: "Afficher ou masquer les vues"
        ]
        case .german: [
            .windowExample: "Beim Coden das Terminal im Blick behalten.",
            .regionExample: "Nur ein paar Tabellenzeilen anzeigen.",
            .frontShortcutHint: "Im gewünschten Fenster", .moreActions: "Weitere Aktionen",
            .captureArea: "Bildbereich", .rechooseArea: "Neu auswählen",
            .pickerPin: "Anheften", .pickerPinned: "Angeheftet",
            .pickerKeyboardHelp: "↑ ↓ zum Auswählen · Eingabetaste zum Anheften",
            .optionOn: "Ein", .optionOff: "Aus",
            .pinShortcutAction: "Fenster anheften oder lösen", .visibilityShortcutAction: "Alle Bilder ein- oder ausblenden"
        ]
        }
    }
}
