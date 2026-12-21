import StoreKit
import SwiftUI

struct ResultView: View {
    let session: QuizSession
    let onExit: () -> Void
    @Environment(\.requestReview) private var requestReview

    var body: some View {
        // 折りたたみ時や横向きなど縦の高さが足りないときだけスクロールに切り替える。
        // 外周の余白は、スクロール時だけ contentMargins にしてスクロール領域を端まで広げる。
        ViewThatFits(in: .vertical) {
            ResultContent(session: session, onExit: onExit).padding(24)
            ScrollView { ResultContent(session: session, onExit: onExit) }
                .contentMargins(24, for: .scrollContent)
        }
        // よくできた回だけ、結果を見てもらってから頼む
        .task(id: session.id) {
            guard !ScreenshotFixture.isActive, session.total > 0,
                  session.correctCount * 10 >= session.total * 8 else { return }
            try? await Task.sleep(for: .seconds(1))
            if !Task.isCancelled, ReviewPrompt.recordAchievement() { requestReview() }
        }
    }
}

private struct ResultContent: View {
    let session: QuizSession
    let onExit: () -> Void
    // 大きな飾りと点数も文字サイズの設定に合わせて伸ばす。
    @ScaledMetric(relativeTo: .largeTitle) private var symbolSize: CGFloat = 72
    @ScaledMetric(relativeTo: .largeTitle) private var scoreSize: CGFloat = 40

    private var ratio: Double {
        session.total == 0 ? 0 : Double(session.correctCount) / Double(session.total)
    }

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            Image(systemName: symbolName)
                .font(.system(size: symbolSize))
                .foregroundStyle(.indigo)
                .symbolEffect(.bounce, value: session.id)

            Text("結果発表")
                .font(.title.bold())
                .foregroundStyle(.primary)
                .accessibilityIdentifier("resultTitle")

            VStack(spacing: 8) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("\(session.correctCount) / \(session.total)")
                        .font(.system(size: scoreSize, weight: .heavy, design: .rounded))
                        .foregroundStyle(.primary)
                    Text("問正解")
                        .font(.system(size: scoreSize * 0.5, weight: .bold, design: .rounded))
                        .foregroundStyle(.secondary)
                }
                .accessibilityElement(children: .combine)

                Text(comment)
                    .font(.headline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(32)
            .frame(maxWidth: .infinity)
            .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 28))

            Spacer()

            VStack(spacing: 12) {
                Button {
                    withAnimation(.snappy) { session.restart() }
                } label: {
                    Label("もう一度チャレンジ", systemImage: "arrow.counterclockwise")
                        .font(.title3.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.glassProminent)
                .tint(.indigo)
                .foregroundStyle(.white)

                ShareLink(
                    item: AppLinks.appStore,
                    subject: Text(verbatim: "Programming Quiz"),
                    message: Text(shareMessage)
                ) {
                    Label("結果を共有", systemImage: "square.and.arrow.up")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.glass)
                .tint(.indigo)

                Button {
                    onExit()
                } label: {
                    Text("ホームに戻る")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
            }

            // 見返しは後回しにできるので、ボタンより下に置いて最初の画面からボタンを押せるようにする
            if !session.mistakes.isEmpty {
                MistakeReview(mistakes: session.mistakes)
            }
        }
        .readableWidth()
    }

    private var shareMessage: String {
        "Programming Quiz の「\(session.current.topicTitle)」で \(session.total) 問中 \(session.correctCount) 問正解しました！"
    }

    private var symbolName: String {
        switch ratio {
        case 1: "crown.fill"
        case 0.7...: "star.fill"
        case 0.4...: "hand.thumbsup.fill"
        default: "bolt.heart.fill"
        }
    }

    private var comment: String {
        switch ratio {
        case 1: "パーフェクト！あなたはプログラミング博士だ！"
        case 0.7...: "お見事！かなりの実力者です。"
        case 0.4...: "いい調子！もう一歩でマスター。"
        default: "これから伸びしろたっぷり！復習してみよう。"
        }
    }
}

private struct MistakeReview: View {
    let mistakes: [QuizSession.Mistake]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("間違えた問題")
                .font(.headline)
                .foregroundStyle(.primary)
                .accessibilityAddTraits(.isHeader)

            ForEach(mistakes) { mistake in
                MistakeRow(mistake: mistake)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct MistakeRow: View {
    let mistake: QuizSession.Mistake

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(mistake.question.text)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)
                .multilineTextAlignment(.leading)

            Label {
                Text("あなたの答え：\(mistake.chosen)")
            } icon: {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(.red)
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)

            Label {
                Text("正解：\(mistake.correct)")
            } icon: {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 18))
        .accessibilityElement(children: .combine)
    }
}
