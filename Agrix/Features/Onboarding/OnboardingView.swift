import SwiftUI

// [REQ-7] Multiple views: three-page onboarding shown on first launch
struct OnboardingView: View {
    @Environment(SettingsStore.self) private var settings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var page = 0

    private let pages = [
        OnboardingPage(
            symbol: "leaf.fill", title: "Identify plants",
            text: "Photograph a leaf, flower or fruit and Agrix tells you which plant it is, with a confidence score."
        ),
        OnboardingPage(
            symbol: "cross.case.fill", title: "Detect diseases",
            text: "Catch late blight, early blight and other diseases early, with treatment and prevention tips."
        ),
        OnboardingPage(
            symbol: "bell.badge.fill", title: "Get reminders",
            text: "Follow-up checks after a disease, a daily watering reminder and a fungal-risk forecast from the weather."
        ),
    ]

    init() {
        // The default white dot is invisible on the cream background.
        UIPageControl.appearance().currentPageIndicatorTintColor = UIColor(Color.agrixPrimary)
        UIPageControl.appearance().pageIndicatorTintColor = UIColor(Color.agrixTextMuted).withAlphaComponent(0.5)
    }

    private var isLastPage: Bool { page == pages.count - 1 }

    var body: some View {
        VStack(spacing: Spacing.lg) {
            HStack {
                Image("Logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 40, height: 40)
                    .accessibilityHidden(true)
                Text("Agrix")
                    .font(.agrixTitle3)
                    .foregroundStyle(Color.agrixPrimary)
                Spacer()
                if !isLastPage {
                    Button("Skip") { finish() }
                        .font(.agrixLabel)
                        .accessibilityHint("Skips the introduction")
                }
            }

            TabView(selection: $page) {
                ForEach(pages.indices, id: \.self) { index in
                    pages[index].tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .never))

            Button {
                if isLastPage {
                    finish()
                } else {
                    withAnimation(reduceMotion ? nil : .default) { page += 1 }
                }
            } label: {
                Text(isLastPage ? "Get started" : "Next")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(Color.agrixButtonFill)
            .controlSize(.large)
            .font(.agrixHeadline)
        }
        .padding(Spacing.lg)
        .background(Color.agrixBackground)
    }

    private func finish() {
        settings.hasCompletedOnboarding = true
    }
}

private struct OnboardingPage: View {
    let symbol: String
    let title: LocalizedStringKey
    let text: LocalizedStringKey

    var body: some View {
        VStack(spacing: Spacing.lg) {
            Image(systemName: symbol)
                .font(.system(size: 64))
                .foregroundStyle(Color.agrixAccent)
                .frame(width: 160, height: 160)
                .background(Color.agrixSurfaceAlt, in: Circle())
                .accessibilityHidden(true)
            Text(title)
                .font(.agrixTitle)
                .foregroundStyle(Color.agrixTextPrimary)
                .accessibilityAddTraits(.isHeader)
            Text(text)
                .font(.agrixBody)
                .foregroundStyle(Color.agrixTextSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, Spacing.md)
        .padding(.bottom, Spacing.xl * 2)  // room for the page dots
        .accessibilityElement(children: .combine)
    }
}
