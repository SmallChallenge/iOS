
//
//  NewYear3Template.swift
//  TimeStamp
//
//  Created by 임주희 on 12/8/26.
//


import SwiftUI

struct NewYear3Template: View, TemplateViewProtocol {
    let displayDate: Date
    let hasLogo: Bool


    var body: some View {
        VStack (alignment: .center){
            
            HStack(alignment: .center, spacing: 0) {
                Spacer()
                
                VStack(alignment: .center, spacing: 7) {
                    Text(displayDate.toString(.yyyy)+"년")
                        .font(.pretendard(.regular), size: 12, trackingPercent: -0.02)
                    
                    Text("못할 것도 없지")
                        .font(.bookkMyungjo(.bold), size: 20)
                }
                .padding(.vertical, 11)
                .padding(.horizontal, 42)
                .background(Color.gray50)
                .border(.gray900, width: 2)
            }
            .padding(24)
            
            Spacer()
            
            HStack(alignment: .bottom, spacing: 0) {
                
                
                VStack(alignment: .center, spacing: 7) {
                    Text(displayDate.toString(.koreaDate_M월d일_a_h시m분, locale: .kr))
                        .font(.pretendard(.regular), size: 15, trackingPercent: -0.02)
                   
                }
                .padding(.vertical, 12)
                .padding(.horizontal, 16)
                .background(Color.gray50)
                .border(.gray900, width: 2)
                
                Spacer()
                
                if hasLogo {
                    NewYearLogo()
                        
                }
                
                
            }
            .padding(16)
          
                
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
//        .overlay(alignment: .bottomTrailing, content: {
//            if hasLogo {
//                NewYearLogo()
//                    .padding(16)
//            }
//        })
        
        
    }
}

#Preview {
    ScrollView {
        VStack {
            ZStack {
                Image("sampleImage")
                    .resizable()
                
                NewYear3Template(displayDate: Date(), hasLogo: true)
            }
            .aspectRatio(1, contentMode: .fit)
            
            ZStack {
                Image("sampleImage2")
                    .resizable()
                NewYear3Template(displayDate: Date(), hasLogo: false)
            }
            .aspectRatio(3/4, contentMode: .fit)
        }
    }
}
