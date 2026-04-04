//
//  AppConfig.swift
//  AstronomyApp
//
//  Created by Nicky Vo on 01/04/2026.
//

import Foundation

/// Centralized configuration for the app
struct AppConfig {
    // NASA APOD API Configuration
    /// Get API key from build settings or environment - default is placeholder for development
    static let nasaAPIKey: String = {
        // First, try to get from Info.plist (set via build settings)
        if let key = Bundle.main.infoDictionary?["NASA_API_KEY"] as? String,
           !key.isEmpty {
            return key
        }
        
        // Fall back to environment variable
        if let key = ProcessInfo.processInfo.environment["NASA_API_KEY"],
           !key.isEmpty {
            return key
        }
        
        // For development/testing, use placeholder
        return "DEMO_KEY"
    }()
    
    static let nasaBaseURL = "https://api.nasa.gov/planetary/apod"
    
    // Date Constants
    static let apodStartDate = "1995-06-16"
    static let apodStartDateFormatted = ISO8601DateFormatter().string(from: Date(timeIntervalSince1970: 803678400))
    
    // Cache Configuration
    static let cacheExpirationDays = 30
    static let imageMemoryCacheSize = 100 * 1024 * 1024
    
    // Network Configuration
    static let networkTimeoutInterval: TimeInterval = 30.0
    static let maxRetries = 3
}
