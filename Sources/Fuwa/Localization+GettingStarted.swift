import FuwaCore

extension FuwaCopy {
    func arrangementTitle(_ corner: ReferenceArrangementCorner) -> String {
        let key: FuwaString = switch corner {
        case .topLeft: .arrangeTopLeft
        case .topRight: .arrangeTopRight
        case .bottomLeft: .arrangeBottomLeft
        case .bottomRight: .arrangeBottomRight
        }
        return text(key)
    }

    static func gettingStartedTranslations(_ language: FuwaLanguage) -> [FuwaString: String] {
        switch language {
        case .english: [
            .allowScreenRecording: "Allow Screen Recording",
            .gettingStarted: "Getting Started", .guideTitle: "What would you like to pin?",
            .guideIntroduction: "Keep a tutorial or notes visible as you switch apps.",
            .guidePermissionTitle: "Allow Screen Recording",
            .guidePermissionBody: "Enable Screen Recording for Fuwa in System Settings. Pictures stay on your Mac; Accessibility permission is not needed.",
            .guideChooseTitle: "Choose a window",
            .guideChooseBody: "Pick a window from the list, or use the shortcut while it is in front. The floating picture initially follows the original.",
            .guideReferenceTitle: "Move the picture independently",
            .guideReferenceBody: "In the pins list, click Reference Window to move and resize the picture. Click its title to crop it. Lock the reference to click through to the app underneath.",
            .guideDone: "Go to My Windows", .guideLater: "Set Up Later",
            .guideReturnHint: "Reopen this guide from the top right of the Fuwa window.",
            .arrangeReferences: "Arrange References", .arrangeTopLeft: "Top Left", .arrangeTopRight: "Top Right",
            .arrangeBottomLeft: "Bottom Left", .arrangeBottomRight: "Bottom Right"
        ]
        case .simplifiedChinese: [
            .allowScreenRecording: "允许屏幕录制",
            .gettingStarted: "使用指南", .guideTitle: "想置顶什么？",
            .guideIntroduction: "把教程放在笔记旁边，或一边写代码一边看终端输出。",
            .guidePermissionTitle: "允许屏幕录制",
            .guidePermissionBody: "在系统设置中为 Fuwa 开启「屏幕录制」。画面只在这台 Mac 上处理，无需辅助功能权限。",
            .guideChooseTitle: "置顶一个窗口",
            .guideChooseBody: "点「选择窗口」，或切到目标窗口按快捷键。浮窗默认跟随原窗口移动和缩放。",
            .guideReferenceTitle: "单独摆放参考窗",
            .guideReferenceBody: "在置顶列表里点「独立参考窗」，就能单独移动和缩放。点窗口标题可裁剪画面。锁定参考窗后，还能直接点击下方的应用。",
            .guideDone: "进入置顶列表", .guideLater: "稍后设置",
            .guideReturnHint: "点主窗口右上角的问号，可重新打开使用指南。",
            .arrangeReferences: "整理参考窗", .arrangeTopLeft: "左上角", .arrangeTopRight: "右上角",
            .arrangeBottomLeft: "左下角", .arrangeBottomRight: "右下角"
        ]
        case .traditionalChinese: [
            .allowScreenRecording: "允許螢幕錄製",
            .gettingStarted: "使用指南", .guideTitle: "想置頂什麼？",
            .guideIntroduction: "把教學影片放在筆記旁邊，或一邊寫程式一邊看終端機的輸出。",
            .guidePermissionTitle: "允許螢幕錄製",
            .guidePermissionBody: "在系統設定中為 Fuwa 開啟「螢幕錄製」。畫面只在這台 Mac 上處理，無須輔助使用權限。",
            .guideChooseTitle: "置頂一個視窗",
            .guideChooseBody: "點按「選擇視窗」，或切換到要置頂的視窗後按快速鍵。浮窗預設會跟隨原視窗移動和縮放。",
            .guideReferenceTitle: "單獨擺放參考視窗",
            .guideReferenceBody: "在置頂清單點按「獨立參考視窗」，就能單獨移動和縮放。點按視窗標題可裁切畫面。鎖定參考視窗後，還能直接點按下方的 App。",
            .guideDone: "前往置頂清單", .guideLater: "稍後設定",
            .guideReturnHint: "點按主視窗右上角的問號，即可重新開啟使用指南。",
            .arrangeReferences: "整理參考視窗", .arrangeTopLeft: "左上角", .arrangeTopRight: "右上角",
            .arrangeBottomLeft: "左下角", .arrangeBottomRight: "右下角"
        ]
        case .japanese: [
            .allowScreenRecording: "画面収録を許可",
            .gettingStarted: "使い方", .guideTitle: "何を手前に表示しますか？",
            .guideIntroduction: "アプリを切り替えても、手順やメモを見ながら作業できます。",
            .guidePermissionTitle: "画面収録を許可",
            .guidePermissionBody: "システム設定で Fuwa の画面収録を許可します。映像はこの Mac 内だけで扱われ、アクセシビリティ権限は不要です。",
            .guideChooseTitle: "ウィンドウを選ぶ",
            .guideChooseBody: "一覧から選ぶか、対象のウィンドウが最前面のときにショートカットを押します。最初は元のウィンドウの位置に追従します。",
            .guideReferenceTitle: "映像だけを移動する",
            .guideReferenceBody: "一覧の「独立した参考ウィンドウ」で、映像だけを移動・拡大縮小できます。タイトルをクリックして範囲を選択できます。ロックすると下のアプリをクリックできます。",
            .guideDone: "ウィンドウ一覧へ", .guideLater: "後で設定",
            .guideReturnHint: "Fuwa のウィンドウ右上から、いつでも使い方を開けます。",
            .arrangeReferences: "参考ウィンドウを整列", .arrangeTopLeft: "左上", .arrangeTopRight: "右上",
            .arrangeBottomLeft: "左下", .arrangeBottomRight: "右下"
        ]
        case .korean: [
            .allowScreenRecording: "화면 기록 허용",
            .gettingStarted: "사용 안내", .guideTitle: "무엇을 고정할까요?",
            .guideIntroduction: "앱을 전환해도 튜토리얼이나 메모를 계속 볼 수 있어요.",
            .guidePermissionTitle: "화면 기록 허용",
            .guidePermissionBody: "시스템 설정에서 Fuwa의 화면 기록을 허용하세요. 화면은 이 Mac 안에서만 처리되며 손쉬운 사용 권한은 필요하지 않습니다.",
            .guideChooseTitle: "창 선택",
            .guideChooseBody: "목록에서 선택하거나 대상 창이 맨 앞에 있을 때 단축키를 누르세요. 처음에는 원래 창의 위치를 따라갑니다.",
            .guideReferenceTitle: "화면만 따로 이동하기",
            .guideReferenceBody: "목록에서 ‘독립 참고 창’을 눌러 위치와 크기를 바꾸세요. 창 제목을 클릭하면 화면을 자를 수 있습니다. 참고 창을 잠그면 그 아래에 있는 앱을 클릭할 수 있습니다.",
            .guideDone: "창 목록으로", .guideLater: "나중에 설정",
            .guideReturnHint: "Fuwa 창 오른쪽 위에서 사용 안내를 다시 열 수 있습니다.",
            .arrangeReferences: "참고 창 정렬", .arrangeTopLeft: "왼쪽 위", .arrangeTopRight: "오른쪽 위",
            .arrangeBottomLeft: "왼쪽 아래", .arrangeBottomRight: "오른쪽 아래"
        ]
        case .french: [
            .allowScreenRecording: "Autoriser l’enregistrement de l’écran",
            .gettingStarted: "Premiers pas", .guideTitle: "Que voulez-vous épingler ?",
            .guideIntroduction: "Gardez vos notes ou un tutoriel sous les yeux en changeant d’app.",
            .guidePermissionTitle: "Autoriser l’enregistrement de l’écran",
            .guidePermissionBody: "Autorisez l’enregistrement de l’écran pour Fuwa dans Réglages Système. Les images restent sur ce Mac, sans autorisation d’accessibilité.",
            .guideChooseTitle: "Choisir une fenêtre",
            .guideChooseBody: "Choisissez dans la liste ou utilisez le raccourci quand la fenêtre est au premier plan. L’image suit d’abord la position de l’original.",
            .guideReferenceTitle: "Déplacer la vue séparément",
            .guideReferenceBody: "Dans la liste, cliquez sur « Fenêtre de référence » pour déplacer et redimensionner la vue. Cliquez sur son titre pour la recadrer. Verrouillez-la pour cliquer dans l’app en dessous.",
            .guideDone: "Voir mes fenêtres", .guideLater: "Configurer plus tard",
            .guideReturnHint: "Rouvrez ce guide en haut à droite de la fenêtre Fuwa.",
            .arrangeReferences: "Ranger les références", .arrangeTopLeft: "En haut à gauche", .arrangeTopRight: "En haut à droite",
            .arrangeBottomLeft: "En bas à gauche", .arrangeBottomRight: "En bas à droite"
        ]
        case .german: [
            .allowScreenRecording: "Bildschirmaufnahme erlauben",
            .gettingStarted: "Erste Schritte", .guideTitle: "Was möchtest du anheften?",
            .guideIntroduction: "Behalte ein Tutorial oder deine Notizen beim App-Wechsel im Blick.",
            .guidePermissionTitle: "Bildschirmaufnahme erlauben",
            .guidePermissionBody: "Erlaube Fuwa die Bildschirmaufnahme in den Systemeinstellungen. Bilder bleiben auf diesem Mac; Bedienungshilfen sind nicht erforderlich.",
            .guideChooseTitle: "Ein Fenster auswählen",
            .guideChooseBody: "Wähle aus der Liste oder drücke den Kurzbefehl, wenn das Fenster im Vordergrund ist. Das Bild folgt zunächst der Position des Originals.",
            .guideReferenceTitle: "Ansicht unabhängig verschieben",
            .guideReferenceBody: "Klicke in der Liste auf „Referenzfenster“, um das Bild zu verschieben oder zu skalieren. Über den Titel kannst du es zuschneiden. Sperre die Ansicht, damit Klicks die App darunter erreichen.",
            .guideDone: "Zu meinen Fenstern", .guideLater: "Später einrichten",
            .guideReturnHint: "Du kannst diese Anleitung oben rechts im Fuwa-Fenster erneut öffnen.",
            .arrangeReferences: "Referenzen anordnen", .arrangeTopLeft: "Oben links", .arrangeTopRight: "Oben rechts",
            .arrangeBottomLeft: "Unten links", .arrangeBottomRight: "Unten rechts"
        ]
        }
    }
}
