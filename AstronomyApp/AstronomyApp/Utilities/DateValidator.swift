//
//  DateValidator.swift
//  AstronomyApp
//
//  Created by Nicky Vo on 01/04/2026.
//

import Foundation

struct DateValidator {
    // APOD started June 16, 1995
    static let apodStartDate: Date = {
        var components = DateComponents()
        components.year = 1995
        components.month = 6
        components.day = 16
        components.timeZone = TimeZone(abbreviation: "UTC")
        return Calendar.current.date(from: components) ?? Date()
    }()
    
    static let today = Date()
    
    /// Validates if a date is within APOD availability range
    static func isValidAPODDate(_ date: Date) -> Bool {
        let normalized = Calendar.current.startOfDay(for: date)
        let startNormalized = Calendar.current.startOfDay(for: apodStartDate)
        let todayNormalized = Calendar.current.startOfDay(for: today)
        
        return normalized >= startNormalized && normalized <= todayNormalized
    }
    
    /// Validates if a date string is valid and within range
    static func validateDateString(_ dateString: String) -> Result<Date, APODError> {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(abbreviation: "UTC")
        
        guard let date = formatter.date(from: dateString) else {
            return .failure(.invalidDate("Please use YYYY-MM-DD format"))
        }
        
        guard isValidAPODDate(date) else {
            return .failure(.dateOutOfRange)
        }
        
        return .success(date)
    }
    
    /// Formats a date to YYYY-MM-DD string
    static func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(abbreviation: "UTC")
        return formatter.string(from: date)
    }
}
