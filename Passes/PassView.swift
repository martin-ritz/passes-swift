import SwiftUI

struct PassView: View {
    let card: Pass
    var onPin: (() -> Void)? = nil
    var onInfo: (() -> Void)? = nil
    @Environment(\.colorScheme) private var colorScheme

    private var cardColor: Color {
        Color(hex: card.colorHex)
    }

    var body: some View {
        HStack(spacing: 10) {
            HStack(spacing: 10) {
                if card.iconName.isEmpty {
                    Circle()
                        .fill(cardColor)
                        .frame(width: 10, height: 10)
                        .padding(.leading, 10)
                        .padding(.trailing, 10)
                } else {
                    Image(systemName: card.iconName)
                        .foregroundStyle(cardColor)
                        .frame(width: 30, height: 30)
                        .background(cardColor.opacity(0.16), in: RoundedRectangle(cornerRadius: 8))
                }
                Text(card.storeName)
                    .font(.appTitleRegular)
            }
            Spacer()
            if let onPin {
                Button(card.isPinned ? "Unpin" : "Pin",
                       systemImage: card.isPinned ? "pin.fill" : "pin") {
                    onPin()
                }
                .labelStyle(.iconOnly)
                .buttonStyle(.borderless)
                .foregroundStyle(card.isPinned ? Color.secondary : .secondary)
                .frame(width: 44, height: 44)
            }
            if let onInfo {
                Button("Details", systemImage: "info.circle") {
                    onInfo()
                }
                .labelStyle(.iconOnly)
                .buttonStyle(.borderless)
                .foregroundStyle(.secondary)
                .frame(width: 44, height: 44)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
        .padding(.leading, 16)
        .padding(.vertical, 16)
        .padding(.trailing, onPin == nil && onInfo == nil ? 16 : 6)
        .background(cardColor.opacity(colorScheme == .dark ? 0.24 : 0.10),
                    in: RoundedRectangle(cornerRadius: 16))
    }
}

#Preview("Light") {
    PassView(card: Pass(storeName: "TESCO", cardNumber: "1234567890", colorHex: "#1a63e2"))
        .padding()
}

#Preview("Dark") {
    PassView(card: Pass(storeName: "TESCO", cardNumber: "1234567890", colorHex: "#1a63e2"))
        .padding()
        .preferredColorScheme(.dark)
}
