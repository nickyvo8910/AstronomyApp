//
//  AstronomyAppApp.swift
//  AstronomyApp
//
//  Created by Nicky Vo on 01/04/2026.
//

import CoreData
import SwiftUI

@main
struct AstronomyAppApp: App {
  let persistenceController = PersistenceController.shared

  var body: some Scene {
    WindowGroup {
      ContentView()
        .environment(\.managedObjectContext, persistenceController.container.viewContext)
    }
  }
}
