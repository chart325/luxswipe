import SwiftUI

struct TagPillView: View {
    let tag: String

    var body: some View {
        Text(tag)
            .font(.system(size: 12, weight: .medium))
            .foregroundColor(.luxCream)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(Color.white.opacity(0.15))
            )
            .overlay(
                Capsule()
                    .strokeBorder(Color.white.opacity(0.2), lineWidth: 0.5)
            )
    }
}

#Preview {
    TagPillView(tag: "sea view")
        .padding()
        .background(Color.luxDark)
}
