//
//  MainTabViewModel.swift
//  TimeStamp
//
//  Created by Claude on 12/31/24.
//

import Foundation
import Combine
import GoogleMobileAds

@MainActor
final class MainTabViewModel: ObservableObject {

    // MARK: - Properties
    private var authManager = AuthManager.shared
    private let useCase: MainTabUseCaseProtocol
    // 공지사항 조회를 한 번만 하도록 보호
    private var hasCheckedNotice: Bool = false


    // MARK: - Init

    init(useCase: MainTabUseCaseProtocol) {
        self.useCase = useCase
    }

    // MARK: - Output Properties

    /// 리뷰팝업 띄울지 여부
    @Published var showReviewPopup: Bool = false

    @Published var toastMessage: String?

    // 자동저장끄기 스낵바 띄우기
    @Published var showAutoSaveOffSnackbar: Bool = false

    // 공지사항 팝업
    @Published var noticeViewData: NoticePopupViewData?
    @Published var showNotice: Bool = false
    
    // MARK: - Methods

    /// 로컬 기록 개수 확인
    /// - Returns: 로컬에 저장된 기록 개수
    private func getLocalLogsCount() -> Int {
        return useCase.getLocalLogsCount()
    }

    /// 카메라 촬영 가능 여부 확인 (로컬 기록이 20개 미만인지)
    ///  비로그인 상태로, 로컬기록이 20개 이상이면 -> false
    /// - Returns: 촬영 가능하면 true, 제한에 도달하면 false
    func canTakePhoto() -> Bool {
        return authManager.isLoggedIn || getLocalLogsCount() < LogPolicy.maxLogCount
    }
    
    /// 추적허용 권한 받기
    func requestAuthorization() async {
        guard !TrackingManager.shared.isTrackingAuthorized else {
            // 이미 추적허용받음
            return }
        
        // 추적 권한 요청
        let _ = await TrackingManager.shared.requestTrackingAuthorization()

        // 추적 권한 상태가 결정된 후 Amplitude 초기화
        AmplitudeManager.shared.loadAmplitude()
        let userId = authManager.currentUser?.userId
        AmplitudeManager.shared.setUserId(userId)
    }
    
    // MARK: - 리뷰 유도 팝업 관련
    
    
    // 리뷰유도팝업 - 열수있나 확인하기
    func checkShowReviewPopup(){
        Task {
            let canOpen = useCase.checkShowReviewPopup()
            self.showReviewPopup = canOpen
        }
    }
    
    // 리뷰유도팝업 닫기
    func dismissReviewPopup() {
        showReviewPopup = false
    }
    
    // 리뷰유도팝업 - 나중에 할게요
    func delayReviewPopup(day: Int){
        Task {
            useCase.setReviewDelayed(days: day)
        }
    }
    
    /// 저장완료 메세지 띄우기
    /// 스낵바 '자동저장끄기' OR 토스트 '저장되었습니다' 띄우기
    func showSaveFeedback() {
        // 스낵바 '자동저장끄기' 띄우기
        if useCase.checkAutoSaveSnackBar(){
            showAutoSaveOffSnackbar = true
        } else {
            //토스트 '저장되었습니다' 띄우기
            toastMessage = AppMessage.saveSuccess.text
        }
    }
    
    // 자동저장 끄기
    func setAutoSaveOff() {
        useCase.setAutoSaveOff()
    }

    /// 활성 공지사항 조회 (앱 사용 중에는 한 번만)
    func checkNoticeIfNeeded() {
        // 이미 한 번 조회했으면 스킵 (앱 종료 전까지 반복 조회 방지)
        guard !hasCheckedNotice else {
            Logger.debug("공지사항은 이미 한 번 조회했습니다.")
            return
        }

        hasCheckedNotice = true
        Logger.debug("공지사항 조회 시작...")
        Task {
            do {
                // UseCase에서 모든 로직 처리
                if let notice = try await useCase.checkAndGetNotice() {
                    Logger.debug("공지사항 표시: \(notice.title)")
                    self.noticeViewData = notice
                    self.showNotice = true
                } else {
                    Logger.debug("표시할 공지사항이 없습니다.")
                }
            } catch {
                Logger.error("공지사항 조회 실패: \(error)")
            }
        }
    }

    /// 오늘 공지사항을 본 것으로 표시
    func setNoticeShownToday() {
        useCase.setNoticeShownToday()
    }
}
