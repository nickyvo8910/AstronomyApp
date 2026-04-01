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
    case invalidDate(String?)
    case dateOutOfRange
    case noData
    case missingRequiredField(String)
    case apiKeyInvalid
    case rateLimited
    case unknown(String?)
    
    var errorDescription: String? {
        switch self {
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .invalidURL:
            return "Invalid URL provided"
        case .invalidResponse:
            return "Invalid response from server"
        case .decodingError(let error):
            return "Failed to parse data: \(error.localizedDescription)"
        case .invalidDate(let reason):
            return "Invalid date\(reason.map { ": \($0)" } ?? "")"
        case .dateOutOfRange:
            return "Date is outside APOD availability range"
        case .noData:
            return "No data received from server"
        case .missingRequiredField(let field):
            return "Missing required field: \(field)"
        case .apiKeyInvalid:
            return "API key is invalid or not configured"
        case .rateLimited:
            return "Too many requests. Please wait a moment and try again"
        case .unknown(let message):
            return message ?? "An unknown error occurred"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .networkError:
            return "Check your internet connection and try again"
        case .invalidDate, .dateOutOfRange:
            return "Select a date from June 16, 1995 onwards"
        case .apiKeyInvalid:
            return "Configure a valid NASA API key"
        case .rateLimited:
            return "Wait a moment before requesting again"
        default:
            return "Try again later"
        }
    }
}
