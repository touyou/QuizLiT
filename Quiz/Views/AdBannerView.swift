import SwiftUI
import GoogleMobileAds
import os

enum AdUnit {
    static let homeBanner = "ca-app-pub-2853999389157478/2042602869"
}

struct AdBannerView: UIViewControllerRepresentable {
    let adUnitID: String

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIViewController(context: Context) -> BannerViewController {
        BannerViewController(adUnitID: adUnitID, delegate: context.coordinator)
    }

    func updateUIViewController(_ uiViewController: BannerViewController, context: Context) {}

    /// 読み込みの失敗を記録するだけのデリゲート。枠の大きさは結果で変えない。
    final class Coordinator: NSObject, BannerViewDelegate {
        func bannerView(_ bannerView: BannerView, didFailToReceiveAdWithError error: any Error) {
            // 配信中のアプリで広告が出ないとき、no fill か設定の誤りかを Console で見分けるため。
            let nsError = error as NSError
            Logger(subsystem: "Quiz", category: "Ads")
                .error("banner failed: \(nsError.domain, privacy: .public) \(nsError.code) \(nsError.localizedDescription, privacy: .public)")
        }
    }
}

final class BannerViewController: UIViewController {
    private let adUnitID: String
    private let bannerView = BannerView(adSize: AdSizeBanner)

    init(adUnitID: String, delegate: BannerViewDelegate?) {
        self.adUnitID = adUnitID
        super.init(nibName: nil, bundle: nil)
        bannerView.delegate = delegate
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        bannerView.adUnitID = adUnitID
        bannerView.rootViewController = self
        bannerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bannerView)
        NSLayoutConstraint.activate([
            bannerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            bannerView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])

        bannerView.load(Request())
    }
}
