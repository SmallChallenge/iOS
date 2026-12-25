//
//  NoticeDTO.swift
//  TimeStamp
//
//  Created by 임주희 on 12/25/26.
//

import Foundation


struct NoticesDto: Codable {
    let notices: [NoticeDto]
}

struct NoticeDto: Codable {
    let noticeId: Int
    let title: String
    let displayType: String
    let contentUrl: String?
    let imageUrl: String?
    let linkUrl: String?
    let startAt: String
    let endAt: String
}

// MARK: - DTO to Entity

extension NoticeDto {
    func toEntity() -> Notice? {
        let displayTypeEnum: Notice.DisplayType

        switch displayType {
        case "IMAGE":
            guard let imageUrl = imageUrl, let linkUrl = linkUrl else { return nil }
            displayTypeEnum = .image(imageUrl: imageUrl, linkUrl: linkUrl)
            
        case "WEBVIEW":
            guard let contentUrl = contentUrl else { return nil }
            displayTypeEnum = .webView(contentUrl: contentUrl)
        default:
            return nil
        }

        return Notice(
            noticeId: noticeId,
            title: title,
            displayType: displayTypeEnum,
            startAt: startAt,
            endAt: endAt
        )
    }
}
