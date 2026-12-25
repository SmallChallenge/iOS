//
//  Notice.swift
//  TimeStamp
//
//  Created by 임주희 on 12/25/26.
//

import Foundation

// MARK: - Notice Entity

struct Notice {
    let noticeId: Int
    let title: String
    let displayType: DisplayType
    let startAt: String
    let endAt: String

    enum DisplayType {
        case image(imageUrl: String, linkUrl: String)
        case webView(contentUrl: String)
    }
}

extension Notice {

    // 활성 공지사항 여부 확인
    var isActive: Bool {
        let now = Date()

        guard let startDate = startAt.toDate(.iso8601UTC),
              let endDate = endAt.toDate(.iso8601UTC) else {
            return false
        }

        return now >= startDate && now <= endDate
    }
}
