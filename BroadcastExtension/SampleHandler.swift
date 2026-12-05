import ReplayKit
import CoreImage
import CoreMedia
import Foundation

final class SampleHandler: RPBroadcastSampleHandler {
    private let ocr = OCRService()
    private let lock = NSLock()
    private var lastOCR = Date.distantPast

    override func broadcastStarted(withSetupInfo setupInfo: [String: NSObject]?) {
        SharedStore.shared.recognizedText = ""
    }

    override func processSampleBuffer(_ sampleBuffer: CMSampleBuffer, with sampleBufferType: RPSampleBufferType) {
        guard sampleBufferType == .video else { return }

        let settings = SharedStore.shared.settings
        let now = Date()

        lock.lock()
        guard now.timeIntervalSince(lastOCR) >= settings.ocrInterval else {
            lock.unlock()
            return
        }
        lastOCR = now
        lock.unlock()

        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        let image = CIImage(cvPixelBuffer: pixelBuffer)

        do {
            let text = try ocr.recognize(image)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty else { return }

            SharedStore.shared.recognizedText = text

            Task.detached(priority: .utility) {
                do {
                    let answer = try await DefaultAnswerProvider()
                        .answer(for: text, settings: settings)
                    SharedStore.shared.answer = answer
                } catch {
                    SharedStore.shared.answer = "答案生成失败：\(error.localizedDescription)"
                }
            }
        } catch {
            // 单帧 OCR 失败时忽略，等待下一帧。
        }
    }
}
