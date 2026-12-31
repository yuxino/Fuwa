import FuwaCore

extension FuwaCopy {
    func boardPresetTitle(_ preset: ReferenceBoardPreset) -> String {
        let key: FuwaString = switch preset {
        case .group: .groupReferences
        case .sideBySide: .boardSideBySide
        case .mainAndStack: .boardMainAndStack
        case .stackAndMain: .boardStackAndMain
        case .grid: .boardGrid
        }
        return text(key)
    }

    static func referenceBoardTranslations(_ language: FuwaLanguage) -> [FuwaString: String] {
        switch language {
        case .english: [
            .referenceBoards: "Reference Boards",
            .groupReferences: "Group Current References",
            .boardSideBySide: "Side by Side",
            .boardMainAndStack: "Main + Stack",
            .boardStackAndMain: "Stack + Main",
            .boardGrid: "Grid",
            .undoBoardChange: "Undo Board Change",
            .redoBoardChange: "Redo Board Change"
        ]
        case .simplifiedChinese: [
            .referenceBoards: "参考板",
            .groupReferences: "组合当前参考窗",
            .boardSideBySide: "左右并排",
            .boardMainAndStack: "主画面 + 叠放",
            .boardStackAndMain: "叠放 + 主画面",
            .boardGrid: "网格",
            .undoBoardChange: "撤销参考板更改",
            .redoBoardChange: "重做参考板更改"
        ]
        case .traditionalChinese: [
            .referenceBoards: "參考板",
            .groupReferences: "組合目前參考視窗",
            .boardSideBySide: "左右並排",
            .boardMainAndStack: "主畫面 + 疊放",
            .boardStackAndMain: "疊放 + 主畫面",
            .boardGrid: "網格",
            .undoBoardChange: "還原參考板變更",
            .redoBoardChange: "重做參考板變更"
        ]
        case .japanese: [
            .referenceBoards: "参考ボード",
            .groupReferences: "現在の参考ウィンドウをグループ化",
            .boardSideBySide: "左右に並べる",
            .boardMainAndStack: "メイン + スタック",
            .boardStackAndMain: "スタック + メイン",
            .boardGrid: "グリッド",
            .undoBoardChange: "ボードの変更を取り消す",
            .redoBoardChange: "ボードの変更をやり直す"
        ]
        case .korean: [
            .referenceBoards: "참고 보드",
            .groupReferences: "현재 참고 창 그룹화",
            .boardSideBySide: "나란히",
            .boardMainAndStack: "메인 + 스택",
            .boardStackAndMain: "스택 + 메인",
            .boardGrid: "격자",
            .undoBoardChange: "보드 변경 실행 취소",
            .redoBoardChange: "보드 변경 다시 실행"
        ]
        case .french: [
            .referenceBoards: "Tableaux de référence",
            .groupReferences: "Grouper les références actuelles",
            .boardSideBySide: "Côte à côte",
            .boardMainAndStack: "Principal + pile",
            .boardStackAndMain: "Pile + principal",
            .boardGrid: "Grille",
            .undoBoardChange: "Annuler la modification du tableau",
            .redoBoardChange: "Rétablir la modification du tableau"
        ]
        case .german: [
            .referenceBoards: "Referenztafeln",
            .groupReferences: "Aktuelle Referenzen gruppieren",
            .boardSideBySide: "Nebeneinander",
            .boardMainAndStack: "Hauptbild + Stapel",
            .boardStackAndMain: "Stapel + Hauptbild",
            .boardGrid: "Raster",
            .undoBoardChange: "Tafeländerung widerrufen",
            .redoBoardChange: "Tafeländerung wiederholen"
        ]
        }
    }
}
