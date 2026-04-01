//
//  VideoPlayerView.swift
//  AstronomyApp
//
//  Created by Nicky Vo on 01/04/2026.
//

import SwiftUI
import AVKit

struct VideoPlayerView: View {
    let videoURL: URL?
    @State private var player: AVPlayer?
    
    var body: some View {
        ZStack {
            if let videoURL = videoURL {
                VideoPlayer(player: player)
                    .frame(height: 300)
                    .onAppear {
                        player = AVPlayer(url: videoURL)
                    }
                    .onDisappear {
                        player?.pause()
                        player = nil
                    }
                    .accessibilityLabel("Video")
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "video.fill")
                        .font(.system(size: 40))
                    Text("Video unavailable")
                        .font(.caption)
                }
                .foregroundColor(.orange)
                .frame(height: 300)
                .background(Color(.systemGray6))
            }
        }
    }
}

#Preview {
    VideoPlayerView(videoURL: URL(string: "https://www.youtube.com/embed/dQw4w9WgXcQ"))
}
