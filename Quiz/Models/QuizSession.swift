import Foundation
import Observation

@Observable
final class QuizSession: Identifiable {
    let id = UUID()
    let questions: [Question]
    private(set) var index = 0
    private(set) var correctCount = 0
    /// 直近に選んだ選択肢のインデックス（回答演出用）。未回答は nil。
    private(set) var selectedChoice: Int?

    init(questions: [Question]) {
        self.questions = questions
    }

    /// 現在の問題。進行が末尾を越えた場合（結果画面への遷移アニメーション中など）は
    /// 範囲外アクセスを避けるため末尾の問題を返す。
    var current: Question { questions[min(index, questions.count - 1)] }
    var total: Int { questions.count }
    var questionNumber: Int { index + 1 }
    var isFinished: Bool { index >= questions.count }

    func answer(_ choice: Int) {
        guard selectedChoice == nil else { return }
        selectedChoice = choice
        if choice == current.answerIndex {
            correctCount += 1
        }
    }

    func advance() {
        selectedChoice = nil
        index += 1
    }

    func restart() {
        index = 0
        correctCount = 0
        selectedChoice = nil
    }
}
