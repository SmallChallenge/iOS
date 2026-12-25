

//
//  NewYear5Template.swift
//  TimeStamp
//
//  Created by 임주희 on 12/8/26.
//


import SwiftUI

struct NewYear5Template: View, TemplateViewProtocol {
    let displayDate: Date
    let hasLogo: Bool


    var body: some View {
        VStack (alignment: .center){
            
           Image("newyear_start")
                .resizable()
                .frame(width: 252, height: 43)
                .padding(16)
            
            Spacer()
            
            HStack(alignment: .center, spacing: 20) {
                Image("newyear_sheep")
                    .resizable()
                    .frame(width: 75, height: 64)
                    .padding(.leading, 16)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("지금은 " + displayDate.toString(.koreanDate_yyyyM월d일))
                        .font(.dungGeunMo(.regular), size: 15)
                    Text(displayDate.toString(.koreaData_a_h시_m분, locale: .kr) + "이야.")
                        .font(.dungGeunMo(.regular), size: 15)
                    Text("올해도 열심히 해보자!")
                        .font(.dungGeunMo(.regular), size: 15)
                }
                .foregroundStyle(.gray50)
                
                Spacer()
                VStack {
                    Spacer()
                    Image("newyear_btn")
                }
                .padding(.trailing, 17)
                .padding(.bottom, 23)
                
            }
            .frame(maxWidth: .infinity)
            .frame(height: 92)
            .background{
                Rectangle()
                    .fill(.black)
            }
            
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(alignment: .topTrailing, content: {
            if hasLogo {
                FixelLogo()
                    .padding(.top, 22)
                    .padding(.trailing, 24)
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
                
                NewYear5Template(displayDate: Date(), hasLogo: true)
            }
            .aspectRatio(1, contentMode: .fit)
            
            ZStack {
                Image("sampleImage2")
                    .resizable()
                NewYear5Template(displayDate: Date(), hasLogo: false)
            }
            .aspectRatio(3/4, contentMode: .fit)
        }
    }
}
