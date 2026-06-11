import SwiftUI

@main
struct SpO2WirelessApp: App {
    var body: some Scene {
        WindowGroup {
            SplashView()
                .environmentObject(ConnectionSettings.shared)
        }
    }
}
