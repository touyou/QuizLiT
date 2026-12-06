import SwiftUI

struct BackgroundView: View {
    var body: some View {
        Color(.systemGroupedBackground)
            .ignoresSafeArea()
    }
}

#Preview {
    BackgroundView()
}
