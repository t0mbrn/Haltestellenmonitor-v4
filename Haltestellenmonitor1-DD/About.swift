//
//  Contact.swift
//  Haltestellenmonitor1-DD
//
//  Created by Peter Lohse on 14.05.23.
//

import SwiftUI
import HaltestellenmonitorKit

struct About: View {
    @EnvironmentObject var locationManager: LocationManager
    @State private var updateDate = stopsUpdateDate
    @State private var isUpdating = false
    @State private var showUpdateError = false
    #if DEBUG
    @State private var showWelcome = false
    #endif

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("App-Information")) {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("\(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unbekannt") (\(Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "Unbekannt"))")
                    }.accessibilityElement(children: .combine)
                }

                Section(header: Text("Haltestellen")) {
                    LabeledContent("Zuletzt aktualisiert") {
                        if let updateDate {
                            Text(updateDate, format: .dateTime.day().month().year().hour().minute())
                        } else {
                            Text("Noch nie")
                        }
                    }
                    Button {
                        Task { await updateStopList() }
                    } label: {
                        HStack {
                            Text("Jetzt aktualisieren")
                            Spacer()
                            if isUpdating {
                                ProgressView()
                            }
                        }
                    }
                    .disabled(isUpdating)
                }

                Section(header: Text("Kontakt")) {
                    Link(destination: URL(string: "mailto:info@hanashi.dev?subject=Haltestellenmonitor%20Dresden%20Feedback")!) {
                        Text(verbatim: "📧 info@hanashi.dev")
                            .accessibilityHint("Email an den App-Entwickler schicken")
                    }
                    Link(destination: URL(string: "https://hanashi.dev")!) {
                        Text(verbatim: "🌍 Homepage")
                    }
                    Link(destination: URL(string: "https://github.com/HanashiDev/Haltestellenmonitor-v3")!) {
                        HStack {
                            Image("GitHubIcon")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 20, height: 20)
                                .offset(x: 1)
                            Text(verbatim: "GitHub")
                                .offset(x: -1)

                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityHint("GitHub Repository mit Quellcode zur App aufrufen")
                    }
                }

                #if DEBUG
                Section(header: Text(verbatim: "Debug")) {
                    Button {
                        showWelcome = true
                    } label: {
                        Text(verbatim: "Willkommensbildschirm zeigen")
                    }
                }
                .fullScreenCover(isPresented: $showWelcome) {
                    WelcomeView(isStarted: false) {
                        Color.clear.onAppear { showWelcome = false }
                    }
                }
                #endif
            }
            .navigationTitle("Über")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                updateDate = stopsUpdateDate
            }
            .alert("Die Haltestellen konnten nicht aktualisiert werden.", isPresented: $showUpdateError) {}
        }
    }

    private func updateStopList() async {
        isUpdating = true
        defer { isUpdating = false }
        do {
            try await updateStops()
            updateDate = stopsUpdateDate
            locationManager.requestCurrentLocation() // sets the distances of new stops
        } catch {
            showUpdateError = true
        }
    }
}

struct Contact_Previews: PreviewProvider {
    static var previews: some View {
        About().environmentObject(LocationManager())
    }
}
