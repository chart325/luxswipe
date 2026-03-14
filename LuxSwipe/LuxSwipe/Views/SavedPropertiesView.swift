import SwiftUI

enum SortOption: String, CaseIterable {
    case recentlySaved = "Recently Saved"
    case priceAscending = "Price: Low to High"
    case priceDescending = "Price: High to Low"
    case location = "Location"
}

struct SavedPropertiesView: View {
    @EnvironmentObject var viewModel: SwipeViewModel
    @State private var isGridLayout: Bool = false
    @State private var selectedProperty: Property?
    @State private var sortOption: SortOption = .recentlySaved
    @State private var showDeleteConfirmation: Bool = false
    @State private var propertyToDelete: Property?

    private var sortedProperties: [Property] {
        switch sortOption {
        case .recentlySaved:
            return viewModel.savedProperties
        case .priceAscending:
            return viewModel.savedProperties.sorted { $0.priceRaw < $1.priceRaw }
        case .priceDescending:
            return viewModel.savedProperties.sorted { $0.priceRaw > $1.priceRaw }
        case .location:
            return viewModel.savedProperties.sorted { $0.location < $1.location }
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.savedProperties.isEmpty {
                    emptyStateView
                } else {
                    VStack(spacing: 0) {
                        // Sort and layout controls
                        HStack {
                            Menu {
                                ForEach(SortOption.allCases, id: \.self) { option in
                                    Button(action: { sortOption = option }) {
                                        HStack {
                                            Text(option.rawValue)
                                            if sortOption == option {
                                                Image(systemName: "checkmark")
                                            }
                                        }
                                    }
                                }
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: "arrow.up.arrow.down")
                                    Text(sortOption.rawValue)
                                        .font(.system(size: 13))
                                }
                                .foregroundColor(.luxGold)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(
                                    Capsule()
                                        .fill(Color.luxGold.opacity(0.1))
                                )
                            }

                            Spacer()

                            Button(action: {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    isGridLayout.toggle()
                                }
                            }) {
                                Image(systemName: isGridLayout ? "list.bullet" : "square.grid.2x2")
                                    .foregroundColor(.luxGold)
                                    .padding(8)
                                    .background(
                                        Circle()
                                            .fill(Color.luxGold.opacity(0.1))
                                    )
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)

                        if isGridLayout {
                            gridView
                        } else {
                            listView
                        }
                    }
                }
            }
            .background(Color.luxDark)
            .navigationTitle("Saved")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(item: $selectedProperty) { property in
                PropertyDetailView(property: property)
                    .environmentObject(viewModel)
            }
            .alert("Remove Property", isPresented: $showDeleteConfirmation) {
                Button("Remove", role: .destructive) {
                    if let property = propertyToDelete {
                        withAnimation {
                            viewModel.removeFromSaved(property)
                        }
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Are you sure you want to remove this property from your saved list?")
            }
        }
    }

    // MARK: - List View

    private var listView: some View {
        List {
            ForEach(sortedProperties) { property in
                Button(action: { selectedProperty = property }) {
                    HStack(spacing: 14) {
                        // Thumbnail
                        if let first = property.images.first, let url = URL(string: first) {
                            AsyncImage(url: url) { image in
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            } placeholder: {
                                Rectangle()
                                    .fill(Color.luxDark.opacity(0.6))
                            }
                            .frame(width: 80, height: 80)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text(property.title)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .lineLimit(1)

                            Text(property.location)
                                .font(.system(size: 13))
                                .foregroundColor(.white.opacity(0.6))

                            Text(property.price)
                                .font(.luxPrice(15))
                                .foregroundColor(.luxGold)
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.3))
                    }
                    .padding(.vertical, 4)
                }
                .swipeActions(edge: .trailing) {
                    Button(role: .destructive) {
                        propertyToDelete = property
                        showDeleteConfirmation = true
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
                .listRowBackground(Color.luxDark)
                .listRowSeparatorTint(Color.white.opacity(0.1))
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    // MARK: - Grid View

    private var gridView: some View {
        ScrollView {
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12)
            ], spacing: 12) {
                ForEach(sortedProperties) { property in
                    Button(action: { selectedProperty = property }) {
                        VStack(alignment: .leading, spacing: 8) {
                            if let first = property.images.first, let url = URL(string: first) {
                                AsyncImage(url: url) { image in
                                    image
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                } placeholder: {
                                    Rectangle()
                                        .fill(Color.luxDark.opacity(0.6))
                                }
                                .frame(height: 140)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }

                            Text(property.title)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                                .lineLimit(1)

                            Text(property.location)
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.6))
                                .lineLimit(1)

                            Text(property.price)
                                .font(.luxPrice(13))
                                .foregroundColor(.luxGold)
                        }
                        .padding(8)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.white.opacity(0.05))
                        )
                    }
                }
            }
            .padding(16)
        }
    }

    // MARK: - Empty State

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "heart.circle")
                .font(.system(size: 70))
                .foregroundColor(.luxGold.opacity(0.4))

            Text("No Saved Properties")
                .font(.luxTitle(22))
                .foregroundColor(.white)

            Text("Start swiping to discover\ndream properties")
                .font(.luxBody(16))
                .foregroundColor(.white.opacity(0.5))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
