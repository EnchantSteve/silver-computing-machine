import WidgetKit
import SwiftUI
import ActivityKit

@main
struct IslandAnswerLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: IslandAnswerAttributes.self) { context in
            VStack(alignment: .leading, spacing: 6) {
                Label("答案", systemImage: "sparkles")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Text(context.state.answer)
                    .font(.body)
                    .lineLimit(4)
                Text(context.state.updatedAt, style: .time)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .padding(12)
            .activityBackgroundTint(Color.black.opacity(0.82))
            .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "sparkles")
                        .foregroundStyle(.yellow)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(context.state.updatedAt, style: .time)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                DynamicIslandExpandedRegion(.center) {
                    Text(context.state.answer)
                        .font(.headline)
                        .lineLimit(4)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("点击打开应用")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            } compactLeading: {
                Image(systemName: "sparkles")
                    .foregroundStyle(.yellow)
            } compactTrailing: {
                Text("答案")
                    .font(.caption2)
            } minimal: {
                Image(systemName: "sparkles")
                    .foregroundStyle(.yellow)
            }
            .widgetURL(URL(string: "islandanswer://open"))
            .keylineTint(.yellow)
        }
    }
}
