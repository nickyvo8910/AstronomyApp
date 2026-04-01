//
//  AppConfig.swift
//  AstronomyApp
//
//  Created by Nicky Vo on 01/04/2026.
//

import Foundation

/// Centralized configuration for the app, including sensitive API keys
struct AppConfig {
    // NASA APOD API Configuration
    static let nasaAPIKey = "fQ8DrikBM1D75AAB51qbRcHQQeYnveo4PhxYMh0c"
    static let nasaBaseURL = "https://api.nasa.gov/planetary/apod"
    
    // Date Constants
    static let apodStartDate = "1995-06-16"
    static let apodStartDateFormatted = ISO8601DateFormatter().string(from: Date(timeIntervalSince1970: 803678400)) // June 16, 1995
    
    // Cache Configuration
    static let cacheExpirationDays = 30
    static let imageMemoryCacheSize = 100 * 1024 * 1024 // 100 MB
    
    // Network Configuration
    static let networkTimeoutInterval: TimeInterval = 30.0
    static let maxRetries = 3
}
