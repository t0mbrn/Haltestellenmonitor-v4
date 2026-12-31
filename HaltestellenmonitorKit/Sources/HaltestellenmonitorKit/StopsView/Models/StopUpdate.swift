import Foundation
import WidgetKit

private let stopsURL = URL(string: "https://www.vvo-online.de/open_data/VVO_STOPS.JSON")!

// in the app group, so the widget uses the same list; the watch app has no group
private let stopsFile = (FileManager.default
    .containerURL(forSecurityApplicationGroupIdentifier: "group.eu.hanashi.Haltestellenmonitor") ?? .documentsDirectory)
    .appendingPathComponent("stops.json")

public var stopsUpdateDate: Date? {
    try? FileManager.default.attributesOfItem(atPath: stopsFile.path)[.modificationDate] as? Date
}

public var stopsAreOutdated: Bool {
    guard let date = stopsUpdateDate else { return true }
    return Date.now.timeIntervalSince(date) > 30 * 24 * 60 * 60
}

public func updateStops() async throws {
    let request = URLRequest(url: stopsURL, cachePolicy: .reloadIgnoringLocalCacheData)
    let (data, response) = try await URLSession.shared.data(for: request)
    guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }

    let newStops = try decodeVVOStops(data)
    guard newStops.count > 1000 else { throw URLError(.cannotParseResponse) }
    try JSONEncoder().encode(newStops).write(to: stopsFile, options: .atomic)
    await MainActor.run { stops = newStops }
    WidgetCenter.shared.reloadAllTimelines()
}

func loadStops() -> [Stop] {
    guard let data = try? Data(contentsOf: stopsFile) else { return [] }
    return (try? JSONDecoder().decode([Stop].self, from: data)) ?? []
}

public func decodeVVOStops(_ data: Data) throws -> [Stop] {
    struct VVOStop: Decodable {
        let id, gid, name, place, x, y: String
    }
    return try JSONDecoder().decode([VVOStop].self, from: data).compactMap { stop in
        guard let stopID = Int(stop.id), Double(stop.x) != nil, Double(stop.y) != nil else { return nil }
        return Stop(stopID: stopID, gid: stop.gid, name: stop.name, place: stop.place, x: stop.x, y: stop.y)
    }
}
