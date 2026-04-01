//
//  APODResponse.swift
//  AstronomyApp
//
//  Created by Nicky Vo on 01/04/2026.
//

import Foundation

struct APODResponse: Codable {
    let date: String
    let title: String
    let explanation: String
    let url: String?
    let hdurl: String?
    let mediaType: String
    let copyright: String?
    let serviceVersion: String?
    
    enum CodingKeys: String, CodingKey {
        case date, title, explanation, url, hdurl, copyright
        case mediaType = "media_type"
        case serviceVersion = "service_version"
    }
    
    /// Returns the appropriate URL for display (HD if available, otherwise standard)
    var displayURL: URL? {
        if let hdURL = hdurl, !hdURL.isEmpty {
            return URL(string: hdURL)
        }
        if let standardURL = url, !standardURL.isEmpty {
            return URL(string: standardURL)
        }
        return nil
    }
    
    /// Returns the video URL if media type is video
    var videoURL: URL? {
        guard mediaType == "video" else { return nil }
        if let url = url, !url.isEmpty {
            return URL(string: url)
        }
        return nil
    }
    
    /// Checks if this APOD is a video
    var isVideo: Bool {
        mediaType == "video"
    }
}
