//
//  CameraHardwareManager.swift
//  TimeStamp
//
//  Created by 임주희 on 12/18/25.
//

import AVFoundation
import UIKit
import Combine
import AVFAudio




/// 카메라 하드웨어를 제어하는 DataSource
/// - AVCaptureSession을 관리하고 촬영, 카메라 전환, 플래시 제어 기능 제공
final class CameraHardwareManager: NSObject, ObservableObject {

    // MARK: - Properties

    /// 카메라 입력/출력을 관리하는 세션
    let session = AVCaptureSession()

    /// 비디오 데이터 출력 (무음 촬영용)
    private let videoOutput = AVCaptureVideoDataOutput()

    /// 사진 출력용 큐
    private let sessionQueue = DispatchQueue(label: "camera.session.queue")
    private let videoOutputQueue = DispatchQueue(label: "camera.videoOutput.queue")

    /// 현재 사용 중인 카메라 디바이스 (전면/후면)
    private var currentDevice: AVCaptureDevice?

    /// 현재 세션에 연결된 카메라 입력
    private var currentInput: AVCaptureDeviceInput?

    /// 촬영 완료 시 호출될 클로저
    private var photoCaptureCompletion: ((UIImage?) -> Void)?


    // MARK: - Camera State

    /// 현재 전면 카메라 사용 여부
    @Published var isFrontCamera = false

    /// 플래시 모드 (off -> auto -> on 순환)
    @Published var flashMode: FlashMode = .off

    /// 카메라 권한 승인 여부
    @Published var isAuthorized = false

    /// 촬영 시 적용할 비율 (화면의 선택값과 동기화)
    var captureAspectRatio: CameraAspectRatio = .threeFour


    // MARK: - Zoom State

    /// 표시용 줌 배율 (0.5x, 1x, 2x ...)
    @Published var displayZoom: CGFloat = 1.0
    /// 렌즈 버튼용 배율 목록 ([0.5, 1, 2] 등)
    @Published var lensOptions: [CGFloat] = []

    /// raw zoom → 표시 배율 변환 기준 (초광각 있으면 보통 2.0)
    private var baseFactor: CGFloat = 1.0
    private let maxDisplayZoom: CGFloat = 10.0


    // MARK: - Setup

    override init() {
        super.init()
    }

    deinit {
        session.stopRunning()
    }

    /// 카메라 권한 확인 및 요청
    func checkPermission() {
        let status = AVCaptureDevice.authorizationStatus(for: .video)

        switch status {
        case .authorized:
            isAuthorized = true
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    self?.isAuthorized = granted
                }
            }
        default:
            isAuthorized = false
        }
    }

    /// 카메라 세션 초기 설정
    private func setupCamera() {
        session.beginConfiguration()

        // 세션 품질 설정 (고화질)
        session.sessionPreset = .photo

        // 전면, 후면 설정
        setupCameraInput(isFront: isFrontCamera)

        // 비디오 데이터 출력 설정 (무음 촬영용)
        if session.canAddOutput(videoOutput) {
            session.addOutput(videoOutput)
            videoOutput.alwaysDiscardsLateVideoFrames = true
            videoOutput.setSampleBufferDelegate(self, queue: videoOutputQueue)

            // 비디오 방향 설정
            if let connection = videoOutput.connection(with: .video) {
                if #available(iOS 17.0, *) {
                    if connection.isVideoRotationAngleSupported(90) {
                        connection.videoRotationAngle = 90  // portrait
                    }
                } else {
                    connection.videoOrientation = .portrait
                }
            }
        }

        session.commitConfiguration()
    }

    /// 카메라 입력 설정 (전면/후면 선택)
    /// - Parameter isFront: true면 전면 카메라, false면 후면 카메라
    private func setupCameraInput(isFront: Bool) {
        // 기존 입력 제거
        if let currentInput = currentInput {
            session.removeInput(currentInput)
        }


        let device: AVCaptureDevice?
        if isFront { // 전면카메라
            device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front)
        } else { // 후면 카메라
            // 렌즈 많은 가상 디바이스 우선, 없으면 기본 광각
            device = AVCaptureDevice.default(.builtInTripleCamera, for: .video, position: .back)
            ?? AVCaptureDevice.default(.builtInDualWideCamera, for: .video, position: .back)
            ?? AVCaptureDevice.default(.builtInDualCamera, for: .video, position: .back)
            ?? AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back)
        }
        guard let device,
              let input = try? AVCaptureDeviceInput(device: device) else { return }

        // 새 입력 추가
        if session.canAddInput(input) {
            session.addInput(input)
            currentInput = input
            currentDevice = device
            setupZoomInfo(for: device)   // 줌 정보 갱신
        }
    }

    // MARK: - Camera Control

    /// 카메라 세션 시작
    func startSession(isFront: Bool) {
        isFrontCamera = isFront

        sessionQueue.async { [weak self] in
            guard let self, !self.session.isRunning else { return }

            // 세션이 비어있으면 먼저 설정
            if self.session.inputs.isEmpty {
                self.setupCamera()
            }

            self.session.startRunning()
        }
    }

    /// 카메라 세션 중지
    func stopSession() {
        sessionQueue.async { [weak self] in
            guard let self, self.session.isRunning else { return }
            self.session.stopRunning()
        }
    }

    /// 카메라 전환 (전면 ↔ 후면)
    func switchCamera() {
        session.beginConfiguration()
        isFrontCamera.toggle()
        setupCameraInput(isFront: isFrontCamera)
        session.commitConfiguration()

        // 전면 카메라로 전환 시 플래시 자동으로 끄기 (전면 카메라는 플래시 없음)
        if isFrontCamera && flashMode != .off {
            flashMode = .off
            Logger.warning("전면 카메라로 전환하여 플래시를 껐습니다.")
        }
    }

    /// 플래시 모드 토글 (off -> auto -> on -> off 순환)
    /// - Note: 전면 카메라는 플래시가 없으므로 후면 카메라에서만 작동
    func toggleFlash() {
        // 현재 디바이스에 플래시가 있는지 확인
        guard currentDevice?.hasFlash == true else {
            Logger.warning("현재 카메라에는 플래시가 없습니다.")
            return
        }
        flashMode.next()
    }

    /// 사진 촬영 (무음)
    /// - Parameter completion: 촬영 완료 시 UIImage를 반환하는 클로저
    func capturePhoto(completion: @escaping (UIImage?) -> Void) {
        photoCaptureCompletion = completion

        // 플래시 설정
        if let device = currentDevice,
           device.hasFlash,
           device.position == .back,
           flashMode != .off {
            do {
                try device.lockForConfiguration()

                // 플래시 켜기
                if device.hasTorch {
                    switch flashMode {
                    case .on:
                        try device.setTorchModeOn(level: 1.0)
                    case .auto:
                        // auto는 현재 밝기를 체크하기 어려우므로 off로 처리
                        device.torchMode = .off
                    case .off:
                        device.torchMode = .off
                    }
                }

                device.unlockForConfiguration()
            } catch {
                Logger.error("플래시 설정 실패: \(error)")
            }
        }
    }

    // MARK: - Zoom
    private func setupZoomInfo(for device: AVCaptureDevice) {
        
        // 카메라가 다음 렌즈로 바뀌는 모든 지점 (미니의 경우 [2.0], pro의 경우 [2.0, 6.0]
        let switchOvers = device.virtualDeviceSwitchOverVideoZoomFactors.map { CGFloat(truncating: $0) }
        // 초광각이 있는지
        let hasUltraWide = device.constituentDevices.contains { $0.deviceType == .builtInUltraWideCamera }

        // iOS 18+: 시스템 카메라 UI가 쓰는 배율 변환값으로 1x 기준을 정함
        // iOS 16~17: 초광각이 있으면 첫 렌즈 전환 지점을 1x로 보고 계산 (기존 방식)
        if #available(iOS 18.0, *), device.displayVideoZoomFactorMultiplier > 0 {
            baseFactor = 1.0 / device.displayVideoZoomFactorMultiplier
        } else {
            // 초광각이 있고 렌즈 첫 전환 지점 있으면, (렌즈 첫 전환 지점)값. 없으면 1.0
            baseFactor = (hasUltraWide ? switchOvers.first : nil) ?? 1.0
        }

        var options: [CGFloat] = []
        // 초광각 배율도 baseFactor 기준으로 계산
        if hasUltraWide {
            options.append((device.minAvailableVideoZoomFactor / baseFactor * 10).rounded() / 10)
        }
        options.append(1.0)
        
        let teleStart = hasUltraWide ? 1 : 0
        if switchOvers.count > teleStart {
            options += switchOvers[teleStart...].map { ($0 / baseFactor * 10).rounded() / 10 }
        }

        // 시스템 카메라처럼 48MP 센서 크롭 배율(2x 등)도 버튼으로 노출
        let cropFactors = secondaryNativeZoomFactors(for: device)
        options += cropFactors.map { ($0 / baseFactor * 10).rounded() / 10 }

        // 중복 제거 + 정렬 + 최대 배율 이하만 남김
        options = Array(Set(options))
            .filter { $0 <= maxDisplayZoom }
            .sorted()

        Logger.debug("[Zoom] min=\(device.minAvailableVideoZoomFactor) switchOvers=\(switchOvers) crop=\(cropFactors) base=\(baseFactor) options=\(options)")

        DispatchQueue.main.async {
            self.lensOptions = options
            self.displayZoom = 1.0
        }
        applyZoom(display: 1.0)
    }

    /// 센서 크롭(고해상도 센서의 2x 등) 줌 배율 목록 (디바이스 줌 기준값)
    private func secondaryNativeZoomFactors(for device: AVCaptureDevice) -> [CGFloat] {
        let active = device.activeFormat.secondaryNativeResolutionZoomFactors
        // activeFormat에 값이 없으면 지원 포맷 전체에서 모음
        let factors = active.isEmpty
            ? device.formats.flatMap { $0.secondaryNativeResolutionZoomFactors }
            : active
        // 1x보다 큰 값만, 중복 제거
        return Array(Set(factors)).filter { $0 > baseFactor }.sorted()
    }

    /// 표시 배율(0.5x, 1x, 3x...)로 줌 설정
    func setDisplayZoom(_ display: CGFloat, animated: Bool = false) {
        applyZoom(display: display, animated: animated)
    }

    private func applyZoom(display: CGFloat, animated: Bool = false) {
        guard let device = currentDevice else { return }

        let raw = display * baseFactor
        let maxRaw = min(device.maxAvailableVideoZoomFactor, maxDisplayZoom * baseFactor)
        let clamped = min(max(raw, device.minAvailableVideoZoomFactor), maxRaw)

        do {
            try device.lockForConfiguration()
            if animated {
                device.ramp(toVideoZoomFactor: clamped, withRate: 8.0)
            } else {
                device.videoZoomFactor = clamped
            }
            device.unlockForConfiguration()

            let factor = baseFactor
            DispatchQueue.main.async { [weak self] in
                self?.displayZoom = clamped / factor
            }
        } catch {
            Logger.error("줌 설정 실패: \(error)")
        }
    }
}

// MARK: - AVCaptureVideoDataOutputSampleBufferDelegate

extension CameraHardwareManager: AVCaptureVideoDataOutputSampleBufferDelegate {

    /// 비디오 프레임 수신 시 호출 (무음 촬영)
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        // 촬영 요청이 있을 때만 프레임 캡처
        guard let completion = photoCaptureCompletion else { return }

        // CMSampleBuffer를 UIImage로 변환
        guard let imageBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            DispatchQueue.main.async {
                completion(nil)
            }
            photoCaptureCompletion = nil
            return
        }

        let ciImage = CIImage(cvPixelBuffer: imageBuffer)
        let context = CIContext()

        guard let cgImage = context.createCGImage(ciImage, from: ciImage.extent) else {
            DispatchQueue.main.async {
                completion(nil)
            }
            photoCaptureCompletion = nil
            return
        }

        // 선택한 비율로 중앙 크롭
        let croppedCGImage = crop(cgImage, toRatio: captureAspectRatio.value)

        // 이미지를 정규화 (항상 올바른 방향으로 저장)
        let image = UIImage(cgImage: croppedCGImage, scale: 1.0, orientation: .up)
            .normalizedImage(isMirrored: isFrontCamera) ?? UIImage(cgImage: croppedCGImage, scale: 1.0, orientation: .up)

        // 플래시 끄기
        if let device = currentDevice, device.hasTorch {
            do {
                try device.lockForConfiguration()
                device.torchMode = .off
                device.unlockForConfiguration()
            } catch {
                Logger.error("플래시 끄기 실패: \(error)")
            }
        }

        DispatchQueue.main.async {
            completion(image)
        }

        photoCaptureCompletion = nil
    }


    /// 이미지를 가로/세로 비율에 맞게 중앙 크롭
    private func crop(_ image: CGImage, toRatio ratio: CGFloat) -> CGImage {
        let w = CGFloat(image.width)
        let h = CGFloat(image.height)
        var rect = CGRect(x: 0, y: 0, width: w, height: h)

        if w / h > ratio {
            // 가로가 넓음 → 좌우를 자름
            let newW = h * ratio
            rect = CGRect(x: (w - newW) / 2, y: 0, width: newW, height: h)
        } else {
            // 세로가 김 → 위아래를 자름
            let newH = w / ratio
            rect = CGRect(x: 0, y: (h - newH) / 2, width: w, height: newH)
        }
        return image.cropping(to: rect.integral) ?? image
    }
}

// MARK: - UIImage Extension

extension UIImage {
    /// 이미지를 정규화하여 항상 올바른 방향으로 반환 (기기별 차이 제거)
    func normalizedImage(isMirrored: Bool = false) -> UIImage? {
        guard let cgImage = self.cgImage else { return nil }

        let size = self.size
        let renderer = UIGraphicsImageRenderer(size: size)

        return renderer.image { context in
            if isMirrored {
                // 전면 카메라: 좌우 반전
                context.cgContext.translateBy(x: size.width, y: 0)
                context.cgContext.scaleBy(x: -1, y: 1)
            }

            self.draw(at: .zero)
        }
    }
}
