import PhotosUI
import SwiftUI

// [REQ-7] Multiple views: scan screen (mode, plant part, photo source)
struct ScanView: View {
    /// Bundled photos for trying the app on the simulator, which has no camera.
    private static let samplePhotos: [(image: String, name: LocalizedStringResource)] = [
        ("tomato", "Tomato"), ("spinach", "Spinach"), ("broccoli", "Broccoli"), ("carrot", "Carrot"), ("banana", "Banana"),
    ]

    @Environment(AppContainer.self) private var container
    @Environment(AppRouter.self) private var router
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var model = ScanViewModel()
    @State private var showCamera = false
    @State private var libraryItem: PhotosPickerItem?

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    if let notice = container.scanNotice {
                        MockBanner(text: notice)
                    }
                    pickers(model: model)
                    sourceButtons
                    samples
                    if case .failed(let message) = model.phase {
                        failure(message)
                    }
                }
                .padding(Spacing.md)
            }
            .background(Color.agrixBackground)
            .accessibilityHidden(isCovered)
            .navigationTitle("Scan")
            .overlay {
                switch model.phase {
                case .previewing(let image): previewOverlay(image)
                case .identifying(let image): identifyingOverlay(image)
                case .idle, .failed: EmptyView()
                }
            }
            .navigationDestination(item: $model.draft) { draft in
                ResultView(draft: draft)
            }
            .fullScreenCover(isPresented: $showCamera) {
                // No preview here: the camera has its own Retake / Use Photo step.
                CameraPicker { model.identify($0, using: container) }
                    .ignoresSafeArea()
            }
            // Also runs each time the tab opens, so the banner is right before the first scan.
            .task(id: container.settings.useAgrixServer) { await container.refreshServerMode() }
            .onChange(of: router.requestedScanKind, initial: true) { _, kind in
                // "Check for disease" on a crop preselects the mode.
                guard let kind else { return }
                model.kind = kind
                model.organ = .leaf
                router.requestedScanKind = nil
            }
            .onChange(of: libraryItem) { _, item in
                guard let item else { return }
                Task { await loadFromLibrary(item) }
            }
        }
    }

    private func pickers(model: ScanViewModel) -> some View {
        @Bindable var model = model
        return VStack(alignment: .leading, spacing: Spacing.md) {
            Text("What do you want to check?")
                .font(.agrixHeadline)
            Picker("Scan type", selection: $model.kind) {
                ForEach(ScanKind.allCases, id: \.self) { Text($0.title) }
            }
            .pickerStyle(.segmented)

            Text("Which part of the plant is in the photo?")
                .font(.agrixHeadline)
            Picker("Plant part", selection: $model.organ) {
                ForEach(Organ.allCases) { Text($0.title) }
            }
            .pickerStyle(.segmented)
        }
    }

    private var sourceButtons: some View {
        VStack(spacing: Spacing.sm) {
            if CameraPicker.isAvailable {
                Button {
                    showCamera = true
                } label: {
                    Label("Take a photo", systemImage: "camera.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(Color.agrixButtonFill)
            } else {
                Text("The camera isn't available on this device. Choose a photo from your library or try a sample.")
                    .font(.agrixCallout)
                    .foregroundStyle(Color.agrixTextSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            PhotosPicker(selection: $libraryItem, matching: .images) {
                Label("Choose from library", systemImage: "photo.on.rectangle")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
        .font(.agrixHeadline)
        .controlSize(.large)
    }

    private var samples: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("Sample photos")
                .font(.agrixHeadline)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Spacing.sm) {
                    ForEach(Self.samplePhotos, id: \.image) { photo in
                        Button {
                            if let image = UIImage(named: photo.image) {
                                model.preview(image)
                            }
                        } label: {
                            Image(photo.image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 88, height: 88)
                                .clipShape(RoundedRectangle(cornerRadius: Radius.md))
                        }
                        .accessibilityLabel("Sample photo: \(String(localized: photo.name))")
                        .accessibilityHint("Shows the photo before identifying it")
                    }
                }
            }
        }
    }

    private func failure(_ message: String) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Label(message, systemImage: "exclamationmark.triangle.fill")
                .font(.agrixCallout)
                .foregroundStyle(Color.agrixError)
            Button("Try again") { model.retry(using: container) }
                .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Spacing.md)
        .background(Color.agrixSurface, in: RoundedRectangle(cornerRadius: Radius.md))
    }

    /// True while an overlay hides the form, so VoiceOver does not read what is underneath.
    private var isCovered: Bool {
        switch model.phase {
        case .previewing, .identifying: true
        case .idle, .failed: false
        }
    }

    private func previewOverlay(_ image: UIImage) -> some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                // The photo and the large text do not fit on one screen.
                ScrollView { previewContent(image) }
            } else {
                previewContent(image)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.agrixBackground)
    }

    private func previewContent(_ image: UIImage) -> some View {
        VStack(spacing: Spacing.md) {
            // The whole photo, uncropped: this is what gets analysed.
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .clipShape(RoundedRectangle(cornerRadius: Radius.lg))
                .frame(maxWidth: .infinity, maxHeight: dynamicTypeSize.isAccessibilitySize ? 300 : .infinity)
                .accessibilityLabel("Your photo")
            Text(model.kind == .plant
                 ? "Is the plant sharp and easy to see?"
                 : "Is the affected part sharp and easy to see?")
                .font(.agrixCallout)
                .foregroundStyle(Color.agrixTextSecondary)
                .multilineTextAlignment(.center)
            VStack(spacing: Spacing.sm) {
                Button {
                    model.identify(image, using: container)
                } label: {
                    Label(
                        model.kind == .plant ? "Identify the plant" : "Check for disease",
                        systemImage: model.kind == .plant ? "leaf" : "cross.case"
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(Color.agrixButtonFill)
                Button {
                    model.cancel()
                } label: {
                    Text("Choose another photo").frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
            .font(.agrixHeadline)
            .controlSize(.large)
        }
        .padding(Spacing.md)
    }

    private func identifyingOverlay(_ image: UIImage) -> some View {
        ZStack {
            Color.agrixBackground.ignoresSafeArea()
            VStack(spacing: Spacing.lg) {
                ZStack {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 140, height: 140)
                        .clipShape(Circle())
                        .opacity(0.35)
                        .accessibilityHidden(true)
                    ScanPulseView()
                        .frame(width: 260)
                }
                Text(model.kind == .plant ? "Identifying the plant…" : "Checking for diseases…")
                    .font(.agrixTitle3)
                    .foregroundStyle(Color.agrixTextPrimary)
                Button("Cancel", role: .cancel) { model.cancel() }
                    .buttonStyle(.bordered)
            }
            .padding(Spacing.lg)
        }
    }

    private func loadFromLibrary(_ item: PhotosPickerItem) async {
        defer { libraryItem = nil }
        if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) {
            model.preview(image)
        } else {
            model.fail(String(localized: "That photo could not be opened. Try another one."))
        }
    }
}
