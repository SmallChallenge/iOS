//
//  AmplitudeManager.swift
//  Stampic
//
//  Created by 임주희 on 1/6/26.
//

import Foundation
import AmplitudeSwift
import AppTrackingTransparency


final class AmplitudeManager {
    static let shared = AmplitudeManager()
    private init(){}
    private var instance: Amplitude?

    private var AMPLITUDE_API_KEY: String {
        guard let apiKey = Bundle.main.infoDictionary?["AMPLITUDE_API_KEY"] as? String else {
            Logger.error("AMPLITUDE_API_KEY를 찾을 수 없습니다")
            return ""
        }
        return apiKey
    }

    /// Production 환경인지 확인 (Release 빌드)
    private var isProduction: Bool {
        #if DEBUG
        return false
        #else
        return true
        #endif
    }

    func loadAmplitude() {
        guard isProduction else {
            return
        }

        let amplitude = Amplitude(
            configuration: Configuration(
                apiKey: AMPLITUDE_API_KEY,
            )
        )
        self.instance = amplitude
    }
}
extension AmplitudeManager {
    enum AmpliEvent: String {
        /// 로그인
        case login = "login_success"
        
        /// 로그아웃
        case logout = "logout_success"
        
        // MARK: 촬영
        
        /// 카메라 화면 진입
        case enterCameraView = "photo_view_enter"
        
        /// 에디터 화면 진입
        case enterEditorView = "photo_edit_enter"
        
        /// 사진 저장화면 진입
        case enterPhotoSaveView = "photo_save_enter"
        
        /// 사진 저장완료 (서버에 저장한 경우에만)
        case photoSaveCompleted = "photo_save_complete"
        
        
        /// 편집화면에서 특정 템플릿 클릭 시
        case selectTemplate = "template_select"
        
        /// 템플릿 즐겨찾기 등록
        case addTemplateToFavorite = "template_favorite_add"
        
        /// 템플릿 즐겨찾기 해제
        case removeTemplateFromFavorite = "template_favorite_remove"
        
        /// 비로그인 20개 한계 도달
        /// 비로그인 상태에서 21번째 촬영 시도 시 (로그인 모달이 뜨는 순간)
        case reachedPhotoLimit = "photo_limit_reached"
        
        // MARK: 커뮤니티
        
        /// 전체공개로 업로드
        case photoUploadToPublic = "post_create_complete"
        
        /// 커뮤니티 화면 진입
        case enterCommunityView = "community_view_enter"
        
        
        var name: String {
            self.rawValue
        }
    }
    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
        return "\(version)"
    }
    
    private var commonProperties: [String: Any]? {
        [
            "is_logged_in" : AuthManager.shared.isLoggedIn,
            "platform":"ios",
            "app_version" : appVersion
        ]
    }
    
    
    /// 공통으로 사용할 이벤트 트래킹 메서드, 모든 이벤트가 이걸 사용해서 보내야함.
    private func eventTrack(_ event: AmpliEvent, eventProperties: [String: Any]? = nil){
        guard isProduction else { // 운영에서만 보내기
            return
        }
        
        // commonProperties와 merge
        var mergedProperties = commonProperties ?? [:]

        // eventProperties가 있으면 merge (eventProperties가 우선)
        if let eventProperties = eventProperties {
            mergedProperties.merge(eventProperties) { (_, new) in new }
        }
       
        // Amplitude 인스턴스 확인 및 초기화
        if instance == nil {
            Logger.warning("Amplitude 인스턴스가 초기화되지 않음 - 즉시 초기화 시도")
            loadAmplitude()
        }

        // 초기화 후에도 instance가 없으면 실패
        guard let instance = instance else {
            Logger.error("Amplitude 초기화 실패 - 이벤트 전송 불가: \(event.name)")
            return
        }

        // 이벤트 전송 (Production only)
        instance.track(
            eventType: event.name,
            eventProperties: mergedProperties
        )

        // 성공 로그
        Logger.debug("Amplitude 이벤트 전송: \(event.name)")
    }
    
    // MARK: - 이벤트 -
    
    /// Amplitude userId 설정 (로그인 이벤트 없이)
    func setUserId(_ userId: Int?) {
        guard isProduction else {
            return
        }
        let userIdString = userId.map { "user_\($0)" }
        instance?.setUserId(userId: userIdString)
    }
    

    func login(userId: Int, socialType: LoginType){
        // userId 설정
        setUserId(userId)
        
        // identify 유저 프로퍼티 업데이트
        instance?.identify(userProperties: [
            "is_logged_in" : true,
            "login_method": socialType.rawValue
        ])

        // 로그인 이벤트 전송 (eventTrack 내부에서 초기화 확인)
        eventTrack(.login, eventProperties: [
            "login_method" : socialType.rawValue
        ])
    }

    func logout(){
        eventTrack(.logout)
        
        // identify 유저 프로퍼티 업데이트
        instance?.identify(userProperties: [
            "is_logged_in" : false
        ])
        
        instance?.setUserId(userId: nil)
    }
    
    // MARK: - 촬영 이벤트
    
    /// 카메라 화면 진입
    func trackCameraViewEnter(){
        eventTrack(.enterCameraView)
    }
    
    /// 에디터 화면 진입
    func trackEditorViewEnter(){
        eventTrack(.enterEditorView)
    }
    
    /// 사진 저장 화면 진입
    func trackSaveViewEnter(){
        eventTrack(.enterPhotoSaveView)
    }
    
    /// 사진 저장 완료 (서버에만)
    /// - Parameters:
    ///   - category: study | exercise | food | etc
    ///   - visibility:  private | public
    ///   - templateId: minimal_001
    ///   - templateCategory: 템플릿 스타일 (minimal | accent | fun | pixel)
    ///   - isTemplateFavorite: 템플릿 즐겨찾기 여부
    ///   - isSquare: 사진이 정사각형인지 여부
    func trackCompletePhotoSave(category: String, visibility: String, templateId: String, templateCategory: String, isTemplateFavorite: Bool, isSquare: Bool){
        
        // 카메라 비율 ( ratio_1_1 | ratio_3_4 )
        let aspectRatio = isSquare ? "ratio_1_1" : "ratio_3_4"
        eventTrack(.photoSaveCompleted, eventProperties: [
            "category" : category,
            "save_scope": visibility,
            "template_id" : templateId,
            "template_category": templateCategory,
            "template_type" : "default",
            "template_is_paid" : false,
            "template_is_favorite" : isTemplateFavorite,
            "aspect_ratio" : aspectRatio
        ])
    }
    
    /// 사진 저장 완료 (로컬, 서버 구분 없이)
    func trackComplatePhotoSaveCount(){
        instance?.identify(userProperties: [
            "photo_save_count" : 1
        ])
    }

    
    /// 편집화면에서 특정 템플릿 클릭 시
    /// - Parameters:
    ///   - templateId: minimal_001
    ///   - templateCategory: 템플릿 스타일 (minimal | accent | fun | pixel)
    ///   - isTemplateFavorite: 템플릿 즐겨찾기 여부
    func trackTemplateSelection(templateId: String, templateCategory: String, isTemplateFavorite: Bool){
        eventTrack(.selectTemplate, eventProperties: [
            "template_id" : templateId,
            "template_category" : templateCategory,
            "template_type" : "default",
            "template_is_paid" : false,
            "template_is_favorite" : isTemplateFavorite,
        ])
    }
    
    /// 템플릿 즐겨찾기 등록
    /// - Parameters:
    ///   - templateId: 템플릿 아이디
    ///   - templateCategory: 템플릿 스타일 (minimal | accent | fun | pixel)
    ///   - count: 즐겨찾기 등록 or 해제 후, 즐겨찾기 개수
    func trackAddFavoriteTemplate(templateId: String, templateCategory: String, favoriteCount count: Int){
        eventTrack(.addTemplateToFavorite, eventProperties: [
            "template_id" : templateId,
            "template_category" : templateCategory,
            "template_type" : "default", //아직 보낼게 정해지지 않음
            "template_is_paid" : false, //아직 보낼게 정해지지 않음
            "favorite_count": count
        ])
    }
    
    /// 템플릿 즐겨찾기 등록
    /// - Parameters:
    ///   - templateId: 템플릿 아이디
    ///   - templateCategory: 템플릿 스타일 (minimal | accent | fun | pixel)
    ///   - count: 즐겨찾기 등록 or 해제 후, 즐겨찾기 개수
    func trackRemoveFavoriteTemplate(templateId: String, templateCategory: String, favoriteCount count: Int){
        eventTrack(.removeTemplateFromFavorite, eventProperties: [
            "template_id" : templateId,
            "template_category" : templateCategory,
            "template_type" : "default",
            "template_is_paid" : false,
            "favorite_count": count
        ])
    }
        
    
    
    
    /// 비로그인 20개 한계 도달
    /// 비로그인 상태에서 21번째 촬영 시도 시 (로그인 모달이 뜨는 순간)
    func trackPhotoLimitReached(){
        eventTrack(.reachedPhotoLimit)
    }
    
   
    
    
    // MARK: - 커뮤니티 이벤트
    
    /// 커뮤니티 화면 진입
    func trackCommunityViewEnter(){
        eventTrack(.enterCommunityView)
    }
    
    /// 전체공개로 사진 업로드 or 전체공개로 사진을 수정한 경우
    func trackPublicPhotoUpload(category: Category){
        eventTrack(.photoUploadToPublic, eventProperties: [
            "category" : category.rawValue.lowercased()
        ])
    }
}
