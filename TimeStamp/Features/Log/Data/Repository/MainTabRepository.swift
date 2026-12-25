//
//  MainTabRepository.swift
//  TimeStamp
//
//  Created by 임주희 on 4/30/26.
//

import Foundation

struct MainTabRepository: MainTabRepositoryProtocol {
    private let reviewManager: StoreRatingsManager
    private let noticeApiClient: NoticeApiClientProtocol

    init(noticeApiClient: NoticeApiClientProtocol) {
        self.reviewManager = StoreRatingsManager()
        self.noticeApiClient = noticeApiClient
    }
    
    
    func getCanReviewOpen() -> Bool {
        reviewManager.canOpen()
    }
    
    func setReviewDelayed(days: Int) {
        reviewManager.setDelayed(days: days)
    }
    
    /// 자동저장 여부 조회 (기본값: true)
    func getIsAutoSave() -> Bool {
        return UserSettings.shared.isAutoSave
    }
    
    /// 앱설치후 첫 저장인지 확인 (기본값: true)
    func getIsFirstSave() -> Bool {
        return UserSettings.shared.isFirstSave
    }
    
    /// 첫저장했음
    func setIfFirstSave(_ isFirstSave: Bool) {
        UserSettings.shared.isFirstSave = isFirstSave
    }
    
    /// 자동저장 여부 설정
    func setIsAutoSave(_ isAutoSave: Bool) {
        UserSettings.shared.isAutoSave = isAutoSave
    }

    // 공지사항 조회 (DTO를 Entity로 변환)
    func fetchNotices() async throws -> [Notice] {
        let result = await noticeApiClient.fetchActiveNotices()

        switch result {
        case let .success(response):
            // DTO를 Entity로 변환 (유효한 데이터만 필터링)
            let notices = response.notices.compactMap { $0.toEntity() }
            Logger.debug("공지사항 조회 성공: \(notices.count)개")
            return notices
        case let .failure(error):
            Logger.error("공지사항 조회 실패: \(error)")
            throw error
        }
    }

    // 오늘 공지사항을 이미 봤는지 확인
    func isAnnouncementShownToday() -> Bool {
        let formatter = ISO8601DateFormatter()
        let lastShownDateString = UserDefaults.standard.string(forKey: "announcementLastShownDate") ?? ""
        let lastShownDate = !lastShownDateString.isEmpty
            ? formatter.date(from: lastShownDateString)
            : nil

        return Calendar.current.isDateInToday(lastShownDate ?? .distantPast)
    }

    // 오늘 공지사항을 본 것으로 표시
    func setAnnouncementShownToday() {
        let dateString = ISO8601DateFormatter().string(from: Date())
        UserDefaults.standard.set(dateString, forKey: "announcementLastShownDate")
    }
}
