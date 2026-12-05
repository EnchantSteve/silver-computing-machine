import SwiftUI

@main
struct IslandAnswerApp: App {
    @StateObject private var model = AppViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(model)
                .onOpenURL { _ in
                    Task { await model.refreshFromStore() }
                }
        }
    }
}
