import OmenKit
import SharedUI
import SwiftUI

@main
struct OmenApp: App {
    @State private var model = AppModel(arguments: ProcessInfo.processInfo.arguments)

    var body: some Scene {
        WindowGroup {
            ContentView(model: model)
                .sharedTheme(.omen)
                .followsLookIcons(appGroup: SharedStore.appGroup)
        }
    }
}
