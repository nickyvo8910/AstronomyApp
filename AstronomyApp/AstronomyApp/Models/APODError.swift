//
//  APODError.swift
//  AstronomyApp
//
//  Created by Nicky Vo on 01/04/2026.
//

import Foundation

enum APODError: LocalizedError {
    case networkError(Error)
    case invalidURL
    case invalidResponse
    case decodingError(Error)
    case invalidDate
    case noData
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .invalidURL:
            return "Invalid URL provided"
        case .invalidResponse:
            return "Invalid response from server"
        case .decodingError:
            return "Failed to parse data from server"
        case .invalidDate:
            return "Invalid date. APOD is available from June 16, 1995 onwards"
        case .noData:
            return "No data received from server"
        case .unknown:
            return "An unknown error occurred"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .networkError:
            return "Please check your internet connection and try again"
        case .invalidDate:
            return "Please select a date from June 16, 1995 onwards"
        default:
            return "Please try again later"
        }
    }
}
