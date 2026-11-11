import Foundation

public struct SavedLocation: Codable, Equatable, Sendable {
    public let latitude: Double
    public let longitude: Double

    public init(latitude: Double, longitude: Double) {
        self.latitude = latitude
        self.longitude = longitude
    }
}

/// The last location and forecast, shared between the app and the widget through the App Group.
public struct SharedStore: @unchecked Sendable {
    public static let appGroup = "group.com.nicholasmorrow.omen"
    public static var shared: SharedStore {
        SharedStore(defaults: UserDefaults(suiteName: appGroup) ?? .standard)
    }

    private let defaults: UserDefaults

    public init(defaults: UserDefaults) {
        self.defaults = defaults
    }

    public func save(_ forecast: Forecast) { write(forecast, key: "forecast") }
    public func loadForecast() -> Forecast? { read(key: "forecast") }
    public func save(_ location: SavedLocation) { write(location, key: "location") }
    public func loadLocation() -> SavedLocation? { read(key: "location") }

    private func write(_ value: some Encodable, key: String) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        if let data = try? encoder.encode(value) { defaults.set(data, forKey: key) }
    }

    private func read<T: Decodable>(key: String) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode(T.self, from: data)
    }
}
