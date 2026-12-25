//
//  NoticePopupView.swift
//  Stampic
//
//  Created by 임주희 on 12/25/26.
//

import SwiftUI
import Kingfisher

struct NoticePopupView: View {
    let viewData: NoticePopupViewData
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    var onImageTapped: ((String) -> Void)?  // 이미지 탭 시 linkUrl 반환
    var onSkipToday: (() -> Void)?  // 오늘 하루 보지 않기 선택
    var onCloseTapped: (() -> Void)?  // 닫기 버튼 선택

    var body: some View {
        // PopupModifier가 70% 투명도 배경을 제공하므로 팝업 콘텐츠만 표시
        VStack(spacing: 0) {
            switch viewData.displayType {
            case .image(let imageUrl, let linkUrl):
                // 이미지 (311:565 비율 고정, 최대 높이 450으로 제한해서 버튼이 보이게)
                KFImage(URL(string: imageUrl))
                    .resizable()
                    .aspectRatio(311/565, contentMode: .fit)
                    .background(Color.white)
                    .onTapGesture {
                        onImageTapped?(linkUrl)
                    }

            case .webView(_):
                // WebView 디스플레이 타입 (추후 구현)
                Text("WebView")
                    .frame(maxWidth: .infinity, maxHeight: 450)
            }

            // 버튼 영역 (오늘 하루 보지않기, 닫기 버튼)
            controller
        }
        .background(Color.black.opacity(0.7))
        .cornerRadius(16)
        .frame(maxWidth: contentWidth(sizeClass: horizontalSizeClass))
    }

    // 화면 크기에 따른 콘텐츠 너비 계산
    private func contentWidth(sizeClass: UserInterfaceSizeClass?) -> CGFloat {
        // 태블릿(regular): 최대 너비 360
        // 휴대폰(compact): 최대 너비 400
        sizeClass == .regular ? 360 : 400
    }
    
    private var controller: some View {

        HStack(spacing: 0) {
            // 왼쪽: 오늘 하루 보지 않기 버튼 (오늘 본 것으로 표시 + 닫기)
            Button(action: {
                onSkipToday?()
                onCloseTapped?()
            }) {
                Text("오늘 하루 보지 않기")
                    .font(.Btn2_b)
                    .foregroundColor(.gray300)
            }
            .padding(.horizontal, 20)
            .frame(height: 56)

            Spacer()

            // 오른쪽: 닫기 버튼 (그냥 닫기만)
            Button(action: {
                onCloseTapped?()
            }) {
                HStack(alignment: .center, spacing: 4) {
                    Text("닫기")
                        .font(.Btn2_b)
                        .foregroundColor(.gray300)

                    Image(systemName: "xmark")
                        .resizable()
                        .frame(width: 9.33, height: 9.33)
                        .foregroundColor(.gray400)
                        .padding(5.32)
                }
            }
            .padding(.horizontal, 20)
            .frame(height: 56)
        }
        .background(Color.gray900)
    }
}

#Preview {
    NoticePopupView(
        viewData: NoticePopupViewData(
            id: 1,
            title: "title",
            displayType: .image(imageUrl: "https://velog.velcdn.com/images/juh2/post/3a3dfa34-f767-414d-9a1e-bd7365bdcde2/image.png",
                                linkUrl: "")
        ),
        onImageTapped: { linkUrl in
            print("Tapped with URL: \(linkUrl)")
        },
        onCloseTapped: {
            print("Dismissed")
        }
    )
}
