import SwiftUI

@main
struct LuxSwipeApp: App {
    @StateObject private var viewModel = SwipeViewModel()
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false

    var body: some Scene {
        WindowGroup {
            if hasCompletedOnboarding {
                ContentView()
                    .environmentObject(viewModel)
                    .preferredColorScheme(.dark)
            } else {
                OnboardingView(isOnboardingComplete: $hasCompletedOnboarding)
                    .preferredColorScheme(.dark)
            }
        }
    }
}
