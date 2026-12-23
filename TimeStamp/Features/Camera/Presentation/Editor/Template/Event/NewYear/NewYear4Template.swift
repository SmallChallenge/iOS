

//
//  NewYear4Template.swift
//  TimeStamp
//
//  Created by 임주희 on 12/8/26.
//


import SwiftUI

struct NewYear4Template: View, TemplateViewProtocol {
    let displayDate: Date
    let hasLogo: Bool


    var body: some View {
        ZStack (alignment: .bottom){
            
            VStack(alignment: .center, spacing: -12) {
                
                Spacer()
                
                OutlinedText(
                    text: displayDate.toString(.yyyy),
                    font: AppFont.gumiRomance.font(size: 90),
                    color: .white,
                    lineWidth: 4)
                .background(alignment: .topTrailing) {
                    if hasLogo {
                        HiddenLogo()
                            .offset(x: -16, y: -14)
                    }
                }
                
                OutlinedText(
                    text: "Happy New Year",
                    font: AppFont.gumiRomance.font(size: 32),
                    color: .white,
                    lineWidth: 3)
                
                Spacer()
            }
            
            OutlinedText(
                text: displayDate.toString(.yyyyMMddahhmm).lowercased(),
                font: AppFont.gumiRomance.font(size: 14),
                color: .white,
                lineWidth: 3)
            .padding(20)
            
            
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    struct OutlinedText: View {
        let text: String
        let font: Font
        let color: Color
        let lineWidth: CGFloat
        
        init(text: String, font: Font, color: Color, lineWidth: CGFloat) {
            self.text = text
            self.font = font
            self.color = color
            self.lineWidth = lineWidth
        }

        var body: some View {
            ZStack {
                // 글자를 16방향으로 밀어 테두리 두께를 만듦
                ForEach(0..<16, id: \.self) { index in
                    let angle = CGFloat(index) / 16 * 2 * .pi
                    Text(text)
                        .foregroundColor(color)
                        .offset(x: cos(angle) * lineWidth, y: sin(angle) * lineWidth)
                }

                // 원래 글자 모양만큼 뚫어서 속을 비움
                Text(text)
                    .foregroundColor(.black)
                    .blendMode(.destinationOut)
            }
            .font(font)
            .compositingGroup() // 뒤쪽 배경까지 뚫리지 않게 함
            .padding(lineWidth)
            // VoiceOver가 한 번만 읽게 함
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(text)
        }
    }
}

#Preview {
    ScrollView {
        VStack {
            ZStack {
                Image("sampleImage")
                    .resizable()
                
                NewYear4Template(displayDate: Date(), hasLogo: true)
            }
            .aspectRatio(1, contentMode: .fit)
            
            ZStack {
                Image("sampleImage2")
                    .resizable()
                NewYear4Template(displayDate: Date(), hasLogo: false)
            }
            .aspectRatio(3/4, contentMode: .fit)
        }
    }
}
