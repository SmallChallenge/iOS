//
//  CameraScreen.swift
//  TimeStamp
//
//  Created by 임주희 on 11/22/26.
//


import SwiftUI
import AVFoundation

struct CameraScreen: View {
    @ObservedObject private var viewModel: CameraViewModel
    @Binding private var aspectRatio: CameraAspectRatio

    
    init(viewModel: CameraViewModel, aspectRatio: Binding<CameraAspectRatio>) {
        self.viewModel = viewModel
        self._aspectRatio = aspectRatio
    }

    var body: some View {
        CameraPreviewView(session: viewModel.session)
            .aspectRatio(3/4, contentMode: .fit)
            .overlay {
                GeometryReader { geo in
                    let maskHeight = aspectRatio == .square ? (geo.size.height - geo.size.width) / 2 : 0

                    VStack(spacing: 0) {
                        Color.gray900.opacity(0.6).frame(height: maskHeight)
                        Spacer()
                        Color.gray900.opacity(0.6).frame(height: maskHeight)
                    }
                    .animation(.easeInOut(duration: 0.2), value: aspectRatio)
                }
                .allowsHitTesting(false)
            }
            .pinchZoom(currentZoom: viewModel.displayZoom) { zoom in
                viewModel.setDisplayZoom(zoom)
            }
            .overlay(alignment: .trailing) {
                AspectRatioButton(aspectRatio: $aspectRatio)
                    .padding(.trailing, 8)
            }
    }
}



