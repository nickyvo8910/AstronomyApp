//
//  BrowseAPODView.swift
//  AstronomyApp
//
//  Created by Nicky Vo on 01/04/2026.
//

import SwiftUI

struct BrowseAPODView: View {
    @StateObject private var viewModel = APODViewModel()
    @State private var selectedDate = Date()
    @Environment(\.horizontalSizeClass) var sizeClass
    
    var body: some View {
        NavigationStack {
            ZStack {
                VStack(spacing: 16) {
                    DatePicker(
                        "Select Date",
                        selection: $selectedDate,
                        in: DateValidator.apodStartDate...Date(),
                        displayedComponents: .date
                    )
                    .datePickerStyle(.graphical)
                    .padding()
                    .onChange(of: selectedDate) { oldValue, newValue in
                        let dateString = DateValidator.formatDate(newValue)
                        viewModel.loadAPOD(for: dateString)
                    }
                    .accessibilityLabel("APOD date picker")
                    .accessibilityHint("Select any date from June 16, 1995 to today")
                    
                    if let apod = viewModel.currentAPOD {
                        APODDetailView(apod: apod, imageData: viewModel.imageData)
                    } else if viewModel.isLoading {
                        ProgressView("Loading APOD...")
                            .accessibilityLabel("Loading")
                    } else if let error = viewModel.error {
                        ErrorView(error: error, retryAction: {
                            let dateString = DateValidator.formatDate(selectedDate)
                            viewModel.loadAPOD(for: dateString)
                        })
                    } else {
                        VStack(spacing: 12) {
                            Image(systemName: "calendar")
                                .font(.system(size: 40))
                                .foregroundColor(.gray)
                            Text("Select a date to view APOD")
                                .foregroundColor(.secondary)
                        }
                        .frame(maxHeight: .infinity)
                        .accessibilityLabel("No date selected")
                    }
                    
                    Spacer()
                }
            }
            .navigationTitle("Browse APOD")
            .navigationBarTitleDisplayMode(.inline)
        }
        .preferredColorScheme(nil)
    }
}
