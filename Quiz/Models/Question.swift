import SwiftUI

/// App Intents（AppEnum）が Sendable 準拠を要求するため、定義元でまとめて宣言する。
enum QuizCategory: String, CaseIterable, Identifiable, Sendable {
    case basic
    case iphone
    case algorithm

    var id: String { rawValue }

    var title: String {
        switch self {
        case .basic: "プログラミング知識編"
        case .iphone: "iPhoneアプリ開発編"
        case .algorithm: "アルゴリズム編"
        }
    }

    var systemImage: String {
        switch self {
        case .basic: "book.closed.fill"
        case .iphone: "iphone.gen3"
        case .algorithm: "point.3.connected.trianglepath.dotted"
        }
    }

    var tint: Color {
        switch self {
        case .basic: .blue
        case .iphone: .green
        case .algorithm: .orange
        }
    }
}

struct Question: Identifiable, Hashable {
    let id = UUID()
    let text: String
    let choices: [String]
    /// 正解の選択肢のインデックス（0 始まり）。
    let answerIndex: Int
    /// 固定問題のカテゴリ。AI 生成問題では nil。
    let category: QuizCategory?
    let topicTitle: String
    let topicSymbol: String
}

extension Question {
    init(category: QuizCategory, text: String, choices: [String], answerIndex: Int) {
        self.init(text: text,
                  choices: choices,
                  answerIndex: answerIndex,
                  category: category,
                  topicTitle: category.title,
                  topicSymbol: category.systemImage)
    }

    /// 選択肢の並びを入れ替えた同じ問題を返す。正解の位置が偏らないよう出題時に使う。
    func withShuffledChoices() -> Question {
        let order = choices.indices.shuffled()
        return Question(text: text,
                        choices: order.map { choices[$0] },
                        answerIndex: order.firstIndex(of: answerIndex) ?? answerIndex,
                        category: category,
                        topicTitle: topicTitle,
                        topicSymbol: topicSymbol)
    }
}
