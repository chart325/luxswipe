import SwiftUI

struct CardStackView: View {
    @EnvironmentObject var viewModel: SwipeViewModel
    @State private var showDetail: Bool = false

    var body: some View {
        VStack(spacing: 0) {
            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 3)

                    Rectangle()
                        .fill(Color.luxGold)
                        .frame(width: geometry.size.width * viewModel.progress, height: 3)
                        .animation(.easeInOut(duration: 0.3), value: viewModel.progress)
                }
            }
            .frame(height: 3)
            .padding(.horizontal, 16)
            .padding(.top, 8)

            // Remaining count
            Text("\(viewModel.remainingCount) properties remaining")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.white.opacity(0.5))
                .padding(.top, 8)

            Spacer()

            if viewModel.isLoading {
                shimmerCard
            } else if viewModel.isDeckEmpty {
                emptyDeckView
            } else {
                // Card stack
                ZStack {
                    // Third card (furthest back)
                    if let third = viewModel.thirdProperty {
                        cardPreview(for: third)
                            .scaleEffect(0.90)
                            .offset(y: 16)
                            .blur(radius: 2)
                    }

                    // Second card
                    if let next = viewModel.nextProperty {
                        cardPreview(for: next)
                            .scaleEffect(0.95)
                            .offset(y: 8)
                            .blur(radius: 1)
                    }

                    // Active card
                    if let current = viewModel.currentProperty {
                        SwipeCardView(
                            property: current,
                            onSwipeRight: { viewModel.swipeRight() },
                            onSwipeLeft: { viewModel.swipeLeft() }
                        )
                    }
                }
                .padding(.horizontal, 0)
            }

            Spacer()

            // Action buttons
            if !viewModel.isDeckEmpty && !viewModel.isLoading {
                HStack(spacing: 20) {
                    ActionButton(icon: "❌", color: .passRed, size: 60) {
                        viewModel.swipeLeft()
                    }

                    ActionButton(icon: "↩️", color: .gray, size: 44) {
                        viewModel.undoLast()
                    }

                    ActionButton(icon: "❤️", color: .likeGreen, size: 60) {
                        viewModel.swipeRight()
                    }

                    ActionButton(icon: "ℹ️", color: .blue, size: 44) {
                        showDetail = true
                    }
                }
                .padding(.bottom, 16)
            }
        }
        .sheet(isPresented: $showDetail) {
            if let property = viewModel.currentProperty {
                PropertyDetailView(property: property)
                    .environmentObject(viewModel)
            }
        }
    }

    // MARK: - Subviews

    private func cardPreview(for property: Property) -> some View {
        GeometryReader { geometry in
            let cardHeight = geometry.size.height * 0.72
            let cardWidth = geometry.size.width - 32

            ZStack {
                if let firstImage = property.images.first, let url = URL(string: firstImage) {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Rectangle()
                            .fill(Color.luxDark.opacity(0.6))
                    }
                    .frame(width: cardWidth, height: cardHeight)
                    .clipped()
                } else {
                    Rectangle()
                        .fill(Color.luxDark.opacity(0.8))
                        .frame(width: cardWidth, height: cardHeight)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
            .frame(maxWidth: .infinity)
        }
        .allowsHitTesting(false)
    }

    private var shimmerCard: some View {
        GeometryReader { geometry in
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.luxDark.opacity(0.6))
                .frame(
                    width: geometry.size.width - 32,
                    height: geometry.size.height * 0.72
                )
                .overlay(
                    VStack {
                        ProgressView()
                            .tint(.luxGold)
                            .scaleEffect(1.5)
                        Text("Loading properties...")
                            .font(.luxBody(14))
                            .foregroundColor(.white.opacity(0.5))
                            .padding(.top, 12)
                    }
                )
                .frame(maxWidth: .infinity)
        }
    }

    private var emptyDeckView: some View {
        VStack(spacing: 20) {
            Image(systemName: "sparkles")
                .font(.system(size: 60))
                .foregroundColor(.luxGold)

            Text("You've seen it all")
                .font(.luxTitle(28))
                .foregroundColor(.white)

            Text("You've explored every property in the collection")
                .font(.luxBody(16))
                .foregroundColor(.white.opacity(0.6))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Button(action: {
                // Switch to saved tab handled by parent
            }) {
                Text("View Saved Properties")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.luxDark)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 14)
                    .background(
                        Capsule()
                            .fill(Color.luxGold)
                    )
            }
            .padding(.top, 8)
        }
        .frame(maxHeight: .infinity)
    }
}
