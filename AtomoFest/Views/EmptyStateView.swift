import SwiftUI

struct EmptyStateView: View {
    let symbol: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 44))
                .foregroundStyle(LinearGradient.atomoBrand)
            Text(title).font(.headline).foregroundStyle(Color.atomoText)
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(Color.atomoTextDim)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity)
    }
}
