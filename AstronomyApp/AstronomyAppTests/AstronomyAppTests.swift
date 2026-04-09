//
//  AstronomyAppTests.swift
//  AstronomyAppTests
//
//  Created by Nicky Vo on 01/04/2026.
//

import Foundation
import Testing
@testable import AstronomyApp

struct APODResponseTests {
    
    @Test func imageDisplayURLPreference() {
        let response = APODResponse(
            date: "2025-04-09",
            title: "Test",
            explanation: "Test",
            url: "https://example.com/image.jpg",
            hdurl: "https://example.com/image-hd.jpg",
            mediaType: "image",
            copyright: nil,
            serviceVersion: nil
        )
        
        #expect(response.displayURL == URL(string: "https://example.com/image-hd.jpg"))
        #expect(response.isVideo == false)
    }
    
    @Test func imageFallbackToUrl() {
        let response = APODResponse(
            date: "2025-04-09",
            title: "Test",
            explanation: "Test",
            url: "https://example.com/image.jpg",
            hdurl: nil,
            mediaType: "image",
            copyright: nil,
            serviceVersion: nil
        )
        
        #expect(response.displayURL == URL(string: "https://example.com/image.jpg"))
    }
    
    @Test func videoDetection() {
        let response = APODResponse(
            date: "2025-04-09",
            title: "Test Video",
            explanation: "Test",
            url: "https://www.youtube.com/embed/abc123",
            hdurl: nil,
            mediaType: "video",
            copyright: nil,
            serviceVersion: nil
        )
        
        #expect(response.isVideo == true)
        #expect(response.videoURL == URL(string: "https://www.youtube.com/embed/abc123"))
    }
    
    @Test func copyrightAttributeStored() {
        let response = APODResponse(
            date: "2025-04-09",
            title: "Test",
            explanation: "Test",
            url: "https://example.com/image.jpg",
            hdurl: nil,
            mediaType: "image",
            copyright: "© 2025 NASA",
            serviceVersion: nil
        )
        
        #expect(response.copyright == "© 2025 NASA")
    }
    
    @Test func validateRequiredFields() throws {
        let validResponse = APODResponse(
            date: "2025-04-09",
            title: "Test",
            explanation: "Test explanation",
            url: "https://example.com/image.jpg",
            hdurl: nil,
            mediaType: "image",
            copyright: nil,
            serviceVersion: nil
        )
        
        try validResponse.validate()
    }
    
    @Test func validateThrowsOnMissingDate() {
        let response = APODResponse(
            date: "",
            title: "Test",
            explanation: "Test",
            url: "https://example.com/image.jpg",
            hdurl: nil,
            mediaType: "image",
            copyright: nil,
            serviceVersion: nil
        )
        
        #expect(throws: APODError.self) {
            try response.validate()
        }
    }
    
    @Test func validateThrowsOnMissingTitle() {
        let response = APODResponse(
            date: "2025-04-09",
            title: "",
            explanation: "Test",
            url: "https://example.com/image.jpg",
            hdurl: nil,
            mediaType: "image",
            copyright: nil,
            serviceVersion: nil
        )
        
        #expect(throws: APODError.self) {
            try response.validate()
        }
    }
}

struct DateValidatorTests {
    
    @Test func formatDateProducesValidFormat() {
        let date = Date(timeIntervalSince1970: 1712688000)
        let formatted = DateValidator.formatDate(date)
        
        #expect(formatted.count == 10)
        #expect(formatted.contains("-"))
    }
    
    @Test func validateValidDateFormat() {
        let result = DateValidator.validateDateString("2025-04-09")
        
        if case .success = result {
            #expect(true)
        } else {
            #expect(false)
        }
    }
    
    @Test func rejectInvalidDateFormat() {
        let result = DateValidator.validateDateString("04/09/2025")
        
        if case .failure = result {
            #expect(true)
        } else {
            #expect(false)
        }
    }
    
    @Test func rejectDateBeforeAPODStart() {
        let result = DateValidator.validateDateString("1995-06-15")
        
        if case .failure = result {
            #expect(true)
        } else {
            #expect(false)
        }
    }
    
    @Test func acceptAPODStartDate() {
        let result = DateValidator.validateDateString("1995-06-16")
        
        if case .success = result {
            #expect(true)
        } else {
            #expect(false)
        }
    }
    
    @Test func rejectFutureDate() {
        let futureDate = "2099-12-31"
        let result = DateValidator.validateDateString(futureDate)
        
        if case .failure = result {
            #expect(true)
        } else {
            #expect(false)
        }
    }
}

struct APODErrorTests {
    
    @Test func apiKeyInvalidErrorDescription() {
        let error = APODError.apiKeyInvalid
        let message = error.errorDescription ?? ""
        
        #expect(!message.isEmpty)
    }
    
    @Test func invalidDateErrorDescription() {
        let error = APODError.invalidDate("Invalid format")
        let message = error.errorDescription ?? ""
        
        #expect(!message.isEmpty)
    }
    
    @Test func rateLimitedErrorDescription() {
        let error = APODError.rateLimited
        let message = error.errorDescription ?? ""
        
        #expect(!message.isEmpty)
    }
    
    @Test func networkErrorDescription() {
        let nsError = NSError(domain: "NSURLErrorDomain", code: -1009)
        let error = APODError.networkError(nsError)
        let message = error.errorDescription ?? ""
        
        #expect(!message.isEmpty)
    }
    
    @Test func decodingErrorDescription() {
        let nsError = NSError(domain: "JSONDecoder", code: -1)
        let error = APODError.decodingError(nsError)
        let message = error.errorDescription ?? ""
        
        #expect(!message.isEmpty)
    }
    
    @Test func missingRequiredFieldErrorDescription() {
        let error = APODError.missingRequiredField("title")
        let message = error.errorDescription ?? ""
        
        #expect(!message.isEmpty)
        #expect(message.contains("title"))
    }
    
    @Test func dateOutOfRangeErrorDescription() {
        let error = APODError.dateOutOfRange
        let message = error.errorDescription ?? ""
        
        #expect(!message.isEmpty)
    }
    
    @Test func errorRecoverySuggestion() {
        let error = APODError.apiKeyInvalid
        let suggestion = error.recoverySuggestion ?? ""
        
        #expect(!suggestion.isEmpty)
    }
}
