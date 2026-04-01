//
//  CacheManager.swift
//  AstronomyApp
//
//  Created by Nicky Vo on 01/04/2026.
//

import CoreData
import Foundation

actor CacheManager {
    private let persistenceController: PersistenceController
    
    init(persistenceController: PersistenceController = .shared) {
        self.persistenceController = persistenceController
    }
    
    // MARK: - Cache Operations
    
    /// Saves APOD response to cache
    func saveAPOD(_ response: APODResponse) throws {
        let context = persistenceController.container.newBackgroundContext()
        context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        
        try context.performAndWait {
            // Check if APOD for this date already exists
            let fetchRequest = NSFetchRequest<APODItem>(entityName: "APODItem")
            fetchRequest.predicate = NSPredicate(format: "date == %@", response.date)
            
            let existingItems = try context.fetch(fetchRequest)
            
            let item: APODItem
            if let existingItem = existingItems.first {
                item = existingItem
            } else {
                item = APODItem(context: context)
            }
            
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
            
            try context.save()
        }
    }
    
    /// Saves image data for an APOD
    func saveImageData(_ data: Data, for date: String) throws {
        let context = persistenceController.container.newBackgroundContext()
        context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        
        try context.performAndWait {
            let fetchRequest = NSFetchRequest<APODItem>(entityName: "APODItem")
            fetchRequest.predicate = NSPredicate(format: "date == %@", date)
            
            guard let item = try context.fetch(fetchRequest).first else {
                throw APODError.noData
            }
            
            item.imageData = data
            try context.save()
        }
    }
    
    /// Loads cached APOD for a specific date
    func loadAPOD(for date: String) throws -> APODResponse? {
        let context = persistenceController.container.viewContext
        
        let fetchRequest = NSFetchRequest<APODItem>(entityName: "APODItem")
        fetchRequest.predicate = NSPredicate(format: "date == %@", date)
        
        guard let cachedItem = try context.fetch(fetchRequest).first else {
            return nil
        }
        
        return cachedItem.toAPODResponse()
    }
    
    /// Loads cached image data for a specific date
    func loadImageData(for date: String) throws -> Data? {
        let context = persistenceController.container.viewContext
        
        let fetchRequest = NSFetchRequest<APODItem>(entityName: "APODItem")
        fetchRequest.predicate = NSPredicate(format: "date == %@", date)
        
        guard let cachedItem = try context.fetch(fetchRequest).first else {
            return nil
        }
        
        return cachedItem.imageData
    }
    
    /// Loads the most recently cached APOD
    func loadLatestCachedAPOD() throws -> APODResponse? {
        let context = persistenceController.container.viewContext
        
        let fetchRequest = NSFetchRequest<APODItem>(entityName: "APODItem")
        fetchRequest.sortDescriptors = [NSSortDescriptor(keyPath: \APODItem.cachedAt, ascending: false)]
        fetchRequest.fetchLimit = 1
        
        guard let latestItem = try context.fetch(fetchRequest).first else {
            return nil
        }
        
        return latestItem.toAPODResponse()
    }
    
    /// Loads the most recently cached APOD with image data
    func loadLatestCachedAPODWithImage() throws -> (response: APODResponse, imageData: Data?)? {
        let context = persistenceController.container.viewContext
        
        let fetchRequest = NSFetchRequest<APODItem>(entityName: "APODItem")
        fetchRequest.sortDescriptors = [NSSortDescriptor(keyPath: \APODItem.cachedAt, ascending: false)]
        fetchRequest.fetchLimit = 1
        
        guard let latestItem = try context.fetch(fetchRequest).first else {
            return nil
        }
        
        return (latestItem.toAPODResponse(), latestItem.imageData)
    }
    
    /// Clears old cached APODs (older than specified days)
    func clearOldCache(olderThanDays days: Int = Constants.cacheExpirationDays) throws {
        let context = persistenceController.container.newBackgroundContext()
        context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        
        try context.performAndWait {
            let threshold = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
            
            let deleteFetch = NSFetchRequest<NSFetchRequestResult>(entityName: "APODItem")
            deleteFetch.predicate = NSPredicate(format: "cachedAt < %@", threshold as NSDate)
            let deleteRequest = NSBatchDeleteRequest(fetchRequest: deleteFetch)
            deleteRequest.resultType = .resultTypeCount
            
            try context.execute(deleteRequest)
            try context.save()
        }
    }
    
    /// Clears all cached APODs
    func clearAllCache() throws {
        let context = persistenceController.container.newBackgroundContext()
        context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        
        try context.performAndWait {
            let deleteFetch = NSFetchRequest<NSFetchRequestResult>(entityName: "APODItem")
            let deleteRequest = NSBatchDeleteRequest(fetchRequest: deleteFetch)
            
            try context.execute(deleteRequest)
            try context.save()
        }
    }
}
