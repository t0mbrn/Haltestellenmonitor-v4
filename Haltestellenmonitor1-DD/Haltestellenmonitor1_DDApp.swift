//
//  Haltestellenmonitor1_DDApp.swift
//  Haltestellenmonitor1-DD
//
//  Created by Peter Lohse on 18.04.23.
//

import SwiftUI
import WidgetKit
import HaltestellenmonitorKit

@main
struct Haltestellenmonitor1_DDApp: App {
    @Environment(\.scenePhase) var scenePhase

    var body: some Scene {
        WindowGroup {
            WelcomeView(isStarted: !stops.isEmpty) {
                ContentView()
            }
        }
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .active {
                WidgetCenter.shared.reloadAllTimelines()
            }
        }
    }
}
