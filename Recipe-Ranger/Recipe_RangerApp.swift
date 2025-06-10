//
//  Recipe_RangerApp.swift
//  Recipe-Ranger
//
//  Created by Matthew Woodruff on 6/9/25.
//

import SwiftUI
import CoreData

@main
struct Recipe_RangerApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
