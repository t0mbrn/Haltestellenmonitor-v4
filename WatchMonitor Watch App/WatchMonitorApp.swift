//
//  WatchMonitorApp.swift
//  WatchMonitor Watch App
//
//  Created by Peter Lohse on 22.04.23.
//

import SwiftUI
import HaltestellenmonitorKit

@main
struct WatchMonitor_Watch_AppApp: App {
    var body: some Scene {
        WindowGroup {
            StopsLoader {
                ContentView()
            }
                .dynamicTypeSize(.medium ... .large)
        }
    }
}
