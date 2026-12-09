//
//  TemplateStyleViewData.swift
//  TimeStamp
//
//  Created by Claude on 12/28/25.
//

import Foundation

/// 템플릿 스타일 ViewData (Presentation Layer)
enum TemplateStyleViewData: CaseIterable {
    // 즐겨찾기
    case favorite
    
    // 이벤트 카테고리
    case event_new_year
    
    // 기본 카테고리: 깔끔,강조,재미,픽셀
    case minimal
    case accent
    case fun
    case fixel
    
    

    var name: String {
        switch self {
        case .favorite: return "★ " // "즐겨찾기"
        case .minimal: return "깔끔"
        case .accent:  return "강조"
        case .fun: return "재미"
        case .fixel: return "픽셀"
        case .event_new_year: return "새해"
        }
    }
    
//    var enName: String {
//        switch self {
//        case .favorite: return "favorite"
//        case .minimal: return "minimal"
//        case .accent:  return "accent"
//        case .fun: return "fun"
//        case .fixel: return "fixel"
//            
//        case .event_new_year: return "new_year"
//
//        }
//    }

    /// ViewData와 Domain 직접 비교
    static func == (lhs: TemplateStyleViewData, rhs: TemplateStyle) -> Bool {
        switch (lhs, rhs) {
        case (.minimal, .minimal): return true
        case (.accent, .accent): return true
        case (.fun, .fun): return true
        case (.fixel, .fixel): return true
        case (.event_new_year, .event_new_year): return true
        default: return false
        }
    }

    static func == (lhs: TemplateStyle, rhs: TemplateStyleViewData) -> Bool {
        (rhs == lhs)
    }
}
