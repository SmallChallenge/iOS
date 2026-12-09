//
//  NewYear1Template.swift
//  TimeStamp
//
//  Created by 임주희 on 12/8/26.
//


import SwiftUI

struct NewYear1Template: View, TemplateViewProtocol {
    let displayDate: Date
    let hasLogo: Bool


    var body: some View {
        VStack (alignment: .center){
            
            Text( "happy " + displayDate.toString(.yyyy))
                .font(.meongiWhite, size: 60)
                .foregroundStyle(Color.gray50)
            
            Spacer()
            
            Text( displayDate.toString(.MMM_d_HH_mm))
                .font(.meongiWhite, size: 40)
                .foregroundStyle(Color.gray50)
                
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(alignment: .bottomTrailing, content: {
            if hasLogo {
                TimeStampWhiteLogo()
            }
        })
        .padding(16)
        
    }

    private var strokeOffsets: [(x: CGFloat, y: CGFloat)] {
        [
            (x: 1.2, y: 0),
            (x: -1.2, y: 0),
            (x: 0, y: 1.2),
            (x: 0, y: -1.2)
        ]
    }
}

#Preview {
    ScrollView {
        VStack {
            ZStack {
                Image("sampleImage")
                    .resizable()
                
                NewYear1Template(displayDate: Date(), hasLogo: true)
            }
            .aspectRatio(1, contentMode: .fit)
            
            ZStack {
                Image("sampleImage2")
                    .resizable()
                NewYear1Template(displayDate: Date(), hasLogo: false)
            }
            .aspectRatio(3/4, contentMode: .fit)
        }
    }
}
