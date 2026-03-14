import SwiftUI

struct OnboardingView: View {
    @Binding var isOnboardingComplete: Bool
    @State private var currentPage: Int = 0

    var body: some View {
        ZStack {
            Color.luxDark.ignoresSafeArea()

            TabView(selection: $currentPage) {
                // Screen 1: Discover
                onboardingPage(
                    icon: "globe.europe.africa.fill",
                    title: "Discover the world's most\nextraordinary properties",
                    subtitle: "From Mediterranean villas to Alpine châteaux,\nexplore luxury real estate worldwide",
                    pageIndex: 0
                )
                .tag(0)

                // Screen 2: Swipe
                onboardingPage(
                    icon: "hand.draw.fill",
                    title: "Swipe right to save,\nleft to pass",
                    subtitle: "A simple gesture to curate your\ndream property collection",
                    pageIndex: 1
                )
                .tag(1)

                // Screen 3: Saved
                VStack(spacing: 30) {
                    Spacer()

                    Image(systemName: "heart.circle.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.luxGold, .luxGold.opacity(0.6)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )

                    VStack(spacing: 12) {
                        Text("Your saved properties,\nalways at hand")
                            .font(.luxTitle(28))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)

                        Text("Build your portfolio of dream properties\nand revisit them anytime")
                            .font(.luxBody(16))
                            .foregroundColor(.white.opacity(0.6))
                            .multilineTextAlignment(.center)
                    }

                    Spacer()

                    // Get Started button
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            isOnboardingComplete = true
                        }
                    }) {
                        Text("Get Started")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.luxDark)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color.luxGold)
                            )
                    }
                    .padding(.horizontal, 40)
                    .padding(.bottom, 60)
                }
                .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))

            // Skip button
            if currentPage < 2 {
                VStack {
                    HStack {
                        Spacer()
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                isOnboardingComplete = true
                            }
                        }) {
                            Text("Skip")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(.white.opacity(0.6))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                        }
                    }
                    .padding(.top, 8)
                    Spacer()
                }
            }
        }
    }

    private func onboardingPage(icon: String, title: String, subtitle: String, pageIndex: Int) -> some View {
        VStack(spacing: 30) {
            Spacer()

            Image(systemName: icon)
                .font(.system(size: 80))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.luxGold, .luxGold.opacity(0.6)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            VStack(spacing: 12) {
                Text(title)
                    .font(.luxTitle(28))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)

                Text(subtitle)
                    .font(.luxBody(16))
                    .foregroundColor(.white.opacity(0.6))
                    .multilineTextAlignment(.center)
            }

            Spacer()
            Spacer()
        }
    }
}
