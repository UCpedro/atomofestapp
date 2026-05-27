import SwiftUI

/// Marco visual sobre una imagen del feed/captura. Es un overlay SwiftUI
/// (no toca el archivo guardado en Storage). Aplicable también en preview.
struct AtomoPhotoFrame<Content: View>: View {
    let content: Content
    var date: Date = Date()
    var showSticker: Bool = true

    init(date: Date = Date(), showSticker: Bool = true, @ViewBuilder content: () -> Content) {
        self.content = content()
        self.date = date
        self.showSticker = showSticker
    }

    var body: some View {
        ZStack {
            content
                .overlay(neonBorder)
                .overlay(alignment: .topLeading) { topBadge }
                .overlay(alignment: .bottomTrailing) { dateBadge }
                .overlay(alignment: .bottom) { stickerBadge }
        }
    }

    private var neonBorder: some View {
        RoundedRectangle(cornerRadius: 18)
            .strokeBorder(LinearGradient.atomoBrand, lineWidth: 3)
            .shadow(color: .atomoPurple.opacity(0.7), radius: 8)
    }

    private var topBadge: some View {
        HStack(spacing: 6) {
            Image(systemName: "atom")
                .font(.caption.weight(.bold))
            Text("Átomo Fest")
                .font(.caption.weight(.heavy))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .background(.black.opacity(0.55), in: .capsule)
        .foregroundStyle(.white)
        .padding(10)
    }

    private var dateBadge: some View {
        Text(_atomoPhotoFrameFormatter.string(from: date))
            .font(.caption2.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(.black.opacity(0.55), in: .capsule)
            .padding(10)
    }

    @ViewBuilder
    private var stickerBadge: some View {
        if showSticker {
            Text("ÁTOMO FEST 2026")
                .font(.caption.weight(.black))
                .tracking(2)
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(LinearGradient.atomoBrand, in: .capsule)
                .overlay(Capsule().stroke(.white.opacity(0.5)))
                .shadow(color: .atomoPurple.opacity(0.6), radius: 8)
                .padding(.bottom, 12)
        }
    }

}

private let _atomoPhotoFrameFormatter: DateFormatter = {
    let f = DateFormatter()
    f.dateFormat = "dd MMM · HH:mm"
    f.locale = Locale(identifier: "es_ES")
    return f
}()
