import WidgetKit
import SwiftUI
import ActivityKit

@main
struct IslandAnswerLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: IslandAnswerAttributes.self) { context in
            let settings = SharedStore.shared.displaySettings
            return VStack(alignment: .leading, spacing: 6) {
                if settings.showLabel {
                    Label("答案", systemImage: settings.showIcon ? "sparkles" : "text.bubble")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Text(context.state.answer)
                    .font(.system(size: settings.fontSize))
                    .lineLimit(settings.lineLimit)
                if settings.showTimestamp {
                    Text(context.state.updatedAt, style: .time)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(12)
            .activityBackgroundTint(Color.black.opacity(0.82))
            .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            let settings = SharedStore.shared.displaySettings
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    if settings.showIcon {
                        Image(systemName: "sparkles")
                            .foregroundStyle(.yellow)
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    if settings.showTimestamp {
                        Text(context.state.updatedAt, style: .time)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                DynamicIslandExpandedRegion(.center) {
                    VStack(alignment: .leading, spacing: 2) {
                        if settings.showLabel {
                            Text("答案")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        Text(context.state.answer)
                            .font(.system(size: max(11, settings.fontSize - 2)))
                            .lineLimit(settings.lineLimit)
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("点击打开应用")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            } compactLeading: {
                if settings.showIcon {
                    Image(systemName: "sparkles")
                        .foregroundStyle(.yellow)
                } else {
                    Text(settings.compactText.isEmpty ? "答" : settings.compactText)
                        .font(.caption2)
                }
            } compactTrailing: {
                Text(settings.compactText.isEmpty ? "答案" : settings.compactText)
                    .font(.caption2)
                    .lineLimit(1)
            } minimal: {
                if settings.showIcon {
                    Image(systemName: "sparkles")
                        .foregroundStyle(.yellow)
                } else {
                    Text("·")
                        .font(.caption2)
                }
            }
            .widgetURL(URL(string: "islandanswer://open"))
            .keylineTint(.yellow)
        }
    }
}
