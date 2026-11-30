import CoreLocation
import Observation
import OmenKit
import WidgetKit

@Observable @MainActor
final class AppModel {
    enum Status: Equatable {
        case loading, ready, denied, failed(String)
    }

    private(set) var forecast: Forecast?
    private(set) var status: Status = .loading
    private let sample: Forecast?
    private let store = SharedStore.shared

    init(arguments: [String]) {
        if arguments.contains("-sampleShort") {
            sample = .sampleShort
        } else if arguments.contains("-sample") {
            sample = .sample
        } else {
            sample = nil
        }
        forecast = sample ?? store.loadForecast()
    }

    func refresh() async {
        if let sample {
            forecast = sample
            status = .ready
            return
        }
        status = .loading
        let location: SavedLocation
        do {
            location = try await Self.currentLocation()
            store.save(location)
            // The widget may be waiting on a location; let it try even if our fetch fails.
            WidgetCenter.shared.reloadAllTimelines()
        } catch LocationError.denied {
            status = .denied
            return
        } catch {
            guard let saved = store.loadLocation() else {
                status = .failed("Couldn't find your location.")
                return
            }
            location = saved
        }
        do {
            let fresh = try await OmenWeather.fetch(location)
            store.save(fresh)
            forecast = fresh
            status = .ready
            WidgetCenter.shared.reloadAllTimelines()
        } catch {
            status = .failed("Couldn't fetch weather. \(error.localizedDescription)")
        }
    }

    private enum LocationError: Error {
        case denied, timedOut
    }

    /// One location fix, asking for "while using" permission the first time.
    private static func currentLocation() async throws -> SavedLocation {
        let session = CLServiceSession(authorization: .whenInUse)
        let location = try await withThrowingTaskGroup(of: SavedLocation.self) { group in
            group.addTask {
                for try await update in CLLocationUpdate.liveUpdates() {
                    if update.authorizationDenied || update.authorizationDeniedGlobally {
                        throw LocationError.denied
                    }
                    if let location = update.location {
                        return SavedLocation(
                            latitude: location.coordinate.latitude,
                            longitude: location.coordinate.longitude
                        )
                    }
                }
                throw LocationError.timedOut
            }
            group.addTask {
                try await Task.sleep(for: .seconds(15))
                throw LocationError.timedOut
            }
            defer { group.cancelAll() }
            guard let first = try await group.next() else { throw LocationError.timedOut }
            return first
        }
        withExtendedLifetime(session) {}
        return location
    }
}
