import UIKit

final class HapticManager {
    static let shared = HapticManager()
    private init() {}

    private let lightImpact = UIImpactFeedbackGenerator(style: .light)
    private let mediumImpact = UIImpactFeedbackGenerator(style: .medium)
    private let heavyImpact = UIImpactFeedbackGenerator(style: .heavy)
    private let notification = UINotificationFeedbackGenerator()

    func prepareAll() {
        lightImpact.prepare()
        mediumImpact.prepare()
        heavyImpact.prepare()
        notification.prepare()
    }

    func thresholdCrossed() {
        lightImpact.impactOccurred()
    }

    func swipeRight() {
        notification.notificationOccurred(.success)
    }

    func swipeLeft() {
        mediumImpact.impactOccurred()
    }

    func undo() {
        notification.notificationOccurred(.warning)
    }

    func buttonTap() {
        lightImpact.impactOccurred()
    }
}
