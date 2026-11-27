import ActivityKit
import SwiftUI
import WidgetKit

struct HUDLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: HUDAttributes.self) { context in
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(context.attributes.appName)
                        .font(.headline.bold())
                    Spacer()
                    Circle()
                        .fill(context.state.isEnabled ? .green : .gray)
                        .frame(width: 9, height: 9)
                }

                Text(context.state.isEnabled ? "HUD đang bật" : "HUD đã tắt")
                    .font(.subheadline)

                HStack {
                    Text("Tâm ảo")
                    Spacer()
                    Text(context.state.crosshairEnabled
                         ? context.state.styleName
                         : "Đã ẩn")
                        .fontWeight(.semibold)
                }

                Text("Trạng thái HUD • WhiteHex")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .padding()
            .activityBackgroundTint(Color.black)
            .activitySystemActionForegroundColor(Color.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Text("WH").font(.headline.bold())
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Image(systemName: context.state.isEnabled
                          ? "scope" : "xmark.circle")
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(context.state.isEnabled
                             ? "HUD đang bật" : "HUD đã tắt")
                            .font(.caption.bold())
                        Text(context.state.crosshairEnabled
                             ? context.state.styleName : "Tâm ảo đã ẩn")
                            .font(.caption2)
                    }
                }
            } compactLeading: {
                Text("WH").font(.caption.bold())
            } compactTrailing: {
                Image(systemName: context.state.isEnabled
                      ? "scope" : "xmark")
            } minimal: {
                Text("WH").font(.caption2.bold())
            }
        }
    }
}

@main
struct HUDWidgetBundle: WidgetBundle {
    var body: some Widget {
        HUDLiveActivityWidget()
    }
}
