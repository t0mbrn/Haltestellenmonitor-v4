import Foundation

private let stopsURL = URL(string: "https://www.vvo-online.de/open_data/VVO_STOPS.JSON")!

// in the app group, so the widget uses the same list
private let downloadedStopsFile = FileManager.default
    .containerURL(forSecurityApplicationGroupIdentifier: "group.eu.hanashi.Haltestellenmonitor")?
    .appendingPathComponent("stops.json")

public var stopsUpdateDate: Date? {
    guard let path = downloadedStopsFile?.path else { return nil }
    return try? FileManager.default.attributesOfItem(atPath: path)[.modificationDate] as? Date
}

public var stopsAreOutdated: Bool {
    guard let date = stopsUpdateDate else { return true }
    return Date.now.timeIntervalSince(date) > 30 * 24 * 60 * 60
}

public func updateStops() async throws {
    guard let file = downloadedStopsFile else { throw CocoaError(.fileNoSuchFile) }
    let request = URLRequest(url: stopsURL, cachePolicy: .reloadIgnoringLocalCacheData)
    let (data, response) = try await URLSession.shared.data(for: request)
    guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }

    let newStops = try decodeVVOStops(data)
    guard newStops.count > 1000 else { throw URLError(.cannotParseResponse) }
    try JSONEncoder().encode(newStops).write(to: file, options: .atomic)
    await MainActor.run { stops = mergeStops(newStops, into: stops) }
}

func loadStops() -> [Stop] {
    let bundled: [Stop] = load("stops.json", bundle: .module)
    guard let file = downloadedStopsFile,
          let data = try? Data(contentsOf: file),
          let downloaded = try? JSONDecoder().decode([Stop].self, from: data) else { return bundled }
    return mergeStops(downloaded, into: bundled)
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

/// Stops missing from `newStops` are kept: the VVO also leaves out stops that are only closed for a while.
public func mergeStops(_ newStops: [Stop], into oldStops: [Stop]) -> [Stop] {
    var newByID = Dictionary(newStops.map { ($0.stopID, $0) }, uniquingKeysWith: { first, _ in first })
    let updated = oldStops.map { old in
        guard let new = newByID.removeValue(forKey: old.stopID) else { return old }
        var stop = old
        stop.gid = new.gid
        stop.name = new.name
        stop.place = new.place
        stop.x = new.x
        stop.y = new.y
        return stop
    }
    return updated + newByID.values
}
