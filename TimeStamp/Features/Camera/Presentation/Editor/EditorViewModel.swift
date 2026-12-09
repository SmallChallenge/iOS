//
//  EditorViewModel.swift
//  TimeStamp
//
//  Created by 임주희 on 1/8/26.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class EditorViewModel: ObservableObject, MessageDisplayable {
    private let useCase: EditorUseCaseProtocol
    
    @Published var selectedTemplateStyle: TemplateStyleViewData = .minimal
    @Published var selectedTemplate: Template = Template.all[0]
    
    // 즐겨찾기 목록
    @Published var favoriteTemplateIds: [String] = []
    
    @Published var isAdReady = false
    @Published var isLoadingAd = false
    
    /// 광고시청여부
    @Published var hasWatchedAd: Bool  = false
  
    /// 로고 있없 여부
    @Published var isOnLogo: Bool  = true
    // 광고보기 팝업 띄우기
    @Published var showAdPopup: Bool  = false
    // 로그인 팝업 띄우기
    @Published var showLoginPopup: Bool  = false

    /// 에러 메시지
    @Published var toastMessage: String?
    @Published var alertMessage: String?

    // MARK: - Constants
    private let maxWaitAttempts = 100 // 최대 대기 시도 횟수
    private let waitInterval: UInt64 = 100_000_000 // 0.1초 (nanoseconds)

    init(useCase: EditorUseCaseProtocol) {
        self.useCase = useCase
    }
    
    // 최근사용한 템플릿 가져오기 & 선택시켜놓기
    func getLastSelectedTemplate(){
        Task {
            guard let templateId = useCase.getLastSelectedTemplateId() else { return }
            let template = Template.all.first { template in
                template.id == templateId
            }
            guard let template else { return }
            selectedTemplate = template
            
            // 카테고리 선택시켜놓기
            switch template.style {
            case .minimal:
                selectedTemplateStyle = .minimal
            case .accent:
                selectedTemplateStyle = .accent
            case .fun:
                selectedTemplateStyle = .fun
            case .fixel:
                selectedTemplateStyle = .fixel
                
                // 이벤트 카테고리
            case .event_new_year:
                selectedTemplateStyle = .event_new_year
            }
            
            // 즐겨찾기 목록에 있는 경우엔, 카테고리를 '즐겨찾기' 선택시켜두기
            if favoriteTemplateIds.contains(templateId) {
                selectedTemplateStyle = .favorite
            }
        }
    }
    
    // 최근 사용한 템플릿 저장
    func saveSelectedTemplate(){
        let templateId = selectedTemplate.templateId
        useCase.saveSelectedTemplateId(templateId: templateId)
    }
    
    // 템플릿 즐겨찾기 목록 불러오기
    func getFavoriteTemplateIds(){
        favoriteTemplateIds = useCase.getFavoriteTemplateIds()
    }
    // 템플릿 즐겨찾기 추가
    func addFavoriteTemplate(id: String, category: String) {
        favoriteTemplateIds = useCase.addFavoriteTemplate(id: id)
        
        AmplitudeManager.shared.trackAddFavoriteTemplate(
            templateId: id,
            templateCategory: category,
            favoriteCount: favoriteTemplateIds.count
        )
    }
    // 템플릿 즐겨찾기 삭제
    func removeFavoriteTemplate(id: String, category: String) {
        favoriteTemplateIds = useCase.removeFavoriteTemplate(id: id)
        
        AmplitudeManager.shared.trackRemoveFavoriteTemplate(
            templateId: id,
            templateCategory: category,
            favoriteCount: favoriteTemplateIds.count
        )
    }
    
    /// 로고 토글 탭 이벤트 처리
    func handleLogoToggleTap() {
        
        // 광고 시청 완료: 자유롭게 로그 온오프가능
        guard !hasWatchedAd else {
            isOnLogo = !isOnLogo
            return
        }
        // 광고 미시청: 로고 없애려면 광고보기 팝업띄우기
        
        if isOnLogo {
            // 광고보기
            showAdPopup = true
        }
        
        /*
        // 로그인 여부에 따라 광고보기
        guard AuthManager.shared.isLoggedIn == false else {
            isOnLogo = !isOnLogo
            return
        }
        
        if isOnLogo {
            showLoginPopup = true
        }
        */
    }
    
    
    // 광고볼래? 팝업 닫기
    func closeAdPopup() {
        showAdPopup = false
    }
    
    func loadAd() async {
        guard !isAdReady else { return }
        do {
            try await useCase.load()
            isAdReady = true
        } catch {
            print("광고 로드 실패: \(error)")
        }
    }
    
    
    @MainActor
    func playAd() async {
        guard let topVC = UIApplication.shared.getTopMostViewController() else {
            print("최상단 뷰 컨트롤러를 찾을 수 없습니다.")
            return
        }

        // 광고가 준비되지 않았으면 사용자에게 로딩 표시하며 로드
        if !isAdReady {
            isLoadingAd = true

            // 백그라운드에서 이미 로딩 중일 수 있으므로 완료될 때까지 대기
            for _ in 0..<maxWaitAttempts {
                if isAdReady { break }
                try? await Task.sleep(nanoseconds: waitInterval)
            }

            // 여전히 준비 안됐으면 새로 로드 시도
            if !isAdReady {
                await loadAd()
            }

            isLoadingAd = false

            // 그래도 준비 안됐으면 에러
            guard isAdReady else {
                Logger.error("광고 로드 실패")
                show(.unknownRequestFailed)
                return
            }
        }

        do {
            let reward = try await useCase.execute(from: topVC)
            Logger.success("보상 지급 성공: \(reward)")
            isAdReady = false // 소진되었으므로 다시 로드 필요
            hasWatchedAd = true
            isOnLogo = false
        } catch {
            Logger.error("광고 표시 실패: \(error)")
            show(.unknownRequestFailed)
        }
    }
}
