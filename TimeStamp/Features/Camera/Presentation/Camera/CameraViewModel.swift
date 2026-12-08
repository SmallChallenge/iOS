//
//  CameraViewModel.swift
//  TimeStamp
//
//  Created by 임주희 on 12/18/25.
//

import SwiftUI
import Combine
import AVFoundation
import Photos
import UIKit

/// 카메라 화면의 비즈니스 로직을 관리하는 ViewModel
@MainActor
final class CameraViewModel: ObservableObject {

    // MARK: - Properties

    /// 카메라 UseCase (Domain 계층)
    private var cameraUseCase: CameraUseCase

    /// 카메라 세션
    var session: AVCaptureSession {
        cameraUseCase.session
    }

    // 미리보기 템플릿
    @Published var selectedTemplate: Template = Template.all[0]

    /// 촬영된 사진
    @Published var capturedImage: UIImage?

    /// 카메라 권한이 없을 때 알림 표시
    @Published var showPermissionAlert = false

    /// 촬영 중인지 여부 (중복 촬영 방지)
    @Published var isCapturing: Bool = false

    /// 갤러리의 가장 최근 이미지 썸네일
    @Published var latestPhotoThumbnail: UIImage?

    // Combine 구독
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Accessors (UseCase의 상태를 직접 노출)

    var flashMode: FlashMode {
        cameraUseCase.flashMode
    }

    var displayZoom: CGFloat {
        cameraUseCase.displayZoom
    }

    var lensOptions: [CGFloat] {
        cameraUseCase.lensOptions
    }

    var isAuthorized: Bool {
        cameraUseCase.isAuthorized
    }

    // MARK: - Init

    init(cameraUseCase: CameraUseCase) {
        self.cameraUseCase = cameraUseCase

        // 카메라 권한 변경 감지
        cameraUseCase.objectWillChange
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in
                guard let self = self else { return }
                self.objectWillChange.send()
                if self.cameraUseCase.isAuthorized {
                    let isFront = UserDefaults.standard.bool(forKey: "isFrontCamera")
                    self.cameraUseCase.startSession(isFront: isFront)
                } else {
                    let status = AVCaptureDevice.authorizationStatus(for: .video)
                    if status == .denied || status == .restricted {
                        self.showPermissionAlert = true
                    }
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Lifecycle

    func checkAuthorization() {
        cameraUseCase.checkPermission()
        loadLatestPhotoThumbnail()
    }

    private func loadLatestPhotoThumbnail() {
        Task {
            let thumbnail = await cameraUseCase.fetchLatestPhotoThumbnail()
            await MainActor.run {
                self.latestPhotoThumbnail = thumbnail
            }
        }
    }
    
    func refreshLatestPhotoThumbnail() {
        guard latestPhotoThumbnail == nil else { return }
        loadLatestPhotoThumbnail()
    }

    func stopSession() {
        cameraUseCase.stopSession()
    }

    // MARK: - Camera Actions

    func switchCamera() {
        guard cameraUseCase.isAuthorized else {
            showPermissionAlert = true
            return
        }
        cameraUseCase.switchCamera()
        UserDefaults.standard.set(cameraUseCase.isFrontCamera, forKey: "isFrontCamera")
    }

    func toggleFlash() {
        guard cameraUseCase.isAuthorized else {
            showPermissionAlert = true
            return
        }
        cameraUseCase.toggleFlash()
    }

    func capturePhoto() {
        guard !isCapturing else { return }

        guard cameraUseCase.isAuthorized else {
            showPermissionAlert = true
            return
        }

        isCapturing = true

        #if targetEnvironment(simulator)
        let dummyImage = createDummyImage()
        Task { @MainActor in
            self.capturedImage = dummyImage
            self.isCapturing = false
        }
        #else
        cameraUseCase.capturePhoto { [weak self] image in
            guard let self = self else { return }
            Task { @MainActor in
                self.capturedImage = image
                self.isCapturing = false
            }
        }
        #endif
    }

    func setDisplayZoom(_ display: CGFloat, animated: Bool = false) {
        cameraUseCase.setDisplayZoom(display, animated: animated)
    }

    func setCaptureAspectRatio(_ ratio: CameraAspectRatio) {
        cameraUseCase.captureAspectRatio = ratio
    }

    private func createDummyImage() -> UIImage? {
        let size = CGSize(width: 1000, height: 1000)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { context in
            UIColor.gray.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }

    @MainActor
    func loadLastSelectedTemplate(){
        Task {
            guard let templateId = UserSettings.shared.lastSelectedTemplateId else { return }
            let template = Template.all.first { template in
                template.id == templateId
            }
            guard let template else { return }
            selectedTemplate = template
        }
    }
}
