import SwiftUI

struct ActionButton: View {
    let icon: String
    let color: Color
    let size: CGFloat
    let action: () -> Void

    init(icon: String, color: Color, size: CGFloat = 60, action: @escaping () -> Void) {
        self.icon = icon
        self.color = color
        self.size = size
        self.action = action
    }

    var body: some View {
        Button(action: {
            HapticManager.shared.buttonTap()
            action()
        }) {
            Text(icon)
                .font(.system(size: size * 0.45))
                .frame(width: size, height: size)
                .background(
                    Circle()
                        .fill(color.opacity(0.15))
                )
                .overlay(
                    Circle()
                        .strokeBorder(color.opacity(0.4), lineWidth: 1.5)
                )
        }
    }
}

#Preview {
    HStack(spacing: 20) {
        ActionButton(icon: "\u{274C}", color: .passRed, size: 60) {}
        ActionButton(icon: "\u{21A9}\u{FE0F}", color: .gray, size: 44) {}
        ActionButton(icon: "\u{2764}\u{FE0F}", color: .likeGreen, size: 60) {}
        ActionButton(icon: "\u{2139}\u{FE0F}", color: .blue, size: 44) {}
    }
    .padding()
    .background(Color.luxDark)
}
