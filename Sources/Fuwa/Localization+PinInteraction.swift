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
            .replaceSource: "Change Source",
            .replaceSourceHelp: "The original window closed. Choose another window to keep your reference in place with the same crop. Follow Original tracks the new window.",
            .replaceSourceTitle: "New Source for “{title}”",
            .replaceSourceConfirm: "Use This Window",
            .replaceSourceKeyboardHelp: "↑ ↓ to choose · Return to confirm",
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
            .replaceSource: "更换来源",
            .replaceSourceHelp: "原窗口已关闭。选一个新窗口，独立参考窗会保留位置和裁剪范围。跟随模式下，浮窗会跟随新窗口。",
            .replaceSourceTitle: "为“{title}”选择新来源",
            .replaceSourceConfirm: "使用此窗口",
            .replaceSourceKeyboardHelp: "↑ ↓ 选择 · 回车确认",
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
            .replaceSource: "更換來源",
            .replaceSourceHelp: "原視窗已關閉。選擇新視窗後，獨立參考視窗會保留位置和裁切範圍。跟隨模式下，浮窗會跟著新視窗移動。",
            .replaceSourceTitle: "為「{title}」選擇新來源",
            .replaceSourceConfirm: "使用此視窗",
            .replaceSourceKeyboardHelp: "↑ ↓ 選擇 · 按 Return 確認",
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
            .replaceSource: "表示元を変更",
            .replaceSourceHelp: "元のウィンドウが閉じられました。別のウィンドウを選んでも、参考ウィンドウの位置と切り取り範囲は変わりません。追従モードでは新しいウィンドウに追従します。",
            .replaceSourceTitle: "「{title}」の新しい表示元を選択",
            .replaceSourceConfirm: "このウィンドウを使用",
            .replaceSourceKeyboardHelp: "↑ ↓ で選択 · Return で確定",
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
            .replaceSource: "원본 창 변경",
            .replaceSourceHelp: "원래 창이 닫혔습니다. 다른 창을 선택해도 참고 창의 위치와 잘라낸 영역은 유지됩니다. 따라가기 모드에서는 새 창을 따라갑니다.",
            .replaceSourceTitle: "‘{title}’의 새 원본 창 선택",
            .replaceSourceConfirm: "이 창 사용",
            .replaceSourceKeyboardHelp: "↑ ↓로 선택 · Return으로 확정",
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
            .replaceSource: "Changer de source",
            .replaceSourceHelp: "La fenêtre d’origine a été fermée. Choisissez une autre fenêtre. La vue de référence garde sa position et son cadrage. En mode suivi, la vue suit la nouvelle fenêtre.",
            .replaceSourceTitle: "Nouvelle source pour « {title} »",
            .replaceSourceConfirm: "Utiliser cette fenêtre",
            .replaceSourceKeyboardHelp: "↑ ↓ pour choisir · Retour pour valider",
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
            .replaceSource: "Quelle ändern",
            .replaceSourceHelp: "Das ursprüngliche Fenster wurde geschlossen. Wähle ein anderes Fenster. Das Referenzfenster behält Position und Ausschnitt. Mit „Original folgen“ folgt die Ansicht dem neuen Fenster.",
            .replaceSourceTitle: "Neue Quelle für „{title}“",
            .replaceSourceConfirm: "Dieses Fenster verwenden",
            .replaceSourceKeyboardHelp: "↑ ↓ zum Auswählen · Eingabe zum Bestätigen",
            .optionOn: "Ein", .optionOff: "Aus",
            .pinShortcutAction: "Fenster anheften oder lösen", .visibilityShortcutAction: "Alle Bilder ein- oder ausblenden"
        ]
        }
    }
}
