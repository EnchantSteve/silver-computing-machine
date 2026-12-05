import SwiftUI
import ReplayKit

struct BroadcastLauncherView: UIViewControllerRepresentable {
    @Binding var isPresented: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator(isPresented: $isPresented)
    }

    func makeUIViewController(context: Context) -> UIViewController {
        UIViewController()
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        guard isPresented, !context.coordinator.isLoading else { return }
        context.coordinator.isLoading = true

        RPBroadcastActivityViewController.load { controller, error in
            DispatchQueue.main.async {
                context.coordinator.isLoading = false
                guard let controller else {
                    context.coordinator.dismiss()
                    return
                }
                controller.delegate = context.coordinator
                uiViewController.present(controller, animated: true) {
                    _ = error
                }
            }
        }
    }

    final class Coordinator: NSObject, RPBroadcastActivityViewControllerDelegate {
        private var isPresented: Binding<Bool>
        var isLoading = false

        init(isPresented: Binding<Bool>) {
            self.isPresented = isPresented
        }

        func broadcastActivityViewController(
            _ broadcastActivityViewController: RPBroadcastActivityViewController,
            didFinishWith broadcastController: RPBroadcastController?,
            error: Error?
        ) {
            broadcastActivityViewController.dismiss(animated: true) { [weak self] in
                self?.dismiss()
            }
        }

        func dismiss() {
            isPresented.wrappedValue = false
        }
    }
}
