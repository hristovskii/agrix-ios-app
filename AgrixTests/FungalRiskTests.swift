import Testing
@testable import Agrix

struct FungalRiskTests {
    @Test(arguments: [
        (20.0, 90.0, FungalRisk.high),
        (15.0, 85.0, FungalRisk.high),
        (25.0, 85.0, FungalRisk.high),
        (26.0, 90.0, FungalRisk.medium),
        (10.0, 95.0, FungalRisk.medium),
        (20.0, 70.0, FungalRisk.medium),
        (20.0, 69.9, FungalRisk.low),
        (30.0, 40.0, FungalRisk.low),
    ])
    func assess(temperature: Double, humidity: Double, expected: FungalRisk) {
        #expect(FungalRisk.assess(temperatureC: temperature, humidity: humidity) == expected)
    }
}
