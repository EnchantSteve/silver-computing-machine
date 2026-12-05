import SwiftUI

struct ContentView: View {
    @EnvironmentObject var model: AppViewModel

    var body: some View {
        NavigationStack {
            Form {
                Section("状态") {
                    Label(
                        model.status.isEmpty ? "准备就绪" : model.status,
                        systemImage: "info.circle"
                    )
                    VStack(alignment: .leading, spacing: 4) {
                        Text("识别文本")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(model.recognizedText.isEmpty ? "—" : model.recognizedText)
                            .font(.footnote)
                            .lineLimit(4)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("最新答案")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(model.answer.isEmpty ? "—" : model.answer)
                            .font(.footnote)
                            .lineLimit(4)
                    }
                }

                Section("灵动岛") {
                    Button(model.isActivityActive ? "结束灵动岛" : "启动灵动岛") {
                        Task {
                            if model.isActivityActive {
                                await model.endLiveActivity()
                            } else {
                                model.startLiveActivity()
                            }
                        }
                    }
                }

                Section("取帧") {
                    if let broadcastID = BroadcastExtensionLocator.bundleIdentifier {
                        BroadcastPickerView(preferredExtension: broadcastID)
                            .frame(height: 44)
                        Text("点上面的“开始广播”即可取帧。扩展会自动 OCR，优先用内置 300 题题库匹配答案；本 App 在前台时会实时刷新灵动岛。")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    } else {
                        Text("未找到取帧扩展，请重新安装 App")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }

                NavigationLink("灵动岛显示设置") {
                    IslandDisplaySettingsView()
                }

                NavigationLink("答案接口设置（可选）") {
                    SettingsView()
                }
            }
            .navigationTitle("灵动答题")
        }
    }
}
