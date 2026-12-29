import OmenKit
import SharedUI
import SwiftUI
import WeatherKit

struct ContentView: View {
    let model: AppModel
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL
    @State private var attribution: WeatherAttribution?
    @ScaledMetric(relativeTo: .caption) private var logoHeight = 12

    var body: some View {
        VStack(alignment: .leading, spacing: Space.xl) {
            if let forecast = model.forecast?.asOf(.now) ?? model.forecast {
                MediumWidgetView(forecast: forecast)
                    // The size of the real medium widget on a 6.1" iPhone, so this previews it exactly.
                    .frame(width: PlateGrid.design.width, height: PlateGrid.design.height)
                    .plateFrame()
                    .background(Palette.ink, in: .rect(cornerRadius: Radius.widget, style: .continuous))
                HourlyRow(hours: Array(forecast.hourly.prefix(12)))
                statusLine(updated: forecast.fetchedAt)
                problem
            } else if model.status == .loading {
                WidgetMessageView("Reading the sky…")
                    .frame(height: 170)
            } else {
                noForecast
            }
            Spacer(minLength: 0)
            RowGroup {
                SeasonIconsRow(appGroup: SharedStore.appGroup)
            }
            attributionView
        }
        .padding(Space.l)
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

    /// What went wrong while an older forecast is still on screen.
    @ViewBuilder private var problem: some View {
        if model.status == .denied {
            Text(Self.locationMessage)
                .textRole(.secondary)
                .foregroundStyle(ThemeColor.dim)
            settingsButton.buttonStyle(.secondary)
        }
        if case .failed(let message) = model.status {
            Text(message)
                .textRole(.secondary)
                .foregroundStyle(ThemeColor.dim)
        }
    }

    /// The whole screen when there is no forecast to show.
    @ViewBuilder private var noForecast: some View {
        if model.status == .denied {
            EmptyState("Couldn't fetch weather", systemImage: "location.slash", message: Self.locationMessage) {
                settingsButton.buttonStyle(.primary(compact: true))
            }
        } else {
            let message: String? = if case .failed(let message) = model.status { message } else { nil }
            EmptyState("Couldn't fetch weather", systemImage: "cloud.slash", message: message) {
                Button("Try again") { Task { await model.refresh() } }
                    .buttonStyle(.primary(compact: true))
            }
        }
    }

    private static let locationMessage = "Omen needs your location to know which sky to read."

    private var settingsButton: some View {
        Button("Open Settings") {
            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
        }
    }

    private func statusLine(updated: Date) -> some View {
        HStack {
            Text("Updated \(Self.age(of: updated))")
                .foregroundStyle(ThemeColor.dim)
            Spacer()
            Button {
                Task { await model.refresh() }
            } label: {
                Image(systemName: "arrow.clockwise")
                    .frame(width: Target.minimum, height: Target.minimum)
                    .contentShape(.rect)
            }
            .accessibilityLabel("Refresh")
            .disabled(model.status == .loading)
        }
        .textRole(.footnote)
    }

    @ViewBuilder private var attributionView: some View {
        if let attribution {
            HStack(spacing: Space.m) {
                AsyncImage(url: attribution.combinedMarkDarkURL) { image in
                    image.resizable().scaledToFit()
                } placeholder: {
                    EmptyView()
                }
                .frame(height: logoHeight)
                .accessibilityLabel("Apple Weather")
                Link("Legal", destination: attribution.legalPageURL)
                    .frame(minHeight: Target.minimum)
                    .contentShape(.rect)
            }
            .textRole(.caption)
            .foregroundStyle(ThemeColor.dim)
        }
    }
}

private struct HourlyRow: View {
    let hours: [HourForecast]
    @ScaledMetric(relativeTo: .body) private var glyphSize = 28

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Space.xl) {
                ForEach(hours, id: \.date) { hour in
                    VStack(spacing: Space.s) {
                        Text(hour.date.formatted(.dateTime.hour()))
                            .textRole(.footnote)
                            .foregroundStyle(ThemeColor.dim)
                        WeatherGlyphView(symbolName: hour.symbolName, tone: hour.tone)
                            .frame(width: glyphSize, height: glyphSize)
                            .accessibilityHidden(true)
                        Text(TemperatureText.format(hour.temperature))
                            .textRole(.figure)
                            .foregroundStyle(ThemeColor.text)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }
}
