//
//  APODViewModel.swift
//  AstronomyApp
//
//  Created by Nicky Vo on 01/04/2026.
//

import Foundation
import Combine

@MainActor
class APODViewModel: ObservableObject {
    @Published var currentAPOD: APODResponse?
    @Published var isLoading = false
    @Published var error: APODError?
    @Published var imageData: Data?
    
    private let networkService: NetworkService
    private let cacheManager: CacheManager
    private let apiKey: String
    
    init(
        networkService: NetworkService = NetworkService(),
        cacheManager: CacheManager = CacheManager(),
        apiKey: String = AppConfig.nasaAPIKey
    ) {
        self.networkService = networkService
        self.cacheManager = cacheManager
        self.apiKey = apiKey
    }
    
    // MARK: - Public Methods
    
    /// Loads APOD for today
    func loadCurrentAPOD() {
        loadAPOD(for: Date().formatted(date: .numeric, time: .omitted))
    }
    
    /// Loads APOD for a specific date
    func loadAPOD(for dateString: String) {
        isLoading = true
        error = nil
        imageData = nil
        
        Task {
            do {
                // Try to fetch from network
                let apodResponse = try await networkService.fetchAPOD(date: dateString, apiKey: apiKey)
                
                // Save to cache
                try await cacheManager.saveAPOD(apodResponse)
                
                // Download and cache image if not a video
                if !apodResponse.isVideo, let imageURL = apodResponse.displayURL {
                    do {
                        let imageData = try await networkService.downloadImage(from: imageURL)
                        try await cacheManager.saveImageData(imageData, for: dateString)
                        self.imageData = imageData
                    } catch {
                        // Image download failed, but APOD data is still valid
                        print("Failed to download image: \(error)")
                    }
                }
                
                self.currentAPOD = apodResponse
                self.isLoading = false
                
            } catch let error as APODError {
                // Network request failed, try to load from cache
                await loadFromCache(for: dateString, error: error)
            } catch {
                // Unknown error
                await loadFromCache(for: dateString, error: .unknown("\(error)"))
            }
        }
    }
    
    /// Clears the cache
    func clearCache() {
        Task {
            do {
                try await cacheManager.clearAllCache()
                self.currentAPOD = nil
                self.imageData = nil
                self.error = nil
            } catch {
                self.error = .unknown("\(error)")
            }
        }
    }
    
    // MARK: - Private Methods
    
    private func loadFromCache(for dateString: String, error networkError: APODError) async {
        do {
            if let cachedAPOD = try await cacheManager.loadAPOD(for: dateString) {
                self.currentAPOD = cachedAPOD
                
                // Try to load cached image
                if let imageData = try await cacheManager.loadImageData(for: dateString) {
                    self.imageData = imageData
                }
                
                // Set error to indicate network failure but cache was used
                self.error = .networkError(NSError(domain: "Cache", code: 0, userInfo: [NSLocalizedDescriptionKey: "Using cached data. Network unavailable."]))
            } else {
                // No cache available
                self.error = networkError
            }
        } catch {
            self.error = networkError
        }
        
        self.isLoading = false
    }
}
