//
//  APODError+Extensions.swift
//  AstronomyApp
//
//  Created by Nicky Vo on 04/04/2026.
//

import Foundation

extension APODError {
    /// Network-specific errors
    enum Network: Error, LocalizedError {
        case apiKeyInvalid
        case invalidURL
        case invalidResponse
        case httpError(Int, String?)
        case noData
        case timeout
        case rateLimited
        case decodingFailed(String)
        case connectionFailed(String)
        
        var errorDescription: String? {
            switch self {
            case .apiKeyInvalid:
                return "Invalid or missing API key"
            case .invalidURL:
                return "Invalid request URL"
            case .invalidResponse:
                return "Invalid server response"
            case .httpError(let code, let message):
                return "HTTP \(code): \(message ?? "Unknown")"
            case .noData:
                return "No data received"
            case .timeout:
                return "Request timed out"
            case .rateLimited:
                return "Rate limit exceeded"
            case .decodingFailed(let detail):
                return "Failed to decode: \(detail)"
            case .connectionFailed(let detail):
                return "Connection failed: \(detail)"
            }
        }
    }
    
    /// Cache-specific errors
    enum Cache: Error, LocalizedError {
        case notFound
        case saveFailed(String)
        case loadFailed(String)
        
        var errorDescription: String? {
            switch self {
            case .notFound:
                return "Data not in cache"
            case .saveFailed(let detail):
                return "Cache save failed: \(detail)"
            case .loadFailed(let detail):
                return "Cache load failed: \(detail)"
            }
        }
    }
}
