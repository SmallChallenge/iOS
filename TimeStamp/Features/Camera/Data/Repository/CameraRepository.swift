import Foundation
import Combine
import AVFoundation
import UIKit

@MainActor
final class CameraRepository: CameraRepositoryProtocol, ObservableObject {
    private var hardwareManager: CameraHardwareManager
    private var cancellables = Set<AnyCancellable>()

    var session: AVCaptureSession {
        hardwareManager.session
    }

    var isAuthorized: Bool {
        hardwareManager.isAuthorized
    }

    var isFrontCamera: Bool {
        hardwareManager.isFrontCamera
    }

    var flashMode: FlashMode {
        hardwareManager.flashMode
    }

    var displayZoom: CGFloat {
        hardwareManager.displayZoom
    }

    var lensOptions: [CGFloat] {
        hardwareManager.lensOptions
    }

    var captureAspectRatio: CameraAspectRatio {
        get { hardwareManager.captureAspectRatio }
        set { hardwareManager.captureAspectRatio = newValue }
    }

    init(hardwareManager: CameraHardwareManager) {
        self.hardwareManager = hardwareManager

        hardwareManager.objectWillChange
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
    }

    func checkPermission() {
        hardwareManager.checkPermission()
    }

    func startSession(isFront: Bool) {
        hardwareManager.startSession(isFront: isFront)
    }

    func stopSession() {
        hardwareManager.stopSession()
    }

    func switchCamera() {
        hardwareManager.switchCamera()
    }

    func toggleFlash() {
        hardwareManager.toggleFlash()
    }

    func capturePhoto(completion: @escaping (UIImage?) -> Void) {
        hardwareManager.capturePhoto(completion: completion)
    }

    func setDisplayZoom(_ display: CGFloat, animated: Bool) {
        hardwareManager.setDisplayZoom(display, animated: animated)
    }
}
