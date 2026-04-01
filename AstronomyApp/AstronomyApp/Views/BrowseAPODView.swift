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
    
    var body: some View {
        NavigationStack {
            ZStack {
                VStack(spacing: 16) {
                    DatePicker(
                        "Select Date",
                        selection: $selectedDate,
                        in: apodStartDate...Date(),
                        displayedComponents: .date
                    )
                    .datePickerStyle(.graphical)
                    .padding()
                    .onChange(of: selectedDate) { oldValue, newValue in
                        let dateString = newValue.formatted(date: .numeric, time: .omitted)
                        viewModel.loadAPOD(for: dateString)
                    }
                    
                    if let apod = viewModel.currentAPOD {
                        APODDetailView(apod: apod, imageData: viewModel.imageData)
                    } else if viewModel.isLoading {
                        ProgressView("Loading APOD...")
                    } else if let error = viewModel.error {
                        ErrorView(error: error, retryAction: {
                            let dateString = selectedDate.formatted(date: .numeric, time: .omitted)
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
                    }
                    
                    Spacer()
                }
            }
            .navigationTitle("Browse APOD")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private var apodStartDate: Date {
        var components = DateComponents()
        components.year = 1995
        components.month = 6
        components.day = 16
        return Calendar.current.date(from: components) ?? Date()
    }
}

#Preview {
    BrowseAPODView()
}
