//
//  CameraView.swift
//  TimeStamp
//
//  Created by 임주희 on 12/14/25.
//

import SwiftUI
import AVFoundation

/// 카메라 화면
struct CameraView: View {
    @StateObject private var viewModel: CameraViewModel
    let diContainer: CameraDIContainerProtocol
    /// 뒤로가기 액션 클로저
    let onDismiss: () -> Void

    // MARK: - Private property

    // 사진선택(갤러리)화면 띄우기
    @State private var showImagePicker: Bool = false

    // 에디터화면으로 넘어가기
    @State private var navigateToEditor = false
    // 촬영된 이미지 or 갤러리에서 선택된 이미지, 에디터화면으로 넘어갈 때 selecteImage가 있어야함.
    @State private var selectedImage: UIImage?
    // 촬영된 시간
    @State private var capturedDate: Date?
    
    
    // 촬영 카메라 비율
    @AppStorage("cameraAspectRatio") private var aspectRatio: CameraAspectRatio = .threeFour
    
    // 줌 값
    @State private var zoomAtGestureStart: CGFloat = 1.0
    
    /// 첫 진입인지 확인 (앰플리튜드 용)
    @State private var isFirstAppear: Bool = true

    
    // MARK: - Initialization

    init(
        makeViewModel: @autoclosure @escaping () -> CameraViewModel,
        diContainer: CameraDIContainerProtocol,
        onDismiss: @escaping() -> Void
    ) {
        _viewModel = StateObject(wrappedValue: makeViewModel())
        self.diContainer = diContainer
        self.onDismiss = onDismiss
    }
    
    // MARK: - body
  
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                
                // 헤더
                HeaderView(leadingView: {
                    // 뒤로가기 버튼
                    BackButton {
                        onDismiss()
                    }
                }, trailingView: {
                    // 플래시 버튼 (off -> auto -> on)
                    Button {
                        viewModel.toggleFlash()
                    } label: {
                        flashIcon
                            .resizable()
                            .renderingMode(.template)
                            .foregroundStyle(Color.gray50)
                            .frame(width: 24, height: 24)
                            .padding(10)
                    }
                })
                
                // 카메라 화면
                VStack(alignment: .center, spacing: .zero) {
                
                    // 카메라 프리뷰 + 타임스탬프
                    ZStack(alignment: .center) {
                        #if targetEnvironment(simulator)
                        // 카메라 프리뷰 더미
                        Color.gray
                            .aspectRatio(1, contentMode: .fit)

                        #else
                        // 카메라 프리뷰
                        CameraScreen(viewModel: viewModel, aspectRatio:  $aspectRatio)
                        #endif

                        // 오버레이 뷰 (타임스탬프, 로고) - 매분 정각에 자동 업데이트
                        TimelineView(.everyMinute) { context in
                            viewModel.selectedTemplate.makeView(displayDate: context.date, hasLogo: true)
                        }
                        .aspectRatio(aspectRatio.value, contentMode: .fit)
                        .animation(.easeInOut(duration: 0.2), value: aspectRatio)
                    }
                    
                    Spacer()
                    zoomButtons
                    Spacer()
                    // 컨트롤러: 카메라전환, 촬영버튼, 플래시
                    controller
                    Spacer()
                    Spacer()
                    
                } // ~ 카메라화면 (VStack)
                .task {
                    viewModel.loadLastSelectedTemplate()
                }
                .onAppear {
                    viewModel.checkAuthorization()
                    viewModel.setCaptureAspectRatio(aspectRatio)
                }
                .onDisappear {
                    viewModel.stopSession()
                }
                .onChange(of: aspectRatio) { newValue in
                    viewModel.setCaptureAspectRatio(newValue)
                }
                .onChange(of: viewModel.capturedImage) { newImage in
                    // 사진 촬영됨, 수정화면으로 이동
                    if let image = newImage {
                        selectedImage = image
                        capturedDate = Date() // 촬영시간(지금)
                        navigateToEditor = true
                    }
                }
                .background(VolumeButtonCapture { viewModel.capturePhoto() })
                
            } // ~VStack
            .mainBackgourndColor()
            .navigationBarHidden(true)
            .toolbar(.hidden, for: .navigationBar)
            .alert("카메라 권한 필요", isPresented: $viewModel.showPermissionAlert) {
                Button("확인", role: .cancel) { }
                Button("설정으로 이동") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
            } message: {
                Text("카메라를 사용하려면 설정에서 권한을 허용해주세요.")
            }
            // 에디터 화면으로 이동
            .navigationDestination(isPresented: $navigateToEditor) {
                if let image = selectedImage {
                    diContainer.makeEditorView(
                        capturedImage: image,
                        capturedDate: capturedDate ?? Date(),
                        imageRatio: aspectRatio, // 촬영시간 못가져왔으면, 지금.
                        onGoBack: { navigateToEditor = false },
                        onComplete: onDismiss
                    )
                }
            }
            // 사진선택(갤러리) 화면 띄우기
            .sheet(
                isPresented: $showImagePicker,
                onDismiss: {
                    viewModel.refreshLatestPhotoThumbnail()
                }) {
                    diContainer.makeGalleryView(
                        onImageSelected: { image, date in
                            // 사진선택(갤러리)화면에서 사진 골라옴
                            selectedImage = image
                            capturedDate = date
                            showImagePicker = false
                            navigateToEditor = true
                        }, onDismiss: { // 뒤로가기 버튼으로 누름
                            showImagePicker = false
                        }
                    )
                }
        } //~ NavigationStack
        .onAppear {
            // 세로 방향으로 고정
            AppDelegate.orientationLock = .portrait
            guard isFirstAppear else { return }
            isFirstAppear = false
            AmplitudeManager.shared.trackCameraViewEnter()
        }
        .onDisappear {
            // 화면을 나갈 때 방향 제한 해제
            AppDelegate.orientationLock = .all
        }
    }
    
    // MARK: - Controller

    /// 갤러리버튼, 촬영, 카메라 전환
    var controller: some View {
        HStack (alignment: .center, spacing: 48){
            
            // 갤러리 버튼
            Button {
                showImagePicker = true
            } label: {
                Group {
                    if let thumbnail = viewModel.latestPhotoThumbnail {
                        Image(uiImage: thumbnail)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 44, height: 44)
                            .clipShape(Circle())
                    } else {
                        ZStack (alignment: .center){
                            Circle()
                                .fill(Color(.gray700))
                                .frame(width: 44, height: 44)
                            
                            Image("IconPic")
                                .resizable()
                                .renderingMode(.template)
                                .foregroundStyle(Color.gray300)
                                .frame(width: 24, height: 24)
                        }
                    }
                }
            }
            
            // 촬영 버튼
            Button {
                viewModel.capturePhoto()
            } label: {
                Circle()
                    .stroke(lineWidth: 5)
                    .foregroundStyle(.gray50)
                    .frame(width: 80, height: 80)
            }
            .disabled(viewModel.isCapturing)


            // 카메라 전환 버튼 (전면 ↔ 후면)
            Button {
                viewModel.switchCamera()
            } label: {
                ZStack (alignment: .center){
                    Circle()
                        .fill(Color(.gray700))
                        .frame(width: 44, height: 44)
                    
                    Image("IconCamera_Rotate")
                        .resizable()
                        .renderingMode(.template)
                        .foregroundStyle(Color.gray300)
                        .frame(width: 24, height: 24)
                }
            }
        }
    }
    
    private var zoomButtons: some View {
        HStack(spacing: 12) {
            ForEach(viewModel.lensOptions, id: \.self) { option in
                Button {
                    viewModel.setDisplayZoom(option, animated: true)
                    zoomAtGestureStart = option
                } label: {
                    let text = isSelected(zoom: option)
                    ? String(format: "%.1fx", viewModel.displayZoom)
                    : Zoomlabel(for: option)
                    Text(text)
                        .font(.pretendard(.extraBold),size: 12)
                        .foregroundStyle(isSelected(zoom: option) ? .neon300 : .gray50)
                        .frame(width: 40, height: 40)
                        .background(
                            Circle()
                                .fill(isSelected(zoom: option) ? .gray700 : .clear)
                            
                        )
                }
            }
        }
        .padding(.bottom, 10)
    }

    private func Zoomlabel(for value: CGFloat) -> String {
        value == value.rounded()
            ? "\(Int(value))"
            : String(format: "%.1f", value).replacingOccurrences(of: "0.", with: ".")
    }

    private func isSelected(zoom option: CGFloat) -> Bool {
        let sortedOptions = viewModel.lensOptions.sorted()
        let selectedOption = sortedOptions.last { $0 <= viewModel.displayZoom } ?? sortedOptions.first!
        return option == selectedOption
    }

    /// 플래시 모드에 따른 아이콘
    private var flashIcon: Image {
        switch viewModel.flashMode {
        case .off:
            return Image("IconFlash_Line")       // 플래시 끔
        case .auto:
            return Image("IconFlash_Auto")       // 자동 플래시
        case .on:
            return Image("IconFlash_Fill")      // 항상 켜짐
        }
    }
}

#Preview {
    AppDIContainer.shared.makeCameraTapView(onDismiss: {})
}



