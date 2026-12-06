import SwiftUI

extension View {
    /// iPhone（幅が maxWidth 未満）ではそのまま全幅で表示される。
    /// 既定値は、外周の余白 24pt × 2 と合わせて 640pt に収まる幅。
    func readableWidth(_ maxWidth: CGFloat = 592) -> some View {
        frame(maxWidth: maxWidth)
            .frame(maxWidth: .infinity)
    }
}
