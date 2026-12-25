//
//  MainTabUseCase.swift
//  TimeStamp
//
//  Created by 임주희 on 4/30/26.
//

import Foundation

struct MainTabUseCase: MainTabUseCaseProtocol {
    
    private let myLogRepository: MyLogRepositoryProtocol
    private let repository: MainTabRepositoryProtocol
    init(repository: MainTabRepositoryProtocol, myLogRepository: MyLogRepositoryProtocol) {
        self.repository = repository
        self.myLogRepository = myLogRepository
    }
    
    /// 로컬 타임스탬프 로그의 개수를 조회
    func getLocalLogsCount() -> Int {
        do {
            return try myLogRepository.fetchLocalLogsCount()
        } catch {
            Logger.error("로컬 로그 개수 조회 실패: \(error)")
            return 0
        }
    }
    
    // 리뷰유도 팝업 열수있나 확인
    func checkShowReviewPopup() -> Bool {
        return repository.getCanReviewOpen()
    }
    
    // 리뷰 팝업 뜨기에 딜레이주기 (n일뒤에 뜨기)
    func setReviewDelayed(days: Int){
        repository.setReviewDelayed(days: days)
    }
    
    // 자동저장끄기 스낵바 띄우기 여부 확인
    func checkAutoSaveSnackBar() -> Bool {
        // 자동 저장 여부 확인: 자동 저장 on 으로 되어있음 && 처음으로 사진 저장함.
        
        // 자동저장여부
        let isAutoSave = repository.getIsAutoSave()
        
        // 첫 저장인지 확인
        let isFirstSave = repository.getIsFirstSave()
        
        // 이제 첫 저장 아님..
        if isFirstSave {
            repository.setIfFirstSave(false)
        }

        return isAutoSave && isFirstSave
    }
    
    // 자동저장 끄기
    func setAutoSaveOff() {
        repository.setIsAutoSave(false)
    }

    /// 활성 공지사항 조회 및 AnnouncementPopupViewData로 변환
    func fetchActiveNotices() async throws -> [NoticePopupViewData] {
        // Repository에서 모든 공지를 조회
        let notices = try await repository.fetchNotices()

        // 활성 공지만 필터링하고 변환
        return notices
            .filter { $0.isActive }
            .map { notice in
                // entity to viewData
                switch notice.displayType {
                case let .image(imageUrl, linkUrl):
                    return NoticePopupViewData(
                        id: notice.noticeId,
                        title: notice.title,
                        displayType: .image(imageUrl: imageUrl, linkUrl: linkUrl)
                    )
                case let .webView(contentUrl):
                    return NoticePopupViewData(
                        id: notice.noticeId,
                        title: notice.title,
                        displayType: .webView(contentUrl: contentUrl)
                    )
                }
            }
    }

    /// 오늘 공지사항을 이미 봤으면 nil, 아니면 첫 번째 공지 반환
    func checkAndGetNotice() async throws -> NoticePopupViewData? {
        // 이미 봤으면 nil 반환
        if repository.isAnnouncementShownToday() {
            Logger.debug("오늘 이미 공지사항을 봤습니다.")
            return nil
        }

        Logger.debug("활성 공지사항 조회 시작...")

        // 활성 공지사항 조회
        let notices = try await fetchActiveNotices()
        Logger.debug("활성 공지사항: \(notices.count)개")

        // 첫 번째 공지만 반환 (오늘 본 것으로 표시하지 않음 - onSkipToday에서 처리)
        if let firstNotice = notices.first {
            Logger.debug("첫 번째 공지 반환: \(firstNotice.title)")
            return firstNotice
        }

        Logger.debug("활성 공지사항이 없습니다.")
        return nil
    }

    /// 오늘 공지사항을 본 것으로 표시
    func setNoticeShownToday() {
        repository.setAnnouncementShownToday()
    }
}
