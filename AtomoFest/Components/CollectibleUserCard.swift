import SwiftUI

/// Tarjeta coleccionable estilo "perfil de fiesta".
struct CollectibleUserCard: View {
    let profile: AppUser
    var phrase: String?
    var medalsUnlocked: Int = 0
    var medalsTotal: Int = 0

    private var rarity: AtomRarity { AtomRarity.forPoints(profile.atomPoints) }
    private var level: Int { max(1, profile.atomPoints / 50 + 1) }

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("ÁTOMO CARD")
                    .font(.caption.weight(.black))
                    .tracking(3)
                Spacer()
                rarityBadge
            }
            .foregroundStyle(.white)

            HStack(spacing: 14) {
                avatar
                VStack(alignment: .leading, spacing: 2) {
                    Text(profile.displayName ?? "Átomo Anónimo")
                        .font(.title3.weight(.heavy))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Text("@\(profile.username ?? "atomo")")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.7))
                    HStack(spacing: 8) {
                        statChip("LVL \(level)", systemImage: "bolt.fill")
                        statChip("\(profile.atomPoints) pts", systemImage: "sparkles")
                    }
                }
                Spacer()
            }

            if let phrase {
                Text("“\(phrase)”")
                    .italic()
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.9))
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 4)
            }

            HStack {
                Label("\(medalsUnlocked)/\(medalsTotal) medallas", systemImage: "rosette")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.9))
                Spacer()
                ShareLink(item: shareText) {
                    Label("Compartir", systemImage: "square.and.arrow.up")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.white)
                }
            }
            .padding(.top, 6)
        }
        .padding(18)
        .background(cardBackground)
        .overlay(
            RoundedRectangle(cornerRadius: 22)
                .strokeBorder(rarityBorder, lineWidth: 3)
        )
        .shadow(color: rarityShadowColor.opacity(0.6), radius: 18, y: 8)
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 22)
            .fill(LinearGradient.atomoBrand)
            .overlay(
                LinearGradient(
                    colors: [.black.opacity(0.4), .clear, .black.opacity(0.5)],
                    startPoint: .top, endPoint: .bottom
                )
                .clipShape(.rect(cornerRadius: 22))
            )
    }

    private var avatar: some View {
        Group {
            if let url = profile.avatarURL.flatMap({ URL(string: $0) }) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let img): img.resizable().scaledToFill()
                    default: Color.white.opacity(0.2)
                    }
                }
            } else {
                Image(systemName: "person.crop.circle.fill")
                    .resizable().scaledToFit()
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
        .frame(width: 72, height: 72)
        .clipShape(.circle)
        .overlay(Circle().stroke(.white, lineWidth: 2))
    }

    private var rarityBadge: some View {
        Text(rarity.label.uppercased())
            .font(.caption2.weight(.black))
            .tracking(2)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(rarityBorder, in: .capsule)
            .foregroundStyle(.white)
            .overlay(Capsule().stroke(.white.opacity(0.6)))
    }

    private func statChip(_ text: String, systemImage: String) -> some View {
        Label(text, systemImage: systemImage)
            .font(.caption.weight(.bold))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(.black.opacity(0.4), in: .capsule)
            .foregroundStyle(.white)
    }

    private var rarityBorder: LinearGradient {
        switch rarity {
        case .comun:
            return LinearGradient(colors: [.gray, .white.opacity(0.6)], startPoint: .leading, endPoint: .trailing)
        case .raro:
            return LinearGradient(colors: [.atomoBlue, .cyan], startPoint: .leading, endPoint: .trailing)
        case .epico:
            return LinearGradient(colors: [.atomoPurple, .atomoPink], startPoint: .leading, endPoint: .trailing)
        case .legendario:
            return LinearGradient(colors: [.yellow, .atomoRed, .atomoPurple], startPoint: .leading, endPoint: .trailing)
        }
    }

    private var rarityShadowColor: Color {
        switch rarity {
        case .comun:      return .gray
        case .raro:       return .atomoBlue
        case .epico:      return .atomoPurple
        case .legendario: return .yellow
        }
    }

    private var shareText: String {
        "Soy \(profile.displayName ?? "un átomo") en Átomo Fest — \(profile.atomPoints) pts · \(rarity.label) ✨"
    }
}
