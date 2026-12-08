import Foundation
import Combine
import AVFoundation
import UIKit

protocol CameraUseCaseProtocol: ObservableObject {
    var session: AVCaptureSession { get }
    var isAuthorized: Bool { get }
    var isFrontCamera: Bool { get }
    var flashMode: FlashMode { get }
    var displayZoom: CGFloat { get }
    var lensOptions: [CGFloat] { get }
    var captureAspectRatio: CameraAspectRatio { get set }

    func checkPermission()
    func startSession(isFront: Bool)
    func stopSession()
    func switchCamera()
    func toggleFlash()
    func capturePhoto(completion: @escaping (UIImage?) -> Void)
    func setDisplayZoom(_ display: CGFloat, animated: Bool)
    func fetchLatestPhotoThumbnail(thumbnailSize: CGSize) async -> UIImage?
}

