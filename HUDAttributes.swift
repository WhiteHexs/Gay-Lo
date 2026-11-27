import ActivityKit
import Foundation

// File này phải được thêm vào cả App Target và Widget Extension Target.
struct HUDAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var isEnabled: Bool
        var crosshairEnabled: Bool
        var styleName: String
        var updatedAt: Date
    }

    var appName: String
}
