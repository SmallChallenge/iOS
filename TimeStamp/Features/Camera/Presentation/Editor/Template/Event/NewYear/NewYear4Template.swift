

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
        VStack (alignment: .center){
            
            VStack(alignment: .center, spacing: -4) {
                Text("Happy New Year")
                    .font(.neurimboGothic, size: 30, trackingPercent: 0.01)
                    .foregroundStyle(Color.gray50)
                
                Text(displayDate.toString(.yyyy))
                    .font(.neurimboGothic, size: 60, trackingPercent: 0.03)
                    .foregroundStyle(Color.gray50)
                
            }
            .padding(.top, 30)
            .overlay(alignment: .topTrailing) {
                Image("newyear_star")
                    .offset(x: 46, y: 11)
                
            }
            .overlay(alignment: .bottomLeading) {
                Image("newyear_star2")
                    .offset(x: -46, y: -17)
            }
            
            Spacer()
            
            
            Text( displayDate.toString(.koreaDate_M월d일h시m분))
                .font(.neurimboGothic, size: 22, trackingPercent: -0.01)
                .foregroundStyle(Color.gray50)
                .padding(.bottom, 24)
                
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(alignment: .bottomTrailing, content: {
            if hasLogo {
                NewYearLogo()
                    .padding(16)
            }
        })
        
        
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
