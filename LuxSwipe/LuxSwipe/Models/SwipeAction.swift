import Foundation

enum SwipeAction: Codable {
    case liked
    case skipped
}

struct SwipeRecord: Codable {
    let propertyId: String
    let action: SwipeAction
    let timestamp: Date
}
