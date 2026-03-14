import SwiftUI
import Combine

@MainActor
final class SwipeViewModel: ObservableObject {
    @Published var properties: [Property] = []
    @Published var currentIndex: Int = 0
    @Published var savedProperties: [Property] = []
    @Published var skippedProperties: [Property] = []
    @Published var isLoading: Bool = true

    private var history: [(property: Property, action: SwipeAction)] = []

    private let savedKey = "luxswipe_saved_properties"

    var currentProperty: Property? {
        guard currentIndex < properties.count else { return nil }
        return properties[currentIndex]
    }

    var nextProperty: Property? {
        guard currentIndex + 1 < properties.count else { return nil }
        return properties[currentIndex + 1]
    }

    var thirdProperty: Property? {
        guard currentIndex + 2 < properties.count else { return nil }
        return properties[currentIndex + 2]
    }

    var progress: Double {
        guard !properties.isEmpty else { return 0 }
        return Double(currentIndex) / Double(properties.count)
    }

    var remainingCount: Int {
        max(0, properties.count - currentIndex)
    }

    var isDeckEmpty: Bool {
        currentIndex >= properties.count
    }

    init() {
        loadSavedProperties()
        loadProperties()
    }

    func loadProperties() {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.properties = DataLoader.loadProperties()
            self?.isLoading = false
        }
    }

    func swipeRight() {
        guard let property = currentProperty else { return }
        history.append((property: property, action: .liked))
        if !savedProperties.contains(where: { $0.id == property.id }) {
            savedProperties.append(property)
            persistSavedProperties()
        }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            currentIndex += 1
        }
        HapticManager.shared.swipeRight()
    }

    func swipeLeft() {
        guard let property = currentProperty else { return }
        history.append((property: property, action: .skipped))
        skippedProperties.append(property)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            currentIndex += 1
        }
        HapticManager.shared.swipeLeft()
    }

    func undoLast() {
        guard !history.isEmpty, currentIndex > 0 else { return }
        let last = history.removeLast()
        currentIndex -= 1

        if last.action == .liked {
            savedProperties.removeAll { $0.id == last.property.id }
            persistSavedProperties()
        } else {
            skippedProperties.removeAll { $0.id == last.property.id }
        }
        HapticManager.shared.undo()
    }

    func removeFromSaved(_ property: Property) {
        savedProperties.removeAll { $0.id == property.id }
        persistSavedProperties()
    }

    func isPropertySaved(_ property: Property) -> Bool {
        savedProperties.contains { $0.id == property.id }
    }

    func toggleSaved(_ property: Property) {
        if isPropertySaved(property) {
            removeFromSaved(property)
        } else {
            savedProperties.append(property)
            persistSavedProperties()
        }
    }

    // MARK: - Persistence

    private func persistSavedProperties() {
        if let data = try? JSONEncoder().encode(savedProperties) {
            UserDefaults.standard.set(data, forKey: savedKey)
        }
    }

    private func loadSavedProperties() {
        guard let data = UserDefaults.standard.data(forKey: savedKey),
              let properties = try? JSONDecoder().decode([Property].self, from: data) else {
            return
        }
        savedProperties = properties
    }
}
