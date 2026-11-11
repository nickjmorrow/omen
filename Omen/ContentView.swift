import OmenKit
import SwiftUI
import WeatherKit

struct ContentView: View {
    let model: AppModel
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL
    @State private var attribution: WeatherAttribution?

    var body: some View {
        ZStack {
            Palette.background.color.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 24) {
                if let forecast = model.forecast?.asOf(.now) ?? model.forecast {
                    MediumWidgetView(forecast: forecast)
                        // The size of the real medium widget on a 6.1" iPhone, so this previews it exactly.
                        .padding(16)
                        .frame(width: 338, height: 158)
                        .background(Palette.track.color.opacity(0.35), in: .rect(cornerRadius: 22))
                    HourlyRow(hours: Array(forecast.hourly.prefix(12)))
                    statusLine(updated: forecast.fetchedAt)
                } else {
                    WidgetMessageView(model.status == .loading ? "Reading the sky…" : "Couldn't fetch weather.")
                        .frame(height: 170)
                    statusLine(updated: nil)
                }
                if model.status == .denied {
                    Text("Omen needs your location to know which sky to read.")
                        .font(.system(size: 14))
                        .foregroundStyle(Palette.text.color)
                    Button("Open Settings") {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    }
                    .foregroundStyle(Palette.aqua.color)
                }
                if case .failed(let message) = model.status {
                    Text(message)
                        .font(.system(size: 13))
                        .foregroundStyle(Palette.quiet.color)
                }
                Spacer()
                attributionView
            }
            .padding(20)
        }
        .preferredColorScheme(.dark)
        .task(id: scenePhase) {
            if scenePhase == .active { await model.refresh() }
        }
        .task {
            attribution = try? await WeatherService.shared.attribution
        }
    }

    /// "8:41 PM" today, "Monday 8:41 PM" otherwise, so an old cache doesn't pass for fresh.
    private static func age(of date: Date) -> String {
        Calendar.current.isDateInToday(date)
            ? date.formatted(date: .omitted, time: .shortened)
            : date.formatted(.dateTime.weekday(.wide).hour().minute())
    }

    private func statusLine(updated: Date?) -> some View {
        HStack {
            if let updated {
                Text("Updated \(Self.age(of: updated))")
            }
            Spacer()
            Button {
                Task { await model.refresh() }
            } label: {
                Image(systemName: "arrow.clockwise")
            }
            .disabled(model.status == .loading)
        }
        .font(.system(size: 13))
        .foregroundStyle(Palette.quiet.color)
    }

    @ViewBuilder private var attributionView: some View {
        if let attribution {
            HStack(spacing: 12) {
                AsyncImage(url: attribution.combinedMarkDarkURL) { image in
                    image.resizable().scaledToFit()
                } placeholder: {
                    EmptyView()
                }
                .frame(height: 12)
                Link("Legal", destination: attribution.legalPageURL)
            }
            .font(.system(size: 11))
            .foregroundStyle(Palette.quiet.color)
        }
    }
}

private struct HourlyRow: View {
    let hours: [HourForecast]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 22) {
                ForEach(hours, id: \.date) { hour in
                    VStack(spacing: 8) {
                        Text(hour.date.formatted(.dateTime.hour()))
                            .foregroundStyle(Palette.quiet.color)
                        WeatherGlyphView(symbolName: hour.symbolName, tone: hour.tone)
                            .frame(width: 28, height: 28)
                        Text(TemperatureText.format(hour.temperature))
                            .foregroundStyle(Palette.text.color)
                    }
                    .font(.system(size: 13))
                }
            }
        }
    }
}
