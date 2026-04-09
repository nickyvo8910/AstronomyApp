//
//  APODDetailView.swift
//  AstronomyApp
//
//  Created by Nicky Vo on 01/04/2026.
//

import SwiftUI
import CoreData

struct APODDetailView: View {
    let apod: APODResponse
    let imageData: Data?
    @State private var isLoading = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Date
                HStack {
                    Label(apod.date, systemImage: "calendar")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .accessibilityLabel("Date: \(apod.date)")
                }
                .padding(.horizontal)
                
                // Title
                Text(apod.title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .lineLimit(nil)
                    .padding(.horizontal)
                    .accessibilityLabel("Title: \(apod.title)")
                
                // Image or Video
                if apod.isVideo {
                    VideoPlayerView(videoURL: apod.videoURL)
                        .accessibilityLabel("Video player")
                        .accessibilityHint("Play astronomy video of the day")
                } else {
                    if let imageData = imageData, let uiImage = UIImage(data: imageData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFit()
                            .accessibilityLabel("Astronomy picture of the day")
                            .accessibilityHint(apod.title)
                    } else if let displayURL = apod.displayURL {
                        AsyncImageView(url: displayURL)
                    } else {
                        Image(systemName: "photo.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity)
                            .frame(height: 300)
                            .background(Color(.systemGray6))
                            .accessibilityLabel("No image available")
                    }
                }
                
                Divider()
                    .padding(.vertical, 8)
                
                // Copyright
                if let copyright = apod.copyright, !copyright.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Label("Credit", systemImage: "person.fill")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .accessibilityLabel("Image credit")
                        Text(copyright)
                            .font(.caption)
                            .lineLimit(nil)
                            .accessibilityLabel(copyright)
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                    .padding(.horizontal)
                }
                
                // Explanation
                VStack(alignment: .leading, spacing: 8) {
                    Text("Explanation")
                        .font(.headline)
                        .accessibilityAddTraits(.isHeader)
                    Text(apod.explanation)
                        .font(.body)
                        .lineLimit(nil)
                        .accessibilityLabel("Explanation: \(apod.explanation)")
                }
                .padding()
                
                Spacer()
            }
            .padding(.vertical)
        }
        .navigationTitle("APOD")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Async Image View

struct AsyncImageView: View {
    let url: URL
    @State private var imageData: Data?
    @State private var isLoading = false
    @State private var error: Error?
    
    var body: some View {
        ZStack {
            if let imageData = imageData, let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
                    .accessibilityLabel("Astronomy picture of the day")
            } else if isLoading {
                ProgressView()
                    .accessibilityLabel("Loading image")
            } else if error != nil {
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 40))
                    Text("Failed to load image")
                        .font(.caption)
                }
                .foregroundColor(.orange)
                .frame(height: 300)
                .background(Color(.systemGray6))
                .accessibilityLabel("Image failed to load")
                .accessibilityHint("Please try again later")
            } else {
                Color(.systemGray6)
                    .frame(height: 300)
                    .accessibilityLabel("Image placeholder")
            }
        }
        .onAppear {
            loadImage()
        }
    }
    
    private func loadImage() {
        isLoading = true
        
        Task {
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                self.imageData = data
                self.isLoading = false
            } catch {
                self.error = error
                self.isLoading = false
            }
        }
    }
}

#Preview {
    let sampleAPOD = APODResponse(
        date: "2024-04-01",
        title: "A Dark Nebula in Cygnus",
        explanation: "This dark nebula is located in the constellation Cygnus and is a cloud of interstellar dust that obscures the light from stars behind it.",
        url: "https://apod.nasa.gov/apod/image/2404/M101_CFHT.jpg",
        hdurl: "https://apod.nasa.gov/apod/hires/image/2404/M101_CFHT.jpg",
        mediaType: "image",
        copyright: "Sample © 2024",
        serviceVersion: nil
    )
    
    NavigationStack {
        APODDetailView(apod: sampleAPOD, imageData: nil)
    }
}
