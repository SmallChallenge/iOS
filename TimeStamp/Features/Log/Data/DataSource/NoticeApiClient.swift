//
//  NoticeApiClient.swift
//  TimeStamp
//
//  Created by 임주희 on 12/25/26.
//

import Foundation
import Alamofire

enum NoticeRouter {
    case getActiveNotices
}

extension NoticeRouter: Router {
    public var baseURL: URL {
        URL(string: NetworkConfig.baseURL)!
    }

    public var path: String {
        switch self {
        case .getActiveNotices:
            return "api/v1/notices/active"
        }
    }

    public var method: HTTPMethod {
        switch self {
        case .getActiveNotices:
            return .get
        }
    }

    public var parameters: Parameters? {
        switch self {
        case .getActiveNotices:
            return ["platform": "iOS"]
        }
    }

    public var headers: HTTPHeaders? {
        return nil
    }

    public var encoding: Encoding? {
        return .url
    }
}


// MARK: - API Client Protocol

protocol NoticeApiClientProtocol {
    func fetchActiveNotices() async -> Result<NoticesDto, NetworkError>
}

// MARK: - API Client

class NoticeApiClient: ApiClient<NoticeRouter>, NoticeApiClientProtocol {
    func fetchActiveNotices() async -> Result<NoticesDto, NetworkError> {
        return await request(.getActiveNotices)
    }
}
