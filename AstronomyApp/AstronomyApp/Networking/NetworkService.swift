//
//  NetworkService.swift
//  AstronomyApp
//
//  Created by Nicky Vo on 01/04/2026.
//

import Foundation

protocol NetworkServiceProtocol {
    func fetchAPOD(date: String?, apiKey: String) async throws -> APODResponse
}

actor NetworkService: NetworkServiceProtocol {
    private let session: URLSession
    
    init(session: URLSession = .shared) {
        self.session = session
    }
    
    /// Fetches APOD data for a specific date
    /// - Parameters:
    ///   - date: Optional date in YYYY-MM-DD format. If nil, fetches today's APOD
    ///   - apiKey: NASA API key from https://api.nasa.gov
    /// - Returns: APODResponse containing APOD data
    func fetchAPOD(date: String? = nil, apiKey: String) async throws -> APODResponse {
        // Validate API key
        if apiKey.trimmingCharacters(in: .whitespaces).isEmpty {
            throw APODError.apiKeyInvalid
        }
        
        var urlComponents = URLComponents(string: Constants.nasaBaseURL)
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "api_key", value: apiKey)
        ]
        
        if let date = date {
            // Validate date format and range
            switch DateValidator.validateDateString(date) {
            case .failure(let error):
                throw error
            case .success:
                queryItems.append(URLQueryItem(name: "date", value: date))
            }
        }
        
        urlComponents?.queryItems = queryItems
        
        guard let url = urlComponents?.url else {
            throw APODError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.timeoutInterval = 30.0
        request.cachePolicy = .returnCacheDataElseLoad
        
        do {
            let (data, response) = try await session.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APODError.invalidResponse
            }
            
            // Handle HTTP status codes
            switch httpResponse.statusCode {
            case 200:
                break // Success
            case 400:
                throw APODError.invalidDate("Invalid date format")
            case 401, 403:
                throw APODError.apiKeyInvalid
            case 404:
                throw APODError.invalidDate("APOD not found for this date")
            case 429:
                throw APODError.rateLimited
            case 500...599:
                throw APODError.networkError(NSError(domain: "HTTP", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: "Server error"]))
            default:
                throw APODError.invalidResponse
            }
            
            guard !data.isEmpty else {
                throw APODError.noData
            }
            
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            
            do {
                let apodResponse = try decoder.decode(APODResponse.self, from: data)
                try apodResponse.validate()
                return apodResponse
            } catch let error as APODError {
                throw error
            } catch {
                throw APODError.decodingError(error)
            }
        } catch let error as APODError {
            throw error
        } catch {
            throw APODError.networkError(error)
        }
    }
    
    /// Downloads image data from URL with timeout
    /// - Parameters:
    ///   - url: The URL of the image to download
    /// - Returns: Image data as Data
    func downloadImage(from url: URL) async throws -> Data {
        var request = URLRequest(url: url)
        request.timeoutInterval = 30.0
        request.cachePolicy = .returnCacheDataElseLoad
        
        do {
            let (data, response) = try await session.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  (200...299).contains(httpResponse.statusCode) else {
                throw APODError.invalidResponse
            }
            
            guard !data.isEmpty else {
                throw APODError.noData
            }
            
            return data
        } catch {
            throw APODError.networkError(error)
        }
    }
}
