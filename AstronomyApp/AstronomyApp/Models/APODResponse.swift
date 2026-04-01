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
    
    /// Validates that all required fields are present and non-empty
    func validate() throws {
        if date.trimmingCharacters(in: .whitespaces).isEmpty {
            throw APODError.missingRequiredField("date")
        }
        if title.trimmingCharacters(in: .whitespaces).isEmpty {
            throw APODError.missingRequiredField("title")
        }
        if mediaType.trimmingCharacters(in: .whitespaces).isEmpty {
            throw APODError.missingRequiredField("media_type")
        }
        if !isVideo && url?.trimmingCharacters(in: .whitespaces).isEmpty != false {
            throw APODError.missingRequiredField("url for image")
        }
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
