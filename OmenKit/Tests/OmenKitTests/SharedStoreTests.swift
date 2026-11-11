import Foundation
import Testing
@testable import OmenKit

private func freshDefaults() -> UserDefaults {
    UserDefaults(suiteName: UUID().uuidString)!
}

@Test func storeRoundTrip() {
    let store = SharedStore(defaults: freshDefaults())
    let today = DayForecast(date: Date(timeIntervalSince1970: 1_800_000_000), low: 41, high: 54, symbolName: "cloud.rain", tone: .cold)
    let forecast = Forecast(
        fetchedAt: Date(timeIntervalSince1970: 1_800_000_000), current: 48, conditionText: "Showers",
        symbolName: "cloud.rain", tone: .cold, days: [today], hourly: []
    )
    let location = SavedLocation(latitude: 37.33, longitude: -122.01)
    store.save(forecast)
    store.save(location)
    #expect(store.loadForecast() == forecast)
    #expect(store.loadLocation() == location)
}

@Test func storeCorruptIsNil() {
    let defaults = freshDefaults()
    defaults.set(Data("junk".utf8), forKey: "forecast")
    #expect(SharedStore(defaults: defaults).loadForecast() == nil)
}
