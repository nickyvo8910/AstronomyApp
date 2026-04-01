//
//  Persistence.swift
//  AstronomyApp
//
//  Created by Nicky Vo on 01/04/2026.
//

import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    @MainActor
    static let preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext
        
        // Create sample APOD for preview
        let sampleAPOD = APODResponse(
            date: "2024-04-01",
            title: "Sample APOD",
            explanation: "This is a sample astronomy picture for preview purposes.",
            url: "https://apod.nasa.gov/apod/image/2404/M101_CFHT.jpg",
            hdurl: "https://apod.nasa.gov/apod/hires/image/2404/M101_CFHT.jpg",
            mediaType: "image",
            copyright: "Sample Copyright",
            serviceVersion: nil
        )
        
        let apodItem = APODItem.from(sampleAPOD, in: viewContext)
        
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        return result
    }()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "AstronomyApp")
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.

                /*
                 Typical reasons for an error here include:
                 * The parent directory does not exist, cannot be created, or disallows writing.
                 * The persistent store is not accessible, due to permissions or data protection when the device is locked.
                 * The device is out of space.
                 * The store could not be migrated to the current model version.
                 Check the error message to determine what the actual problem was.
                 */
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
}
