//
//  CurrentAPODView.swift
//  AstronomyApp
//
//  Created by Nicky Vo on 01/04/2026.
//

import SwiftUI

struct CurrentAPODView: View {
    @StateObject private var viewModel = APODViewModel()
    @Environment(\.horizontalSizeClass) var sizeClass
    
    var body: some View {
        NavigationStack {
            ZStack {
                if let apod = viewModel.currentAPOD {
                    APODDetailView(apod: apod, imageData: viewModel.imageData)
                } else if viewModel.isLoading {
                    ProgressView("Loading today's APOD...")
                } else if let error = viewModel.error {
                    ErrorView(error: error, retryAction: {
                        viewModel.loadCurrentAPOD()
                    })
                } else {
                    Text("No APOD loaded")
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Today's APOD")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { viewModel.loadCurrentAPOD() }) {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(viewModel.isLoading)
                }
            }
            .onAppear {
                if viewModel.currentAPOD == nil {
                    viewModel.loadCurrentAPOD()
                }
            }
        }
        .preferredColorScheme(nil)
    }
}

#Preview {
    CurrentAPODView()
}
