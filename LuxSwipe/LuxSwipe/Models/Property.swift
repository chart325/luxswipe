import Foundation

struct Property: Codable, Identifiable, Equatable {
    let id: String
    let title: String
    let location: String
    let price: String
    let priceRaw: Int
    let currency: String
    let bedrooms: Int
    let bathrooms: Int
    let surfaceM2: Int
    let propertyType: String
    let description: String
    let images: [String]
    let url: String
    let tags: [String]

    enum CodingKeys: String, CodingKey {
        case id, title, location, price
        case priceRaw = "price_raw"
        case currency, bedrooms, bathrooms
        case surfaceM2 = "surface_m2"
        case propertyType = "property_type"
        case description, images, url, tags
    }
}
