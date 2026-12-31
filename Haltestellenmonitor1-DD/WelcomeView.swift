import SwiftUI
import HaltestellenmonitorKit

/// Shown until the stop list has been downloaded once, then shows the app.
struct WelcomeView<Content: View>: View {
    @State var isStarted: Bool
    @ViewBuilder let content: () -> Content

    @State private var isLoaded = !stops.isEmpty
    @State private var isLoading = false
    @State private var showError = false

    var body: some View {
        if isLoaded && isStarted {
            content()
        } else {
            welcome
                .task { await loadStops() }
                .alert("Die Haltestellen konnten nicht geladen werden.", isPresented: $showError) {
                } message: {
                    Text("Prüfe deine Internetverbindung und versuche es erneut.")
                }
        }
    }

    private var welcome: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                Text("Willkommen beim Haltestellenmonitor")
                    .font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
                    .padding(.bottom, 8)
                feature("h.circle.fill", "Abfahrten", "Sieh in Echtzeit, wann deine Bahn oder dein Bus fährt.")
                feature("app.connected.to.app.below.fill", "Verbindungen", "Finde den besten Weg durch Dresden und das Umland.")
                feature("map.fill", "Karte", "Entdecke Haltestellen in deiner Nähe.")
                feature("star.fill", "Favoriten und Widgets", "Behalte deine Haltestellen auf dem Home-Bildschirm im Blick.")
            }
            .frame(maxWidth: 500, alignment: .leading)
            .padding(32)
            .padding(.top, 32)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            Button {
                isStarted = true
                Task { await loadStops() }
            } label: {
                ZStack {
                    Text("Los geht’s").opacity(isStarted ? 0 : 1)
                    if isStarted {
                        ProgressView().tint(.black)
                    }
                }
                .bold()
                .frame(maxWidth: .infinity)
                .foregroundStyle(.black)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.capsule)
            .controlSize(.large)
            .tint(Color("MapColor"))
            .allowsHitTesting(!isStarted)
            .frame(maxWidth: 500)
            .padding(.horizontal, 32)
            .padding(.vertical)
        }
    }

    private func feature(_ icon: String, _ title: LocalizedStringKey, _ text: LocalizedStringKey) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title)
                .frame(width: 44)
                .foregroundStyle(.tint)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline)
                Text(text).foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func loadStops() async {
        guard !isLoaded, !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            try await updateStops()
            isLoaded = true
        } catch {
            showError = isStarted
            isStarted = false
        }
    }
}
