import SwiftUI

struct SwipeCardView: View {
    let property: Property
    let onSwipeRight: () -> Void
    let onSwipeLeft: () -> Void

    @State private var offset: CGSize = .zero
    @State private var currentImageIndex: Int = 0
    @State private var hasPassedThreshold: Bool = false

    private let swipeThreshold: CGFloat = 120

    var body: some View {
        GeometryReader { geometry in
            let cardHeight = geometry.size.height * 0.72
            let cardWidth = geometry.size.width - 32

            ZStack(alignment: .bottom) {
                // Image carousel
                ZStack {
                    if property.images.indices.contains(currentImageIndex),
                       let url = URL(string: property.images[currentImageIndex]) {
                        AsyncImage(url: url) { phase in
                            switch phase {
                            case .success(let image):
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: cardWidth, height: cardHeight)
                                    .clipped()
                            case .failure:
                                placeholderView(width: cardWidth, height: cardHeight)
                            case .empty:
                                shimmerView(width: cardWidth, height: cardHeight)
                            @unknown default:
                                placeholderView(width: cardWidth, height: cardHeight)
                            }
                        }
                    } else {
                        placeholderView(width: cardWidth, height: cardHeight)
                    }

                    // Tap areas for image carousel
                    HStack(spacing: 0) {
                        Color.clear
                            .contentShape(Rectangle())
                            .onTapGesture {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    currentImageIndex = max(0, currentImageIndex - 1)
                                }
                            }
                        Color.clear
                            .contentShape(Rectangle())
                            .onTapGesture {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    currentImageIndex = min(property.images.count - 1, currentImageIndex + 1)
                                }
                            }
                    }

                    // Image indicators
                    VStack {
                        HStack(spacing: 4) {
                            ForEach(0..<property.images.count, id: \.self) { index in
                                Capsule()
                                    .fill(index == currentImageIndex ? Color.white : Color.white.opacity(0.4))
                                    .frame(height: 3)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 12)

                        Spacer()
                    }
                }

                // Gradient overlay
                VStack {
                    Spacer()
                    LinearGradient(
                        colors: [.clear, Color.black.opacity(0.85)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: cardHeight * 0.4)
                }

                // Property type badge - top left
                VStack {
                    HStack {
                        Text(property.propertyType)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(.ultraThinMaterial)
                            .clipShape(Capsule())
                            .padding(.leading, 16)
                            .padding(.top, 24)
                        Spacer()
                    }
                    Spacer()
                }

                // Price badge - top right
                VStack {
                    HStack {
                        Spacer()
                        Text(property.price)
                            .font(.luxPrice(16))
                            .foregroundColor(.luxDark)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(Color.luxGold)
                            )
                            .padding(.trailing, 16)
                            .padding(.top, 24)
                    }
                    Spacer()
                }

                // LIKE / PASS overlays
                ZStack {
                    // LIKE overlay
                    Text("LIKE")
                        .font(.system(size: 42, weight: .black))
                        .foregroundColor(.likeGreen)
                        .padding(8)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .strokeBorder(Color.likeGreen, lineWidth: 3)
                        )
                        .rotationEffect(.degrees(-15))
                        .opacity(likeOpacity)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                        .padding(.top, 60)
                        .padding(.leading, 24)

                    // PASS overlay
                    Text("PASS")
                        .font(.system(size: 42, weight: .black))
                        .foregroundColor(.passRed)
                        .padding(8)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .strokeBorder(Color.passRed, lineWidth: 3)
                        )
                        .rotationEffect(.degrees(15))
                        .opacity(passOpacity)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                        .padding(.top, 60)
                        .padding(.trailing, 24)
                }

                // Bottom content
                VStack(alignment: .leading, spacing: 8) {
                    Text(property.title)
                        .font(.luxTitle(24))
                        .foregroundColor(.white)
                        .lineLimit(2)

                    HStack(spacing: 4) {
                        Image(systemName: "mappin.circle.fill")
                            .font(.system(size: 14))
                        Text(property.location)
                            .font(.luxBody(16))
                    }
                    .foregroundColor(.white.opacity(0.9))

                    PropertyStatRow(
                        bedrooms: property.bedrooms,
                        bathrooms: property.bathrooms,
                        surfaceM2: property.surfaceM2
                    )
                    .padding(.top, 4)

                    // Tags
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(property.tags, id: \.self) { tag in
                                TagPillView(tag: tag)
                            }
                        }
                    }
                    .padding(.top, 4)
                }
                .padding(20)
            }
            .frame(width: cardWidth, height: cardHeight)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(color: .black.opacity(0.3), radius: 15, x: 0, y: 8)
            .offset(x: offset.width, y: offset.height * 0.3)
            .rotationEffect(.degrees(Double(offset.width) / 20))
            .scaleEffect(1 - abs(offset.width) / 1500)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        offset = value.translation
                        let crossed = abs(offset.width) > swipeThreshold
                        if crossed && !hasPassedThreshold {
                            hasPassedThreshold = true
                            HapticManager.shared.thresholdCrossed()
                        } else if !crossed {
                            hasPassedThreshold = false
                        }
                    }
                    .onEnded { value in
                        if value.translation.width > swipeThreshold {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                offset = CGSize(width: 500, height: 0)
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                onSwipeRight()
                                offset = .zero
                                currentImageIndex = 0
                                hasPassedThreshold = false
                            }
                        } else if value.translation.width < -swipeThreshold {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                offset = CGSize(width: -500, height: 0)
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                onSwipeLeft()
                                offset = .zero
                                currentImageIndex = 0
                                hasPassedThreshold = false
                            }
                        } else {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                offset = .zero
                                hasPassedThreshold = false
                            }
                        }
                    }
            )
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Computed

    private var likeOpacity: Double {
        max(0, min(1, Double(offset.width) / 100))
    }

    private var passOpacity: Double {
        max(0, min(1, Double(-offset.width) / 100))
    }

    // MARK: - Subviews

    private func placeholderView(width: CGFloat, height: CGFloat) -> some View {
        Rectangle()
            .fill(Color.luxDark.opacity(0.8))
            .frame(width: width, height: height)
            .overlay(
                Image(systemName: "photo")
                    .font(.system(size: 40))
                    .foregroundColor(.white.opacity(0.3))
            )
    }

    private func shimmerView(width: CGFloat, height: CGFloat) -> some View {
        Rectangle()
            .fill(Color.luxDark.opacity(0.6))
            .frame(width: width, height: height)
            .overlay(
                ProgressView()
                    .tint(.luxGold)
                    .scaleEffect(1.5)
            )
    }
}
