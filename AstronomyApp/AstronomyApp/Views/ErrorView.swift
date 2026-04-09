//
//  ErrorView.swift
//  AstronomyApp
//
//  Created by Nicky Vo on 01/04/2026.
//

import SwiftUI

struct ErrorView: View {
    let error: APODError
    let retryAction: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 50))
                .foregroundColor(.orange)
                .accessibilityHidden(true)
            
            Text("Oops!")
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            
            Text(error.errorDescription ?? "An error occurred")
                .font(.body)
                .multilineTextAlignment(.center)
                .accessibilityLabel("Error: \(error.errorDescription ?? "Unknown error")")
            
            if let suggestion = error.recoverySuggestion {
                Text(suggestion)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .accessibilityLabel("Suggestion: \(suggestion)")
            }
            
            Button(action: retryAction) {
                Label("Try Again", systemImage: "arrow.clockwise")
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
            .accessibilityLabel("Try again")
            .accessibilityHint("Retry loading the astronomy picture")
        }
        .padding()
        .frame(maxHeight: .infinity)
    }
}

#Preview {
    ErrorView(error: .networkError(NSError(domain: "Test", code: 0)), retryAction: {})
}
