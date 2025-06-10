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
    @State private var isSignedIn = false

    var body: some Scene {
        WindowGroup {
            if isSignedIn {
                HomeView()
                    .environment(\.managedObjectContext, persistenceController.container.viewContext)
            } else {
                SignInView(isSignedIn: $isSignedIn)
            }
        }
    }
}
