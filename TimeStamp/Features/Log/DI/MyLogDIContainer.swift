//
//  MyLogDIContainer.swift
//  TimeStamp
//
//  Created by 임주희 on 12/21/25.
//

import Foundation
import Alamofire
import SwiftUI

protocol MyLogDIContainerProtocol {
    func makeMainTabView(selectedTab: Int) -> MainTabView
    func makeMyLogView(selectedLog: Binding<TimeStampLogViewData?>) -> MyLogView
    func makeLogDetailView(log: TimeStampLogViewData, onGoBack: @escaping () -> Void) -> LogDetailView
    func makeLogEditorView(log: TimeStampLogViewData, onDismiss: @escaping (_ hasEdited: Bool) -> Void) -> LogEditorView

}
struct MyLogDIContainer: MyLogDIContainerProtocol {

    // MARK: - Dependencies

    private let session: Session
    private let authRepository: AuthRepositoryProtocol
    private let localDataSource: LocalTimeStampLogDataSourceProtocol
    private let settingsRepository: SettingsDataSourceProtocol
    
    // Auth
    private let authStateProviding: AuthStateProviding

    // MARK: - Initializer

    init(session: Session,
         localDataSource: LocalTimeStampLogDataSourceProtocol,
         settingsRepository: SettingsDataSourceProtocol,
         authRepository: AuthRepositoryProtocol,
         authStateProviding: AuthStateProviding) {
        self.session = session
        self.localDataSource = localDataSource
        self.settingsRepository = settingsRepository
        self.authRepository = authRepository
        self.authStateProviding = authStateProviding
    }
    
    private func makeMyLogApiClient() -> MyLogApiClientProtocol {
        return MyLogApiClient(session: session)
    }
    private func makeNoticeApiClient() -> NoticeApiClientProtocol {
        NoticeApiClient(session: session)
    }
    
    
    // MARK: - MainTab
    private func makeMainTabRepository() -> MainTabRepositoryProtocol {
        let apiClient = makeNoticeApiClient()
        return MainTabRepository(noticeApiClient: apiClient)
    }
    private func makeMainTabUseCase() -> MainTabUseCaseProtocol {
        let repo = makeMainTabRepository()
        let myLogRepo = makeMyLogRepository()
        return MainTabUseCase(repository: repo, myLogRepository: myLogRepo)
    }
    
    private func makeMainTabViewModel() -> MainTabViewModel {
        let usecase = makeMainTabUseCase()
        return MainTabViewModel(useCase: usecase)
    }

    func makeMainTabView(selectedTab: Int = 0) -> MainTabView {
        return MainTabView(container: AppDIContainer.shared, viewModel: makeMainTabViewModel(), selectedTab: selectedTab)
    }
    
    
    // MARK: - MyLog
    
    private func makeMyLogRepository() -> MyLogRepositoryProtocol {
        let apiClient = makeMyLogApiClient()
        return MyLogRepository(localDataSource: localDataSource, apiClient: apiClient)
    }

    private func makeMyLogViewModel() -> MyLogViewModel {
        return MyLogViewModel(useCase: makeMyLogUseCase(), authStateProvider: authStateProviding)
    }
    
    private func makeMyLogUseCase() -> MyLogUseCaseProtocol {
        return MyLogUseCase(
            repository: makeMyLogRepository(),
            settingsRepository: settingsRepository,
            authRepository: authRepository)
    }

    func makeMyLogView(selectedLog: Binding<TimeStampLogViewData?>) -> MyLogView {
        let viewModel = makeMyLogViewModel()
        return MyLogView(viewModel: viewModel, selectedLog: selectedLog)
    }

    // MARK: - LogDetailView

    private func makeLogDetailRepository() -> LogDetailRepositoryProtocol {
        let apiClient = makeMyLogApiClient()
        return LogDetailRepository(apiClient: apiClient, localDataSource: localDataSource)
    }

    private func makeLogDetailUseCase() -> LogDetailUseCaseProtocol {
        return LogDetailUseCase(repository: makeLogDetailRepository())
    }

    private func makeLogDetailViewModel(log: TimeStampLogViewData, onGoBack: @escaping () -> Void) -> LogDetailViewModel {
        let viewModel = LogDetailViewModel(log: log, useCase: makeLogDetailUseCase())
        viewModel.onDeleteSuccess = { logUuid in
            // 삭제 성공 시 MyLog 새로고침 및 뒤로가기
            NotificationCenter.default.post(
                name: .hideLog,
                object: nil,
                userInfo: ["logId": logUuid]
            )
            onGoBack()
        }
        viewModel.onChangedCategory = {
            logUuid in
               // 카테고리 변경 시 MyLog 새로고침 및 뒤로가기
               NotificationCenter.default.post(
                   name: .hideLog,
                   object: nil,
                   userInfo: ["logId": logUuid]
               )
        }
        return viewModel
    }

    func makeLogDetailView(log: TimeStampLogViewData, onGoBack: @escaping () -> Void) -> LogDetailView {
        let viewModel = makeLogDetailViewModel(log: log, onGoBack: onGoBack)
        return LogDetailView(
            viewModel: viewModel,
            diContainer: self,
            onGoBack: onGoBack
        )
    }
    
    // MARK: - LogEditorView
    private func makeLogEditorRepository() -> LogEditorRepositoryProtocol {
        let apiClient = makeMyLogApiClient()
        return LogEditorRepository(apiClient: apiClient, localDataSource: localDataSource)
    }
    
    private func makeLogEditorUseCase() -> LogEditorUseCaseProtocol {
        let repo = makeLogEditorRepository()
        return LogEditorUseCase(repository: repo)
    }
    private func makeLogEditorViewModel(log: TimeStampLogViewData) -> LogEditorViewModel {
        let usecase = makeLogEditorUseCase()
        return LogEditorViewModel(log: log, useCase: usecase)
    }
    func makeLogEditorView(log: TimeStampLogViewData, onDismiss: @escaping (_ hasEdited: Bool) -> Void) -> LogEditorView {
        let vm = makeLogEditorViewModel(log: log)
        return LogEditorView(viewModel: vm, onDismiss: onDismiss)
    }
}

// MARK: --------------------------------- Mock --------------------------------
struct MockMyLogDIContainer: MyLogDIContainerProtocol {
    private let authStateProviding: AuthStateProviding = MockAuthStateProvider()
    
    
    // MARK: MainTab
    func makeMainTabView(selectedTab: Int) -> MainTabView {
        let useCase = MockMainTabUseCase()
        let viewModel = MainTabViewModel(useCase: useCase)
        return MainTabView(container: AppDIContainer.shared, viewModel: viewModel, selectedTab: 0)
    }
    struct MockMainTabUseCase: MainTabUseCaseProtocol {
        func setNoticeShownToday() {
            
        }
        
        func fetchActiveNotices() async throws -> [NoticePopupViewData] {
            []
        }
        
        func checkAndGetNotice() async throws -> NoticePopupViewData? {
            return nil
        }
        
        func checkAutoSaveSnackBar() -> Bool {
            return false
        }
        
        func setAutoSaveOff() {}
        
        func setReviewDelayed(days: Int) { }
        
        func getLocalLogsCount() -> Int { return 10}
        
        func checkShowReviewPopup() -> Bool { return true }
        
    }
   
    // MARK: MyLogView
    func makeMyLogView(selectedLog: Binding<TimeStampLogViewData?>) -> MyLogView {
        let usecase = MockMyLogUseCase()
        let viewModel = MyLogViewModel(
            useCase: usecase,
            authStateProvider: authStateProviding
        )
        return MyLogView(viewModel: viewModel, selectedLog: selectedLog)
    }

    struct MockMyLogUseCase: MyLogUseCaseProtocol {
        func fetchLogos(by category: Category?, pageInfo: PageInfo) async -> (logs: [TimeStampLog], hasNext: Bool) {
            return ([], false)
        }
        
        func getIsLogLimitBannerDismissed() -> Bool {
            false
        }
        
        func dismissLogLimitBanner() {}
        
        func getLocalLogsCount() -> Int {
            return 0
        }
    }

    // MARK: - LogDetailView
    func makeLogDetailView(log: TimeStampLogViewData, onGoBack: @escaping () -> Void) -> LogDetailView {
        let useCase = MockLogDetailUseCase()
        let viewModel = LogDetailViewModel(log: log, useCase: useCase)
        return LogDetailView(
            viewModel: viewModel, diContainer: self,
            onGoBack: onGoBack
        )
    }
    
    struct MockLogDetailUseCase: LogDetailUseCaseProtocol {
        func editLogForServer(logId: Int, category: Category, visibility: VisibilityType) async throws -> EditLog {
            EditLog(imageId: 0, category: .etc, visibility: .privateVisible, visibilityChanged: true, updatedAt: Date(), publishedAt: Date())
        }
        
        func editLogForLocal(logId: UUID, category: Category, visibility: VisibilityType) throws {
            return 
        }
        
        func fetchLogDetailFromServer(logId: Int) async throws -> TimeStampLog {
            return TimeStampLog(id: UUID(), category: .etc, timeStamp: Date(), imageSource: .local(TimeStampLog.LocalTimeStampImage.init(imageFileName: "")), visibility: .privateVisible)
        }
        func fetchLogFromLocal(logId: UUID) throws -> TimeStampLog {
            return TimeStampLog(id: UUID(), category: .etc, timeStamp: Date(), imageSource: .local(TimeStampLog.LocalTimeStampImage.init(imageFileName: "")), visibility: .privateVisible)
        }
        func deleteLogFromLocal(logId: UUID) async throws {}
        func deleteLogFromServer(logId: Int) async throws {}
        func prepareImageForSharing(imageSource: TimeStampLog.ImageSource) async throws -> UIImage {
            UIImage()
        }
    }
    
    
    // MARK: LogEditorView
    func makeLogEditorView(log: TimeStampLogViewData, onDismiss: @escaping (_ hasEdited: Bool) -> Void) -> LogEditorView {
        let usecase = MockLogEditorUseCase()
        let vm = LogEditorViewModel(log: log, useCase:usecase)
        return LogEditorView(viewModel: vm, onDismiss: onDismiss)
        
        
    }
    
    struct MockLogEditorUseCase: LogEditorUseCaseProtocol{
        func editLogForLocal(logId: UUID, category: Category, visibility: VisibilityType) throws {
            
        }
        func editLogForServer(logId: Int, category: Category, visibility: VisibilityType) async throws -> EditLog {
            EditLog(imageId: 0, category: .etc, visibility: .privateVisible, visibilityChanged: true, updatedAt: Date(), publishedAt: Date())
        }
        
    }
}
