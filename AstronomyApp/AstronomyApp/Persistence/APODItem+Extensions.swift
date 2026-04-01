//
//  APODItem+Extensions.swift
//  AstronomyApp
//
//  Created by Nicky Vo on 01/04/2026.
//

import CoreData

extension APODItem {
    /// Creates an APODItem from an APODResponse
    static func from(_ response: APODResponse, in context: NSManagedObjectContext) -> APODItem {
        let item = APODItem(context: context)
        item.date = response.date
        item.title = response.title
        item.explanation = response.explanation
        item.mediaType = response.mediaType
        item.copyright = response.copyright
        item.isVideo = response.isVideo
        
        if let displayURL = response.displayURL {
            item.imageUrl = displayURL.absoluteString
        }
        
        if let videoURL = response.videoURL {
            item.videoUrl = videoURL.absoluteString
        }
        
        item.cachedAt = Date()
        
        return item
    }
    
    /// Converts APODItem back to APODResponse (without image data)
    func toAPODResponse() -> APODResponse {
        return APODResponse(
            date: date ?? Date().formatted(date: .numeric, time: .omitted),
            title: title ?? "Unknown",
            explanation: explanation ?? "",
            url: imageUrl,
            hdurl: imageUrl,
            mediaType: mediaType ?? "image",
            copyright: copyright,
            serviceVersion: nil
        )
    }
}
