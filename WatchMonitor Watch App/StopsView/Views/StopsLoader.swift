import SwiftUI
import HaltestellenmonitorKit

/// Downloads the stop list on the first launch, then shows the app.
struct StopsLoader<Content: View>: View {
    @State private var isLoaded = !stops.isEmpty
    @State private var hasFailed = false
    @ViewBuilder let content: () -> Content

    var body: some View {
        if isLoaded {
            content()
        } else if hasFailed {
            ContentUnavailableView {
                Label("Haltestellen konnten nicht geladen werden", systemImage: "wifi.slash")
            } actions: {
                Button("Erneut versuchen") {
                    hasFailed = false
                }
            }
        } else {
            ProgressView("Haltestellen werden geladen …")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .task {
                    do {
                        try await updateStops()
                        isLoaded = true
                    } catch {
                        hasFailed = true
                    }
                }
        }
    }
}
