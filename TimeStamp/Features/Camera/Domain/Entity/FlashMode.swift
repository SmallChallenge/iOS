import AVFoundation

/// 플래시 모드 3단계
enum FlashMode: CaseIterable {
    case off        // 플래시 끔
    case auto       // 자동 플래시 (어두울 때만)
    case on         // 항상 켜짐

    /// 다음 모드로 순환
    mutating func next() {
        switch self {
        case .off:
            self = .auto
        case .auto:
            self = .on
        case .on:
            self = .off
        }
    }

    /// AVCaptureDevice.FlashMode로 변환
    var avFlashMode: AVCaptureDevice.FlashMode {
        switch self {
        case .off:
            return .off
        case .auto:
            return .auto
        case .on:
            return .on
        }
    }
}
