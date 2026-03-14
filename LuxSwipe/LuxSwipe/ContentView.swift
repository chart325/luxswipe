import SwiftUI

struct ContentView: View {
    @EnvironmentObject var viewModel: SwipeViewModel
    @State private var selectedTab: Int = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            CardStackView()
                .environmentObject(viewModel)
                .tabItem {
                    Image(systemName: "square.stack.3d.up")
                    Text("Discover")
                }
                .tag(0)

            SavedPropertiesView()
                .environmentObject(viewModel)
                .tabItem {
                    Image(systemName: "heart.fill")
                    Text("Saved")
                }
                .tag(1)
                .badge(viewModel.savedProperties.count)
        }
        .tint(.luxGold)
        .onAppear {
            configureTabBarAppearance()
        }
    }

    private func configureTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Color.luxDark)
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor.white.withAlphaComponent(0.4)
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor.white.withAlphaComponent(0.4)]
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color.luxGold)
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor(Color.luxGold)]
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}

#Preview {
    ContentView()
        .environmentObject(SwipeViewModel())
}
