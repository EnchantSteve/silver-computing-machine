import Foundation

enum BroadcastExtensionLocator {
    static var bundleIdentifier: String? {
        guard let plugins = Bundle.main.builtInPlugInsURL,
              let urls = try? FileManager.default.contentsOfDirectory(
                  at: plugins,
                  includingPropertiesForKeys: nil
              )
        else { return nil }

        for url in urls where url.pathExtension == "appex" {
            let infoURL = url.appendingPathComponent("Info.plist")
            guard let info = NSDictionary(contentsOf: infoURL),
                  let extensionDict = info["NSExtension"] as? [String: Any],
                  let point = extensionDict["NSExtensionPointIdentifier"] as? String,
                  point == "com.apple.replaykit.upload-extension",
                  let identifier = info["CFBundleIdentifier"] as? String
            else { continue }
            return identifier
        }
        return nil
    }
}
