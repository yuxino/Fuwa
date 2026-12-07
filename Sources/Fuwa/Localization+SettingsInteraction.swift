import Foundation

extension FuwaCopy {
    static func settingsInteractionTranslations(_ language: FuwaLanguage) -> [FuwaString: String] {
        switch language {
        case .english: [
            .keyboardShortcuts: "Keyboard Shortcuts",
            .startupAndDock: "Startup & Dock",
            .errorLoginRegistrationFailed: "macOS could not update Launch at Login ({code}). Manage Fuwa in System Settings → General → Login Items."
        ]
        case .simplifiedChinese: [
            .keyboardShortcuts: "快捷键",
            .startupAndDock: "启动与 Dock",
            .errorLoginRegistrationFailed: "macOS 无法更新开机启动（{code}）。请在“系统设置 → 通用 → 登录项”中管理 Fuwa。"
        ]
        case .traditionalChinese: [
            .keyboardShortcuts: "快捷鍵",
            .startupAndDock: "啟動與 Dock",
            .errorLoginRegistrationFailed: "macOS 無法更新登入時啟動（{code}）。請在“系統設定 → 通用 → 登錄項”中管理 Fuwa。"
        ]
        case .japanese: [
            .keyboardShortcuts: "キーボードショートカット",
            .startupAndDock: "起動と Dock",
            .errorLoginRegistrationFailed: "macOS でログイン時の起動を更新できませんでした（{code}）。システム設定 → 一般 → ログイン項目で Fuwa を管理してください。"
        ]
        case .korean: [
            .keyboardShortcuts: "키보드 단축키",
            .startupAndDock: "시작 및 Dock",
            .errorLoginRegistrationFailed: "macOS에서 로그인 시 실행을 업데이트할 수 없습니다({code}). 시스템 설정 → 일반 → 로그인 항목에서 Fuwa를 관리하세요."
        ]
        case .french: [
            .keyboardShortcuts: "Raccourcis clavier",
            .startupAndDock: "Démarrage et Dock",
            .errorLoginRegistrationFailed: "macOS n’a pas pu mettre à jour l’ouverture à la connexion ({code}). Gérez Fuwa dans Réglages Système → Général → Ouverture et extensions."
        ]
        case .german: [
            .keyboardShortcuts: "Tastaturkurzbefehle",
            .startupAndDock: "Start und Dock",
            .errorLoginRegistrationFailed: "macOS konnte den Start bei Anmeldung nicht aktualisieren ({code}). Verwalte Fuwa in Systemeinstellungen → Allgemein → Anmeldeobjekte."
        ]
        }
    }
}
