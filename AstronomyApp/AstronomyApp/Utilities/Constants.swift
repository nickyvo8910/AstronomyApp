//
//  Constants.swift
//  AstronomyApp
//
//  Created by Nicky Vo on 01/04/2026.
//

import Foundation

struct Constants {
    // Use AppConfig for sensitive values
    static let nasaAPIKey = AppConfig.nasaAPIKey
    static let nasaBaseURL = AppConfig.nasaBaseURL
    
    // Date Constants
    static let apodStartDate = AppConfig.apodStartDate
    
    // Cache Configuration
    static let cacheExpirationDays = AppConfig.cacheExpirationDays
    static let imageMemoryCacheSize = AppConfig.imageMemoryCacheSize
}
