import SwiftUI

struct IslandDisplaySettingsView: View {
    @State private var draft = SharedStore.shared.displaySettings

    var body: some View {
        Form {
            Section("字体与显示") {
                Stepper(value: $draft.fontSize, in: 10...30, step: 1) {
                    Text("正文字号：\(Int(draft.fontSize))")
                }
                Stepper(value: $draft.lineLimit, in: 1...8) {
                    Text("显示行数：\(draft.lineLimit)")
                }
                Toggle("显示“答案”标签", isOn: $draft.showLabel)
                Toggle("显示时间", isOn: $draft.showTimestamp)
                Toggle("显示图标", isOn: $draft.showIcon)
                TextField("紧凑模式文字", text: $draft.compactText)
                    .textInputAutocapitalization(.never)
            }

            Section("预览") {
                IslandPreview(settings: draft)
            }
        }
        .navigationTitle("灵动岛显示")
        .onChange(of: draft) { _, newValue in
            SharedStore.shared.displaySettings = newValue
        }
    }
}

private struct IslandPreview: View {
    let settings: IslandDisplaySettings

    var body: some View {
        VStack(spacing: 16) {
            ZStack(alignment: .topLeading) {
                Capsule()
                    .fill(Color.black)
                    .frame(width: 320, height: 104)
                HStack(alignment: .top, spacing: 8) {
                    if settings.showIcon {
                        Image(systemName: "sparkles")
                            .foregroundStyle(.yellow)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        if settings.showLabel {
                            Text("答案")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        Text("B. 锥面环")
                            .font(.system(size: settings.fontSize))
                            .lineLimit(settings.lineLimit)
                        if settings.showTimestamp {
                            Text("21:07")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .foregroundStyle(.white)
                .padding(16)
            }

            HStack(spacing: 12) {
                Capsule()
                    .fill(Color.black)
                    .frame(width: 130, height: 44)
                    .overlay {
                        HStack(spacing: 4) {
                            if settings.showIcon {
                                Image(systemName: "sparkles")
                                    .foregroundStyle(.yellow)
                            }
                            Text(settings.compactText.isEmpty ? "答案" : settings.compactText)
                                .font(.caption2)
                        }
                        .foregroundStyle(.white)
                    }

                Circle()
                    .fill(Color.black)
                    .frame(width: 44, height: 44)
                    .overlay {
                        Image(systemName: "sparkles")
                            .foregroundStyle(.yellow)
                    }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}
