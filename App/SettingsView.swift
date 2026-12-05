import SwiftUI

struct SettingsView: View {
    @State private var settings = SharedStore.shared.settings

    var body: some View {
        Form {
            TextField("接口地址", text: $settings.endpoint)
                .textInputAutocapitalization(.never)
                .keyboardType(.URL)
            SecureField("API Key", text: $settings.apiKey)
            TextField("模型", text: $settings.model)
                .textInputAutocapitalization(.never)
            TextField("提示词", text: $settings.systemPrompt, axis: .vertical)
                .lineLimit(3...6)
            Stepper(value: $settings.ocrInterval, in: 0.5...10, step: 0.5) {
                Text("OCR 间隔：\(settings.ocrInterval, specifier: "%.1f") 秒")
            }
            Button("保存设置") {
                SharedStore.shared.settings = settings
            }
        }
        .navigationTitle("设置")
    }
}
