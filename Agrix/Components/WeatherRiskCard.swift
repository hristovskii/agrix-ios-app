import SwiftUI

/// Current weather plus the fungal-disease risk it implies.
struct WeatherRiskCard: View {
    let weather: CurrentWeather
    let placeName: String

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text(placeName)
                        .font(.agrixCallout)
                        .foregroundStyle(.white.opacity(0.85))
                    Text(weather.temperatureC, format: .number.precision(.fractionLength(0)))
                        .font(.agrixDisplay)
                        .foregroundStyle(.white)
                    + Text("°C")
                        .font(.agrixTitle3)
                        .foregroundStyle(.white)
                    Text(weather.condition.label)
                        .font(.agrixHeadline)
                        .foregroundStyle(.white)
                }
                Spacer()
                Image(systemName: weather.condition.symbolName)
                    .symbolRenderingMode(.hierarchical)
                    .font(.system(size: 44))
                    .foregroundStyle(.white)
                    .accessibilityHidden(true)
            }
            HStack(spacing: Spacing.md) {
                metric("humidity", "\(Int(weather.humidity))%")
                metric("wind", "\(Int(weather.windKmh.rounded())) km/h")
                metric("cloud.rain", "\(weather.precipitationMM.formatted(.number.precision(.fractionLength(1)))) mm")
            }
            riskSection
        }
        .padding(Spacing.md)
        .background(
            LinearGradient(colors: [.agrixPrimary, .agrixPrimaryVariant], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: Radius.lg)
        )
        .accessibilityElement(children: .combine)
    }

    private func metric(_ symbol: String, _ value: String) -> some View {
        Label(value, systemImage: symbol)
            .font(.agrixCallout)
            .foregroundStyle(.white)
    }

    private var riskSection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            HStack(spacing: Spacing.sm) {
                Text("Fungal disease risk")
                    .font(.agrixHeadline)
                    .foregroundStyle(Color.agrixTextPrimary)
                Spacer()
                // The level is written out, so the badge colour is never the only signal.
                Text(weather.fungalRisk.title)
                    .font(.agrixLabel)
                    .foregroundStyle(.white)
                    .padding(.horizontal, Spacing.sm)
                    .padding(.vertical, Spacing.xs)
                    .background(riskColor, in: Capsule())
            }
            Text(weather.fungalRisk.advice)
                .font(.agrixCallout)
                .foregroundStyle(Color.agrixTextPrimary)
            Text("Simple estimate from humidity and temperature, not agronomic advice.")
                .font(.agrixCaption)
                .foregroundStyle(Color.agrixTextSecondary)
        }
        .padding(Spacing.md)
        .background(Color.agrixSurface, in: RoundedRectangle(cornerRadius: Radius.md))
    }

    private var riskColor: Color {
        switch weather.fungalRisk {
        case .high: .agrixError
        case .medium: Color(hex: 0xA15C00)
        case .low: .agrixAccent
        }
    }
}
