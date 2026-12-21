// ホーム画面のスタートボタンと AI 出題ボタンも同じ Intent を通す。

import AppIntents

/// App Intents からの起動要求をアプリ本体（HomeView）へ橋渡しする共有状態。
@MainActor
@Observable
final class QuizLauncher {
    static let shared = QuizLauncher()
    private init() {}

    enum Request: Equatable {
        case categories(Set<QuizCategory>)
        /// 空のテーマは「おまかせ」。
        case ai(theme: String)
    }

    /// 未処理の起動要求。HomeView が消費する。
    var pending: Request?
}

// MARK: - AppEnum 対応

extension QuizCategory: AppEnum {
    static var typeDisplayRepresentation: TypeDisplayRepresentation {
        "クイズのカテゴリ"
    }

    static var caseDisplayRepresentations: [QuizCategory: DisplayRepresentation] {
        [
            .basic: "プログラミング知識編",
            .iphone: "iPhoneアプリ開発編",
            .algorithm: "アルゴリズム編",
        ]
    }
}

// MARK: - Intents

struct StartCategoryQuizIntent: AppIntent {
    static let title: LocalizedStringResource = "カテゴリを指定してクイズを開始"
    static let description = IntentDescription("アプリを開いて、選んだカテゴリのプログラミングクイズを始めます。")
    static var supportedModes: IntentModes { .foreground(.immediate) }
    @available(iOS 27.0, *)
    static var allowedExecutionTargets: IntentExecutionTargets { [.main] }

    static var parameterSummary: some ParameterSummary {
        Summary("\(\.$category)のクイズを開始")
    }

    @Parameter(title: "カテゴリ", description: "出題する分野。プログラミング知識編・iPhoneアプリ開発編・アルゴリズム編のどれか")
    var category: QuizCategory

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        QuizLauncher.shared.pending = .categories([category])
        return .result(dialog: "\(category.title)のクイズを始めます。")
    }
}

/// 複数のカテゴリを混ぜてクイズを開始する。ホーム画面のスタートボタンはこれを通す。
struct StartMixedQuizIntent: AppIntent {
    static let title: LocalizedStringResource = "カテゴリを混ぜてクイズを開始"
    static let description = IntentDescription("アプリを開いて、選んだ複数のカテゴリから問題を混ぜてプログラミングクイズを始めます。")
    static var supportedModes: IntentModes { .foreground(.immediate) }
    @available(iOS 27.0, *)
    static var allowedExecutionTargets: IntentExecutionTargets { [.main] }

    static var parameterSummary: some ParameterSummary {
        Summary("\(\.$categories)のクイズを開始")
    }

    @Parameter(title: "カテゴリ", description: "混ぜて出題する分野。プログラミング知識編・iPhoneアプリ開発編・アルゴリズム編から1つ以上")
    var categories: [QuizCategory]

    init() {}

    init(categories: Set<QuizCategory>) {
        self.categories = QuizCategory.allCases.filter(categories.contains)
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        guard !categories.isEmpty else {
            throw $categories.needsValueError("どのカテゴリで出題しますか？")
        }
        QuizLauncher.shared.pending = .categories(Set(categories))
        return .result(dialog: "クイズを始めます。")
    }
}

struct StartAIQuizIntent: AppIntent {
    static let title: LocalizedStringResource = "AIクイズを開始"
    static let description = IntentDescription("アプリを開いて、AIがその場で作るオリジナルのプログラミングクイズを始めます。テーマを指定すると、そのテーマで問題を作ります。")
    static var supportedModes: IntentModes { .foreground(.immediate) }
    @available(iOS 27.0, *)
    static var allowedExecutionTargets: IntentExecutionTargets { [.main] }

    static var parameterSummary: some ParameterSummary {
        Summary("\(\.$theme)でAIクイズを開始")
    }

    @Parameter(title: "テーマ", description: "例: SwiftUI、再帰、正規表現。指定しなければおまかせ")
    var theme: String?

    init() {}

    init(theme: String) {
        self.theme = theme
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        // Apple Intelligence が使えない端末では、アプリを開いても作れないので先に伝える。
        guard QuizGenerator.isAvailable || ScreenshotFixture.isActive else {
            throw QuizIntentError.aiUnavailable
        }
        QuizLauncher.shared.pending = .ai(theme: theme ?? "")
        if let theme, !theme.isEmpty {
            return .result(dialog: "「\(theme)」のAIクイズを作ります。")
        }
        return .result(dialog: "AIクイズを作ります。")
    }
}

enum QuizIntentError: Error, CustomLocalizedStringResourceConvertible {
    case aiUnavailable

    var localizedStringResource: LocalizedStringResource {
        switch self {
        case .aiUnavailable:
            "この端末では AI 出題を利用できません。Apple Intelligence が使える端末でお試しください。"
        }
    }
}

// MARK: - App Shortcuts

struct QuizShortcuts: AppShortcutsProvider {
    static let shortcutTileColor: ShortcutTileColor = .purple

    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartCategoryQuizIntent(),
            phrases: [
                "\(.applicationName)でクイズを始める",
                "\(.applicationName)でクイズに挑戦",
                "\(.applicationName)で問題を出して",
                "\(.applicationName)で\(\.$category)のクイズを始める",
                "\(.applicationName)で\(\.$category)に挑戦",
            ],
            shortTitle: "カテゴリ別クイズ",
            systemImageName: "play.fill"
        )
        AppShortcut(
            intent: StartMixedQuizIntent(categories: Set(QuizCategory.allCases)),
            phrases: [
                "\(.applicationName)で全部のカテゴリからクイズ",
                "\(.applicationName)でごちゃ混ぜクイズ",
                "\(.applicationName)でランダムに出題して",
            ],
            shortTitle: "全カテゴリで出題",
            systemImageName: "shuffle"
        )
        AppShortcut(
            intent: StartAIQuizIntent(),
            phrases: [
                "\(.applicationName)でAIクイズを始める",
                "\(.applicationName)でAIに問題を作ってもらう",
                "\(.applicationName)でオリジナル問題に挑戦",
            ],
            shortTitle: "AIクイズ",
            systemImageName: "sparkles"
        )
    }
}
