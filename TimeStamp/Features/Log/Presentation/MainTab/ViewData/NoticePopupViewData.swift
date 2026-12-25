//
//  NoticePopupViewData.swift
//  TimeStamp
//
//  Created by 임주희 on 12/25/26.
//


import Foundation

struct NoticePopupViewData {
    let id: Int
    let title: String
    let displayType: DisplayType
    
    enum DisplayType {
        case image(imageUrl:String, linkUrl: String )
        case webView(contentUrl: String)
    }
}
