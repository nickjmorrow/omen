import OmenKit
import SharedUI
import SwiftUI
import WidgetKit

struct OmenEntry: TimelineEntry {
    enum Content {
        case forecast(Forecast, stale: Bool)
        case message(String)
    }

    let date: Date
    let content: Content

    /// The forecast sliced for this entry's moment, with an age line if it's old.
    static func showing(_ forecast: Forecast, at date: Date) -> OmenEntry? {
        guard let sliced = forecast.asOf(date) else { return nil }
        return OmenEntry(date: date, content: .forecast(sliced, stale: sliced.isStale(at: date)))
    }
}

struct Provider: TimelineProvider {
    func placeholder(in _: Context) -> OmenEntry {
        OmenEntry(date: .now, content: .forecast(.sample, stale: false))
    }

    func getSnapshot(in context: Context, completion: @escaping (OmenEntry) -> Void) {
        if context.isPreview, SharedStore.shared.loadForecast() == nil {
            completion(placeholder(in: context))
            return
        }
        nonisolated(unsafe) let completion = completion
        let fallback = placeholder(in: context)
        Task { completion(await entries().first ?? fallback) }
    }

    func getTimeline(in _: Context, completion: @escaping (Timeline<OmenEntry>) -> Void) {
        // WidgetKit's completion handlers aren't marked Sendable; it's called exactly once.
        nonisolated(unsafe) let completion = completion
        Task {
            completion(Timeline(entries: await entries(), policy: .after(.now.addingTimeInterval(30 * 60))))
        }
    }

    /// An entry for now, plus one at midnight so "today" rolls over even if the next reload is late.
    private func entries() async -> [OmenEntry] {
        let store = SharedStore.shared
        guard let location = store.loadLocation() else {
            return [OmenEntry(date: .now, content: .message("Open Omen once to set your location."))]
        }
        let cached = store.loadForecast()
        var forecast = cached
        if cached.map({ Date.now.timeIntervalSince($0.fetchedAt) > 15 * 60 }) ?? true,
           let fresh = try? await OmenWeather.fetch(location) {
            store.save(fresh)
            forecast = fresh
        }
        let now = Date.now
        let midnight = Calendar.current.startOfDay(for: now.addingTimeInterval(24 * 3600))
        let entries = [now, midnight].compactMap { date in forecast.flatMap { OmenEntry.showing($0, at: date) } }
        return entries.isEmpty ? [OmenEntry(date: now, content: .message("Couldn't fetch weather."))] : entries
    }
}

struct OmenWidgetView: View {
    let entry: OmenEntry

    var body: some View {
        // Full bleed (content margins are off), so the plate's frame can sit 7 pt from the edge.
        Group {
            switch entry.content {
            case .forecast(let forecast, let stale): MediumWidgetView(forecast: forecast, showsAge: stale, now: entry.date)
            case .message(let message): WidgetMessageView(message)
            }
        }
        .plateFrame()
    }
}

@main
struct OmenWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "OmenWidget", provider: Provider()) { entry in
            OmenWidgetView(entry: entry)
                // Only the environment: `.sharedTheme` would paint the screen ground over the plate.
                .environment(\.sharedTheme, .omen)
                .containerBackground(Palette.ink, for: .widget)
        }
        .configurationDisplayName("Omen")
        .description("Now, today and the week ahead.")
        .supportedFamilies([.systemMedium])
        .contentMarginsDisabled()
    }
}
