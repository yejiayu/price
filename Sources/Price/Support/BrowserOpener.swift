import Foundation

enum BrowserOpener {
    static func open(url: URL) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/open")
        process.arguments = [url.absoluteString]

        do {
            try process.run()
        } catch {
            print("Failed to open browser: \(error)")
        }
    }
}
