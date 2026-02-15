import SwiftUI

@main
struct YunnanEchoesApp: App {
    @StateObject private var audioService = AudioService()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(audioService)
                .statusBar(hidden: true)
        }
    }
}
