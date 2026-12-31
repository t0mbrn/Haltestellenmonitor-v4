//
//  StopsView.swift
//  Haltestellenmonitor1-DD
//
//  Created by Peter Lohse on 18.04.23.
//

import SwiftUI
import HaltestellenmonitorKit

struct StopsView: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @EnvironmentObject var locationManager: LocationManager
    @EnvironmentObject var favoriteStops: FavoriteStop
    @EnvironmentObject var stopManager: StopManager
    @State private var searchText = ""
    @State private var visible: NavigationSplitViewVisibility = .doubleColumn

    var body: some View {
        NavigationSplitView(columnVisibility: $visible) {
            List(searchResults, id: \.self, selection: $stopManager.selectedStop) { stop in
                ZStack {
                    NavigationLink(value: stop) {
                        EmptyView()
                    }
                    .opacity(0.0)
                    .buttonStyle(.plain)

                    StopRow(stop: stop)
                }
                .swipeActions(edge: .trailing) {
                    if favoriteStops.isFavorite(stopID: stop.stopID) {
                        Button {
                            favoriteStops.remove(stopID: stop.stopID)
                        } label: {
                            Label("Unstar", systemImage: "star.fill")
                        }
                        .tint(.red)
                    } else {
                        Button {
                            favoriteStops.add(stopID: stop.stopID)
                        } label: {
                            Label("Star", systemImage: "star")
                        }
                        .tint(.yellow)
                    }
                }
            }
            .navigationTitle("🚏 Haltestellen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                Button {
                    locationManager.requestCurrentLocation()
                } label: {
                    Label("Position aktualisieren", systemImage: "location")
                }
            }
            .modifier(StopSearch(text: $searchText, isCompact: horizontalSizeClass == .compact))
        } detail: {
            if stopManager.selectedStop == nil {
                EmptyView()
            } else {
                NavigationStack {
                    DepartureView(stop: stopManager.selectedStop ?? stops[0])
                }
            }
        }
        .navigationSplitViewStyle(.balanced)
        .onAppear {
            locationManager.requestLocation()
        }
        .onChange(of: scenePhase == .background) { _, isBackground in
            if !isBackground {
                locationManager.requestCurrentLocation()
            }
        }
        .onOpenURL { url in
            goToStop(url: url)
        }
    }

    func goToStop(url: URL) {
        if url.host() != "stop" && url.host() != "trip" {
            return
        }
        let stopID = Int(url.pathComponents[1])
        if stopID == nil {
            return
        }
        let stop = stops.first(where: {$0.stopID == stopID})
        stopManager.selectedStop = stop
    }

    var searchResults: [Stop] {
        stops = stops.sorted {
            $0.distance ?? 0 < $1.distance ?? 0
        }

        var newStops: [Stop] = []
        stops.forEach { stop in
            if favoriteStops.isFavorite(stopID: stop.stopID) {
                newStops.append(stop)
            }
        }
        stops.forEach { stop in
            if !favoriteStops.isFavorite(stopID: stop.stopID) {
                newStops.append(stop)
            }
        }
        stops = newStops

        if searchText.isEmpty {
            return stops
        } else {
            return stops.filter { $0.getFullName().lowercased().contains(searchText.lowercased()) }
        }
    }
}

private struct StopSearch: ViewModifier {
    @FocusState private var isFocused: Bool
    @Binding var text: String
    let isCompact: Bool

    func body(content: Content) -> some View {
        // The system's bottom search field ends up behind the tab bar here
        if #available(iOS 26, *), isCompact {
            content
                .scrollDismissesKeyboard(.immediately)
                .safeAreaBar(edge: .bottom) { field }
        } else {
            content.searchable(text: $text, placement: .navigationBarDrawer(displayMode: .always))
        }
    }

    @available(iOS 26, *)
    private var field: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .accessibilityHidden(true)
            TextField("Suchen", text: $text, prompt: Text("Suchen").foregroundStyle(Color.primary.opacity(0.6)))
                .focused($isFocused)
                .autocorrectionDisabled()
                .submitLabel(.search)
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Label("Suche löschen", systemImage: "xmark.circle.fill")
                        .labelStyle(.iconOnly)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.horizontal)
        .frame(minHeight: 48)
        .contentShape(.capsule)
        .onTapGesture { isFocused = true }
        .glassEffect(.regular.interactive())
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }
}

struct StopsView_Previews: PreviewProvider {
    static var previews: some View {
        StopsView().environmentObject(FavoriteStop()).environmentObject(LocationManager()).environmentObject(StopManager())
    }
}
