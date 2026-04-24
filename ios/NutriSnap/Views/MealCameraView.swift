import SwiftUI
import AVFoundation
import PhotosUI
import UIKit

struct MealCameraView: View {
    var onCapture: (UIImage) -> Void
    var onDescribe: (String) -> Void
    var onCancel: () -> Void

    @State private var isDescribing = false
    @State private var describeText = ""
    @State private var photoItem: PhotosPickerItem?
    @FocusState private var descFocused: Bool

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            CameraPreviewProxy(onCapture: handleCapture)
                .ignoresSafeArea()

            VStack {
                topBar
                Spacer()
                if !isDescribing {
                    bottomBar
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)

            if isDescribing {
                describeOverlay
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .statusBarHidden()
        .onChange(of: photoItem) { _, newItem in
            guard let newItem else { return }
            Task {
                if let data = try? await newItem.loadTransferable(type: Data.self),
                   let img = UIImage(data: data) {
                    await MainActor.run { onCapture(img) }
                }
            }
        }
    }

    private var topBar: some View {
        HStack {
            circleIconButton(system: "xmark", action: onCancel)
            Spacer()
            HStack(spacing: 6) {
                Image("AppLogo")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 18, height: 18)
                    .clipShape(.rect(cornerRadius: 4))
                Text("NutriSnap")
                    .font(AppFont.body(14, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background(.black.opacity(0.45), in: .capsule)
            .overlay(Capsule().stroke(.white.opacity(0.12), lineWidth: 1))
            Spacer()
            PhotosPicker(selection: $photoItem, matching: .images) {
                Image(systemName: "photo.on.rectangle")
                    .font(AppFont.body(15, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 38, height: 38)
                    .background(.black.opacity(0.45), in: .circle)
                    .overlay(Circle().stroke(.white.opacity(0.12), lineWidth: 1))
            }
        }
    }

    private var bottomBar: some View {
        VStack(spacing: 18) {
            Button {
                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                withAnimation(.spring(response: 0.4, dampingFraction: 0.82)) {
                    isDescribing = true
                    descFocused = true
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "text.bubble.fill")
                        .font(AppFont.body(13, weight: .bold))
                    Text("Describe your meal")
                        .font(AppFont.body(14, weight: .semibold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 18).padding(.vertical, 12)
                .background(.black.opacity(0.55), in: .capsule)
                .overlay(Capsule().stroke(.white.opacity(0.18), lineWidth: 1))
            }

            HStack(spacing: 0) {
                Spacer()
                shutterButton
                Spacer()
            }
            .overlay(alignment: .trailing) {
                Text("Snap")
                    .font(AppFont.body(11, weight: .bold))
                    .foregroundStyle(.white.opacity(0.7))
                    .padding(.trailing, 4)
                    .opacity(0)
            }

            Text("Center your meal in frame")
                .font(AppFont.body(12, weight: .medium))
                .foregroundStyle(.white.opacity(0.7))
        }
    }

    @State private var shutterTrigger = false

    private var shutterButton: some View {
        Button {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            shutterTrigger.toggle()
            NotificationCenter.default.post(name: .mealCameraCapture, object: nil)
        } label: {
            ZStack {
                Circle().stroke(.white, lineWidth: 4).frame(width: 78, height: 78)
                Circle().fill(.white).frame(width: 64, height: 64)
            }
        }
    }

    private var describeOverlay: some View {
        VStack(spacing: 0) {
            Spacer()
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    HStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(Theme.whiteGradient)
                            Image(systemName: "text.bubble.fill")
                                .font(AppFont.body(14, weight: .bold))
                                .foregroundStyle(Theme.cream)
                        }
                        .frame(width: 34, height: 34)
                        .overlay(Circle().stroke(Color.white.opacity(0.18), lineWidth: 1))
                        .shadow(color: Color.black.opacity(0.18), radius: 8, y: 3)
                        Text("Describe your meal")
                            .font(AppFont.body(17, weight: .bold))
                            .foregroundStyle(Theme.ink)
                    }
                    Spacer()
                    Button {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                            isDescribing = false
                            descFocused = false
                            describeText = ""
                        }
                    } label: {
                        Image(systemName: "xmark")
                            .font(AppFont.body(13, weight: .bold))
                            .foregroundStyle(Theme.ink)
                            .frame(width: 32, height: 32)
                            .background(Theme.cardElevated, in: .circle)
                            .overlay(Circle().stroke(Theme.hairline, lineWidth: 1))
                    }
                }

                ZStack(alignment: .topLeading) {
                    if describeText.isEmpty {
                        Text("e.g. grilled chicken bowl with rice and avocado")
                            .font(AppFont.body(16))
                            .foregroundStyle(Theme.inkSoft.opacity(0.75))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                    }
                    TextEditor(text: $describeText)
                        .font(AppFont.body(16))
                        .foregroundStyle(Theme.ink)
                        .tint(Theme.ink)
                        .scrollContentBackground(.hidden)
                        .padding(10)
                        .frame(minHeight: 140)
                        .focused($descFocused)
                }
                .background(Color.white, in: .rect(cornerRadius: 18))
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(Theme.hairline, lineWidth: 1))

                Button {
                    let t = describeText.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !t.isEmpty else { return }
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    onDescribe(t)
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "sparkles")
                        Text("Log this meal")
                    }
                    .font(AppFont.body(16, weight: .semibold))
                    .foregroundStyle(Color.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(Theme.whiteGradient, in: .capsule)
                    .shadow(color: Color.black.opacity(0.18), radius: 14, y: 6)
                    .opacity(describeText.trimmingCharacters(in: .whitespaces).isEmpty ? 0.45 : 1)
                }
                .disabled(describeText.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding(20)
            .padding(.bottom, 10)
            .background(
                ZStack {
                    LinearGradient(
                        colors: [
                            Color(red: 0.96, green: 0.965, blue: 0.975),
                            Color(red: 0.90, green: 0.91, blue: 0.93),
                            Color(red: 0.85, green: 0.86, blue: 0.88)
                        ],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.55),
                            Color.white.opacity(0.0)
                        ],
                        startPoint: .top, endPoint: .center
                    )
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.35),
                            Color.white.opacity(0.0)
                        ],
                        startPoint: .leading, endPoint: .trailing
                    )
                    .blendMode(.plusLighter)
                }
            )
            .overlay(alignment: .top) {
                Capsule()
                    .fill(Theme.inkSoft.opacity(0.35))
                    .frame(width: 42, height: 5)
                    .padding(.top, 8)
            }
            .clipShape(.rect(topLeadingRadius: 28, topTrailingRadius: 28))
            .overlay(
                UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28)
                    .stroke(Theme.hairline, lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.25), radius: 24, y: -6)
        }
        .ignoresSafeArea(.container, edges: .bottom)
        .background(Color.black.opacity(0.35).ignoresSafeArea().onTapGesture {
            withAnimation { isDescribing = false; descFocused = false }
        })
    }

    private func circleIconButton(system: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: system)
                .font(AppFont.body(15, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 38, height: 38)
                .background(.black.opacity(0.45), in: .circle)
                .overlay(Circle().stroke(.white.opacity(0.12), lineWidth: 1))
        }
    }

    private func handleCapture(_ image: UIImage) {
        onCapture(image)
    }
}

extension Notification.Name {
    static let mealCameraCapture = Notification.Name("mealCameraCapture")
}

// MARK: - Camera preview with simulator proxy

struct CameraPreviewProxy: View {
    var onCapture: (UIImage) -> Void

    var body: some View {
        Group {
            #if targetEnvironment(simulator)
            CameraUnavailablePlaceholder()
            #else
            if AVCaptureDevice.default(for: .video) != nil {
                LiveCameraView(onCapture: onCapture)
            } else {
                CameraUnavailablePlaceholder()
            }
            #endif
        }
    }
}

struct CameraUnavailablePlaceholder: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.05, green: 0.05, blue: 0.08),
                         Color(red: 0.12, green: 0.12, blue: 0.16)],
                startPoint: .top, endPoint: .bottom
            )
            VStack(spacing: 14) {
                Image(systemName: "camera.fill")
                    .font(AppFont.body(40, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.5))
                Text("Camera Preview")
                    .font(AppFont.body(18, weight: .semibold))
                    .foregroundStyle(.white)
                Text("Install this app on your device\nvia the Rork App to use the camera.")
                    .font(AppFont.body(13))
                    .foregroundStyle(.white.opacity(0.6))
                    .multilineTextAlignment(.center)
            }
            .padding(.bottom, 120)
        }
    }
}

#if !targetEnvironment(simulator)
struct LiveCameraView: UIViewControllerRepresentable {
    var onCapture: (UIImage) -> Void

    func makeUIViewController(context: Context) -> LiveCameraViewController {
        let vc = LiveCameraViewController()
        vc.onCapture = onCapture
        return vc
    }
    func updateUIViewController(_ uiViewController: LiveCameraViewController, context: Context) {}
}

final class LiveCameraViewController: UIViewController {
    var onCapture: ((UIImage) -> Void)?
    private let session = AVCaptureSession()
    private let photoOutput = AVCapturePhotoOutput()
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var observer: NSObjectProtocol?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        configureSession()
        observer = NotificationCenter.default.addObserver(
            forName: .mealCameraCapture, object: nil, queue: .main
        ) { [weak self] _ in
            self?.capture()
        }
    }

    deinit {
        if let observer { NotificationCenter.default.removeObserver(observer) }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.bounds
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if !session.isRunning {
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                self?.session.startRunning()
            }
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if session.isRunning { session.stopRunning() }
    }

    private func configureSession() {
        session.sessionPreset = .photo
        guard let device = AVCaptureDevice.default(for: .video),
              let input = try? AVCaptureDeviceInput(device: device) else { return }
        if session.canAddInput(input) { session.addInput(input) }
        if session.canAddOutput(photoOutput) { session.addOutput(photoOutput) }
        let preview = AVCaptureVideoPreviewLayer(session: session)
        preview.videoGravity = .resizeAspectFill
        preview.frame = view.bounds
        view.layer.addSublayer(preview)
        self.previewLayer = preview
    }

    private func capture() {
        let settings = AVCapturePhotoSettings()
        photoOutput.capturePhoto(with: settings, delegate: self)
    }
}

extension LiveCameraViewController: AVCapturePhotoCaptureDelegate {
    nonisolated func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard let data = photo.fileDataRepresentation(), let image = UIImage(data: data) else { return }
        Task { @MainActor in
            self.onCapture?(image)
        }
    }
}
#endif
