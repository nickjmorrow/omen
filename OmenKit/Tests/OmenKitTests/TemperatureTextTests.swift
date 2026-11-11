import Foundation
import Testing
@testable import OmenKit

@Test func formatsLocaleUnits() {
    let us = Locale(identifier: "en_US")
    #expect(TemperatureText.format(50, locale: us) == "50°")
    #expect(TemperatureText.format(50, locale: Locale(identifier: "de_DE")) == "10°")
    #expect(TemperatureText.format(48.6, locale: us) == "49°")
}

@Test func noNegativeZero() {
    #expect(TemperatureText.format(-0.4, locale: Locale(identifier: "en_US")) == "0°")
    #expect(TemperatureText.format(31.6, locale: Locale(identifier: "de_DE")) == "0°")
}
