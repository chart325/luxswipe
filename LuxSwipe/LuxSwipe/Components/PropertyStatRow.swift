import SwiftUI

struct PropertyStatRow: View {
    let bedrooms: Int
    let bathrooms: Int
    let surfaceM2: Int

    var body: some View {
        HStack(spacing: 16) {
            statItem(icon: "bed.double.fill", value: "\(bedrooms)", label: "beds")
            divider
            statItem(icon: "shower.fill", value: "\(bathrooms)", label: "baths")
            divider
            statItem(icon: "square.split.bottomrightquarter", value: "\(surfaceM2)m\u{00B2}", label: "area")
        }
    }

    private func statItem(icon: String, value: String, label: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundColor(.luxGold)
            Text(value)
                .font(.luxStat(14))
                .foregroundColor(.white)
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.6))
        }
    }

    private var divider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.2))
            .frame(width: 1, height: 16)
    }
}

#Preview {
    PropertyStatRow(bedrooms: 6, bathrooms: 4, surfaceM2: 850)
        .padding()
        .background(Color.luxDark)
}
