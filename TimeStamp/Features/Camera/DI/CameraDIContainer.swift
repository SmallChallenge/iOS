//
//  CameraDIContainer.swift
//  TimeStamp
//
//  Created by 임주희 on 12/21/25.
//

import Foundation
import UIKit
import Alamofire

protocol CameraDIContainerProtocol {
    func makeCameraView(onDismiss: @escaping () -> Void) -> CameraView
    
    // 갤러리 (사진선택화면)
    func makeGalleryView(
        onImageSelected: @escaping (UIImage, Date?) -> Void,
        onDismiss: @escaping () -> Void
    ) -> GalleryView
    
    // 사진 수정
    func makeEditorView(
        capturedImage: UIImage,
        capturedDate: Date,
        imageRatio: CameraAspectRatio,
        onGoBack: (() -> Void)?,
        onComplete: @escaping () -> Void
    ) -> EditorView
    
    // 사진 저장
    func makePhotoSaveView(
        capturedImage: UIImage,
        selectedTemplateStyle: String,
        selectedTamplateId: String,
        onGoBack: (() -> Void)?,
        onComplete: @escaping () -> Void
    ) -> PhotoSaveView
    
}

final class CameraDIContainer: CameraDIContainerProtocol {
    
    

    // MARK: - Dependencies
    
    // save photo용
    private let localDataSource: LocalTimeStampLogDataSourceProtocol
    private let session: Session

    init(session: Session, localDataSource: LocalTimeStampLogDataSourceProtocol) {
        self.session = session
        self.localDataSource = localDataSource
    }
    
    // MARK: - CameraTab Feature

    func makeCameraView(onDismiss: @escaping () -> Void) -> CameraView {
        return CameraView(
            makeViewModel: self.makeCameraViewModel(),
            diContainer: self,
            onDismiss: onDismiss
        )
    }

    // MARK: - Camera Feature

    private func makeCameraHardwareManager() -> CameraHardwareManager {
        return CameraHardwareManager()
    }

    private func makeCameraRepository() -> CameraRepository {
        return CameraRepository(hardwareManager: makeCameraHardwareManager())
    }

    private func makeCameraUseCase() -> CameraUseCase {
        return CameraUseCase(
            repository: makeCameraRepository(),
            photoLibraryRepository: PhotoLibraryRepository()
        )
    }

    private func makeCameraViewModel() -> CameraViewModel {
        return CameraViewModel(cameraUseCase: makeCameraUseCase())
    }
    
    // MARK: - Gallery Feature

    private func makePhotoLibraryRepository() -> PhotoLibraryRepositoryProtocol {
        return PhotoLibraryRepository()
    }

    private func makeGalleryUseCase() -> GalleryUseCaseProtocol {
        return GalleryUseCase(repository: makePhotoLibraryRepository())
    }

    private func makeGalleryViewModel() -> GalleryViewModel {
        return GalleryViewModel(useCase: makeGalleryUseCase())
    }

    func makeGalleryView(
        onImageSelected: @escaping (UIImage, Date?) -> Void,
        onDismiss: @escaping () -> Void
    ) -> GalleryView {
        let viewModel = makeGalleryViewModel()
        return GalleryView(
            viewModel: viewModel,
            onImageSelected: onImageSelected,
            onDismiss: onDismiss
        )
    }

    // MARK: - EditorView
    private func makeEditorRepository() -> EditorRepositoryProtocol {
        return EditorRepository()
    }
    private func makeEditorAdRepository() -> AdRepositoryProtocol {
        return AdMobRepository()
    }
    
    private func makeEditorUseCase() -> EditorUseCaseProtocol {
        let repo = makeEditorRepository()
        let adRepo = makeEditorAdRepository()
        return EditorUseCase(repository: repo, adRepository: adRepo)
    }
    
    private func makeEditorViewModel() -> EditorViewModel {
        let useCase = makeEditorUseCase()
        return EditorViewModel(useCase: useCase)
    }
    
    func makeEditorView(
        capturedImage: UIImage,
        capturedDate: Date,
        imageRatio: CameraAspectRatio,
        onGoBack: (() -> Void)?,
        onComplete: @escaping () -> Void
    ) -> EditorView {
        let vm = makeEditorViewModel()
        return EditorView(
            viewModel: vm,
            capturedImage: capturedImage,
            capturedDate: capturedDate,
            imageRatio: imageRatio,
            diContainer: self,
            onGoBack: onGoBack,
            onComplete: onComplete
        )
    }
    

    // MARK: - Save Photo feature

    private func makePhotoSaveApiClient() -> PhotoSaveApiClientProtocol {
        return PhotoSaveApiClient(session: session)
    }

    private func makePhotoSaveRepository() -> PhotoSaveRepositoryProtocol {
        return PhotoSaveRepository(
            localDataSource: localDataSource,
            apiClient: makePhotoSaveApiClient()
        )
    }
    
    private func makePhotoSaveUseCase() -> PhotoSaveUseCaseProtocol {
        return PhotoSaveUseCase(repository: makePhotoSaveRepository())
    }
    
    private func makePhotoSaveViewModel(selectedTemplateStyle: String, selectedTamplateId: String) -> PhotoSaveViewModel {
        return PhotoSaveViewModel(useCase: makePhotoSaveUseCase(),
                                  selectedTemplateStyle: selectedTemplateStyle,
                                  selectedTamplateId: selectedTamplateId
        )
    }
    
    func makePhotoSaveView(
        capturedImage: UIImage,
        selectedTemplateStyle: String,
        selectedTamplateId: String,
        onGoBack: (() -> Void)? = nil,
        onComplete: @escaping () -> Void
    ) -> PhotoSaveView {
        let viewModel = makePhotoSaveViewModel(selectedTemplateStyle: selectedTemplateStyle, selectedTamplateId: selectedTamplateId)
        return PhotoSaveView(
            viewModel: viewModel,
            capturedImage: capturedImage,
            onGoBack: onGoBack,
            onComplete: onComplete
        )
    }
    
}


// MARK: - Mock

struct MockCameraDIContainer: CameraDIContainerProtocol {
    private func makeCameraHardwareManager() -> CameraHardwareManager {
        return CameraHardwareManager()
    }

    private func makeCameraRepository() -> CameraRepository {
        return CameraRepository(hardwareManager: makeCameraHardwareManager())
    }

    private func makeCameraUseCase() -> CameraUseCase {
        return CameraUseCase(
            repository: makeCameraRepository(),
            photoLibraryRepository: PhotoLibraryRepository()
        )
    }

    private func makeCameraViewModel() -> CameraViewModel {
        return CameraViewModel(cameraUseCase: makeCameraUseCase())
    }

    func makeCameraView(onDismiss: @escaping () -> Void) -> CameraView {
        CameraView(
            makeViewModel: makeCameraViewModel(),
            diContainer: self,
            onDismiss: {})
    }

    private func makePhotoLibraryRepository() -> PhotoLibraryRepositoryProtocol {
        return PhotoLibraryRepository()
    }

    private func makeGalleryUseCase() -> GalleryUseCaseProtocol {
        return GalleryUseCase(repository: makePhotoLibraryRepository())
    }

    private func makeGalleryViewModel() -> GalleryViewModel {
        return GalleryViewModel(useCase: makeGalleryUseCase())
    }

    func makeGalleryView(
        onImageSelected: @escaping (UIImage, Date?) -> Void,
        onDismiss: @escaping () -> Void
    ) -> GalleryView {
        let viewModel = makeGalleryViewModel()
        return GalleryView(
            viewModel: viewModel,
            onImageSelected: onImageSelected,
            onDismiss: onDismiss
        )
    }

    // MARK: - EditorView

    func makeEditorView(
        capturedImage: UIImage,
        capturedDate: Date,
        imageRatio: CameraAspectRatio,
        onGoBack: (() -> Void)?,
        onComplete: @escaping () -> Void
    ) -> EditorView {
        let useCase = MockEditorUsecase()
        let viewModel = EditorViewModel(useCase: useCase)
        return EditorView(
            viewModel: viewModel,
            capturedImage: capturedImage,
            capturedDate: capturedDate,
            imageRatio: imageRatio,
            diContainer: self,
            onGoBack: onGoBack,
            onComplete: onComplete
        )
    }
    struct MockEditorUsecase: EditorUseCaseProtocol {
        func getFavoriteTemplateIds() -> [String] {
            return []
        }
        
        func addFavoriteTemplate(id: String) -> [String] {
            return []
        }
        
        func removeFavoriteTemplate(id: String) -> [String] {
            return []
        }
        
        func getLastSelectedTemplateId() -> String? { return nil }
        
        func saveSelectedTemplateId(templateId: String) {}
        
        func execute(from: UIViewController) async throws -> Int {
            return 1
        }
        func load() async throws {}
    }
    
    // MARK: - PhotoSave

    struct MockPhotoSaveUseCase: PhotoSaveUseCaseProtocol {
        func getFavoriteTemplateIds() -> [String] { return  [] }
        
        func getLocalLogsCount() -> Int { return 0 }
        
        func getLastSelectedCategory() -> Category? { return .etc }
        
        func saveSelectedCategory(category: Category) { }
        
        func getLastSelectedVisibilityType() -> VisibilityType? { return .privateVisible }
        
        func saveSelectedVisibilityType(visibilityType: VisibilityType) { }
        
        func getIsAutoSave() -> Bool { return true }
        
        func savePhotoToGallery(image: UIImage) {}
        func savePhotoToLacal(image: UIImage, category: Category, visibility: VisibilityType) throws {}
        func savePhotoToServer(image: UIImage, category: Category, visibility: VisibilityType) async throws {}
    }
    
    private func makePhotoSaveViewModel() -> PhotoSaveViewModel {
        return PhotoSaveViewModel(useCase: MockPhotoSaveUseCase(),
                                  selectedTemplateStyle: "",
                                  selectedTamplateId: ""
        )
    }
    
    func makePhotoSaveView(
        capturedImage: UIImage,
        selectedTemplateStyle: String,
        selectedTamplateId: String,
        onGoBack: (() -> Void)? = nil,
        onComplete: @escaping () -> Void
    ) -> PhotoSaveView {
        let viewModel = makePhotoSaveViewModel()
        return PhotoSaveView(
            viewModel: viewModel,
            capturedImage: capturedImage,
            onGoBack: onGoBack,
            onComplete: onComplete
        )
    }
}

