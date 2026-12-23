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
            
            Text( displayDate.toString(.MMM_d_HH__mm))
                .font(.meongiWhite, size: 40, trackingPercent: -0.06)
                .foregroundStyle(Color.gray50)
                
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(alignment: .bottomTrailing, content: {
            if hasLogo {
                NewYearLogo()
                    .border(.red)
            }
        })
        .padding(16)
        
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
