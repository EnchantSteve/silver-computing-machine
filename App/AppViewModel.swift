import Foundation
import ActivityKit
import SwiftUI

@MainActor
final class AppViewModel: ObservableObject {
    @Published var recognizedText: String = ""
    @Published var answer: String = ""
    @Published var status: String = ""
    @Published var isActivityActive = false

    init() {
        recognizedText = SharedStore.shared.recognizedText
        answer = SharedStore.shared.answer

        DarwinNotifier.shared.observe(SharedStore.ocrTextUpdated) { [weak self] in
            Task { @MainActor in
                self?.recognizedText = SharedStore.shared.recognizedText
            }
        }

        DarwinNotifier.shared.observe(SharedStore.answerReady) { [weak self] in
            Task { @MainActor in
                await self?.refreshFromStore()
            }
        }

        DarwinNotifier.shared.observe(SharedStore.displaySettingsChanged) { [weak self] in
            Task { @MainActor in
                await self?.refreshFromStore()
            }
        }
    }

    func refreshFromStore() async {
        recognizedText = SharedStore.shared.recognizedText
        answer = SharedStore.shared.answer
        await updateActivity()
    }

    func startLiveActivity() {
        do {
            let attributes = IslandAnswerAttributes(sessionName: "灵动答题")
            let state = IslandAnswerAttributes.ContentState(
                answer: answer.isEmpty ? "等待取帧…" : answer,
                updatedAt: Date()
            )
            _ = try Activity.request(
                attributes: attributes,
                contentState: state,
                pushType: nil
            )
            isActivityActive = true
            status = "灵动岛已启动"
        } catch {
            status = "启动失败：\(error.localizedDescription)"
        }
    }

    func endLiveActivity() async {
        for activity in await Activity<IslandAnswerAttributes>.activities {
            await activity.end(using: nil, dismissalPolicy: .immediate)
        }
        isActivityActive = false
        status = "灵动岛已结束"
    }

    private func updateActivity() async {
        guard let activity = await Activity<IslandAnswerAttributes>.activities.first else { return }
        let state = IslandAnswerAttributes.ContentState(
            answer: answer.isEmpty ? "识别中…" : answer,
            updatedAt: Date()
        )
        await activity.update(using: state)
    }
}
