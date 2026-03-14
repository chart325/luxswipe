import Foundation

final class DataLoader {
    static func loadProperties() -> [Property] {
        guard let url = Bundle.main.url(forResource: "properties", withExtension: "json") else {
            print("properties.json not found in bundle")
            return []
        }

        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            let properties = try decoder.decode([Property].self, from: data)
            return properties
        } catch {
            print("Failed to decode properties: \(error)")
            return []
        }
    }
}
