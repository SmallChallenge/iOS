import Foundation
import Combine
import AVFoundation
import UIKit

@MainActor
final class CameraUseCase: CameraUseCaseProtocol, ObservableObject {
    private var repository: CameraRepository
    private var photoLibraryRepository: PhotoLibraryRepository?
    private var cancellables = Set<AnyCancellable>()

    var session: AVCaptureSession {
        repository.session
    }

    var isAuthorized: Bool {
        repository.isAuthorized
    }

    var isFrontCamera: Bool {
        repository.isFrontCamera
    }

    var flashMode: FlashMode {
        repository.flashMode
    }

    var displayZoom: CGFloat {
        repository.displayZoom
    }

    var lensOptions: [CGFloat] {
        repository.lensOptions
    }

    var captureAspectRatio: CameraAspectRatio {
        get { repository.captureAspectRatio }
        set { repository.captureAspectRatio = newValue }
    }

    init(repository: CameraRepository, photoLibraryRepository: PhotoLibraryRepository? = nil) {
        self.repository = repository
        self.photoLibraryRepository = photoLibraryRepository

        repository.objectWillChange
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
    }

    func checkPermission() {
        repository.checkPermission()
    }

    func startSession(isFront: Bool) {
        repository.startSession(isFront: isFront)
    }

    func stopSession() {
        repository.stopSession()
    }

    func switchCamera() {
        repository.switchCamera()
    }

    func toggleFlash() {
        repository.toggleFlash()
    }

    func capturePhoto(completion: @escaping (UIImage?) -> Void) {
        repository.capturePhoto(completion: completion)
    }

    func setDisplayZoom(_ display: CGFloat, animated: Bool) {
        repository.setDisplayZoom(display, animated: animated)
    }

    func fetchLatestPhotoThumbnail(thumbnailSize: CGSize = CGSize(width: 44, height: 44)) async -> UIImage? {
        await photoLibraryRepository?.fetchLatestPhotoThumbnail(thumbnailSize: thumbnailSize)
    }
}
