//
//  MainTabUseCaseProtocol.swift
//  TimeStamp
//
//  Created by 임주희 on 4/30/26.
//

import Foundation

protocol MainTabUseCaseProtocol {
    /// 로컬 타임스탬프 로그의 개수를 조회
    /// - Returns: 로컬에 저장된 로그의 개수
    func getLocalLogsCount() -> Int

    /// 리뷰유도 팝업 열수있나 확인
    func checkShowReviewPopup() -> Bool

    /// 다음에 하기 눌렀을때 딜레이주기
    func setReviewDelayed(days: Int)

    /// 자동저장끄기 스낵바 띄울지 확인
    func checkAutoSaveSnackBar() -> Bool

    /// 저동저장 끄기
    func setAutoSaveOff()

    /// 활성 공지사항 조회 및 변환
    func fetchActiveNotices() async throws -> [NoticePopupViewData]

    /// 오늘 공지사항을 이미 봤으면 nil, 아니면 첫 번째 공지 반환
    func checkAndGetNotice() async throws -> NoticePopupViewData?

    /// 오늘 공지사항을 본 것으로 표시
    func setNoticeShownToday()
}
