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

    @State private var zoomAtGestureStart: CGFloat = 1.0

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
            .pinchZoom(
                currentZoom: viewModel.displayZoom,
                message: String(format: "%.1fx", viewModel.displayZoom)
            ) { zoom in
                viewModel.setDisplayZoom(zoom)
            }
            .overlay(alignment: .bottom, content: {
                zoomButtons
            })
            .overlay(alignment: .trailing) {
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
                    .padding(.trailing, 8)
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
                    Text(Zoomlabel(for: option))
                        .font(.Caption)
                        .foregroundStyle(isSelected(zoom: option) ? .yellow : .white)
                        .frame(width: 40, height: 40)
                        .background(.black.opacity(0.5), in: Circle())
                }
            }
        }
        .padding(.bottom, 10)
    }

    private func Zoomlabel(for value: CGFloat) -> String {
        value == value.rounded() ? "\(Int(value))x" : String(format: "%.1fx", value)
    }

    private func isSelected(zoom option: CGFloat) -> Bool {
        abs(viewModel.displayZoom - option) < 0.05
    }
}
