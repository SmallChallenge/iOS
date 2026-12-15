//
//  AspectRatioButton.swift
//  TimeStamp
//
//  Created by 임주희 on 12/15/26.
//

import SwiftUI

// 비율 버튼 ([]1:1) or ([]3:4)
struct AspectRatioButton: View {
    @Binding private var aspectRatio: CameraAspectRatio
    init(aspectRatio: Binding<CameraAspectRatio>) {
        self._aspectRatio = aspectRatio
    }
    
    var body: some View {
        Button {
            aspectRatio.toggle()
        } label: {
            ZStack(alignment: .center) {
                Capsule()
                    .frame(width: 72, height: 36, alignment: .center)
                    .foregroundStyle(Color.black.opacity(0.5))

                HStack(alignment: .center, spacing: 6){
                    Image("square_focus")
                        .frame(width: 20, height: 20)

                    Text(aspectRatio.toggled.title)
                        .font(.pretendard(.medium), size: 14)
                        .dynamicTypeSize(.large)
                        .foregroundStyle(.gray50)
                        .frame(width: 22, alignment: .center)
                }
            }
            .animation(nil, value: aspectRatio)
        }
    }
}
