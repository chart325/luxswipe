import SwiftUI

struct PropertyDetailView: View {
    let property: Property
    @EnvironmentObject var viewModel: SwipeViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var selectedImageIndex: Int = 0
    @State private var isDescriptionExpanded: Bool = false
    @State private var showShareSheet: Bool = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Image gallery
                    TabView(selection: $selectedImageIndex) {
                        ForEach(Array(property.images.enumerated()), id: \.offset) { index, imageURL in
                            if let url = URL(string: imageURL) {
                                AsyncImage(url: url) { image in
                                    image
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                } placeholder: {
                                    Rectangle()
                                        .fill(Color.luxDark.opacity(0.6))
                                        .overlay(
                                            ProgressView()
                                                .tint(.luxGold)
                                        )
                                }
                                .tag(index)
                            }
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .always))
                    .frame(height: 320)
                    .clipShape(RoundedRectangle(cornerRadius: 0))

                    VStack(alignment: .leading, spacing: 16) {
                        // Header
                        VStack(alignment: .leading, spacing: 6) {
                            Text(property.propertyType.uppercased())
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.luxGold)
                                .tracking(2)

                            Text(property.title)
                                .font(.luxTitle(28))
                                .foregroundColor(.white)

                            HStack(spacing: 4) {
                                Image(systemName: "mappin.circle.fill")
                                    .foregroundColor(.luxGold)
                                Text(property.location)
                                    .font(.luxBody(16))
                                    .foregroundColor(.white.opacity(0.7))
                            }
                        }

                        // Price
                        Text(property.price)
                            .font(.luxPrice(32))
                            .foregroundColor(.luxGold)

                        Divider()
                            .background(Color.white.opacity(0.1))

                        // Stats grid
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 16) {
                            statCell(icon: "bed.double.fill", value: "\(property.bedrooms)", label: "Bedrooms")
                            statCell(icon: "shower.fill", value: "\(property.bathrooms)", label: "Bathrooms")
                            statCell(icon: "square.split.bottomrightquarter", value: "\(property.surfaceM2) m²", label: "Surface")
                            statCell(icon: "building.2.fill", value: property.propertyType, label: "Type")
                        }

                        Divider()
                            .background(Color.white.opacity(0.1))

                        // Tags
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Features")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white.opacity(0.6))

                            FlowLayout(spacing: 8) {
                                ForEach(property.tags, id: \.self) { tag in
                                    TagPillView(tag: tag)
                                }
                            }
                        }

                        Divider()
                            .background(Color.white.opacity(0.1))

                        // Description
                        VStack(alignment: .leading, spacing: 8) {
                            Text("About this property")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white.opacity(0.6))

                            Text(property.description)
                                .font(.luxBody(15))
                                .foregroundColor(.white.opacity(0.8))
                                .lineLimit(isDescriptionExpanded ? nil : 4)

                            if property.description.count > 150 {
                                Button(action: {
                                    withAnimation(.easeInOut(duration: 0.3)) {
                                        isDescriptionExpanded.toggle()
                                    }
                                }) {
                                    Text(isDescriptionExpanded ? "Show less" : "Read more")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.luxGold)
                                }
                            }
                        }

                        // Action buttons
                        VStack(spacing: 12) {
                            // View on JamesEdition
                            if let url = URL(string: property.url) {
                                Link(destination: url) {
                                    HStack {
                                        Image(systemName: "safari")
                                        Text("View on JamesEdition")
                                    }
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.luxDark)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color.luxGold)
                                    )
                                }
                            }

                            HStack(spacing: 12) {
                                // Save/Remove toggle
                                Button(action: {
                                    viewModel.toggleSaved(property)
                                    HapticManager.shared.buttonTap()
                                }) {
                                    HStack {
                                        Image(systemName: viewModel.isPropertySaved(property) ? "heart.fill" : "heart")
                                        Text(viewModel.isPropertySaved(property) ? "Saved" : "Save")
                                    }
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(viewModel.isPropertySaved(property) ? .passRed : .white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .strokeBorder(
                                                viewModel.isPropertySaved(property) ? Color.passRed : Color.white.opacity(0.3),
                                                lineWidth: 1.5
                                            )
                                    )
                                }

                                // Share button
                                Button(action: {
                                    showShareSheet = true
                                }) {
                                    Image(systemName: "square.and.arrow.up")
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(.white)
                                        .frame(width: 50, height: 48)
                                        .background(
                                            RoundedRectangle(cornerRadius: 12)
                                                .strokeBorder(Color.white.opacity(0.3), lineWidth: 1.5)
                                        )
                                }
                            }
                        }
                        .padding(.top, 8)
                    }
                    .padding(20)
                }
            }
            .background(Color.luxDark)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
            .sheet(isPresented: $showShareSheet) {
                ShareSheet(items: ["\(property.title) - \(property.price)", URL(string: property.url) as Any])
            }
        }
        .presentationDetents([.large])
    }

    private func statCell(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.luxGold)

            Text(value)
                .font(.luxStat(18))
                .foregroundColor(.white)

            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.05))
        )
    }
}

// MARK: - Flow Layout for tags

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrange(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }

    private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> (positions: [CGPoint], size: CGSize) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
        }

        return (positions, CGSize(width: maxWidth, height: y + rowHeight))
    }
}

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
