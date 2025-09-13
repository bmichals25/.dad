import SwiftUI
import AVFoundation
import UIKit

struct CameraView: View {
    @State private var authorizationStatus = AVCaptureDevice.authorizationStatus(for: .video)

    var body: some View {
        Group {
            switch authorizationStatus {
            case .authorized:
                CameraPreviewView()
                    .ignoresSafeArea()
            case .notDetermined:
                ProgressView("Requesting camera access...")
                    .onAppear { requestPermission() }
            case .denied, .restricted:
                VStack(spacing: 16) {
                    Text("Camera access is required")
                        .font(.title2)
                    Text("Please enable camera access in Settings to use the camera.")
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                        .padding(.horizontal)

                    Button("Open Settings") {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
            @unknown default:
                EmptyView()
            }
        }
        .navigationTitle("Camera")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: authorizationStatus) { _ in }
    }

    private func requestPermission() {
        AVCaptureDevice.requestAccess(for: .video) { _ in
            DispatchQueue.main.async {
                self.authorizationStatus = AVCaptureDevice.authorizationStatus(for: .video)
            }
        }
    }
}

// MARK: - Camera preview (UIViewRepresentable)

private struct CameraPreviewView: UIViewRepresentable {
    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        context.coordinator.setup(in: view)
        return view
    }

    func updateUIView(_ uiView: PreviewView, context: Context) {
        // nothing
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    class Coordinator {
        let session = AVCaptureSession()

        func setup(in previewView: PreviewView) {
            session.beginConfiguration()
            session.sessionPreset = .high

            // find front camera
            guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front) else {
                session.commitConfiguration()
                return
            }

            do {
                let input = try AVCaptureDeviceInput(device: device)
                if session.canAddInput(input) {
                    session.addInput(input)
                }
            } catch {
                print("Camera input error:", error)
                session.commitConfiguration()
                return
            }

            session.commitConfiguration()

            DispatchQueue.global(qos: .userInitiated).async {
                self.session.startRunning()
                DispatchQueue.main.async {
                    previewView.previewLayer.videoGravity = .resizeAspectFill
                    previewView.previewLayer.session = self.session
                }
            }
        }

        deinit {
            session.stopRunning()
        }
    }
}

// UIView that uses AVCaptureVideoPreviewLayer as its backing layer
private class PreviewView: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }

    var previewLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }

    override func layoutSubviews() {
        super.layoutSubviews()
        previewLayer.frame = bounds
    }
}
