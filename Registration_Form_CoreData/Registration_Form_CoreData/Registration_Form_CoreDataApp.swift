//
//  Registration_Form_CoreDataApp.swift
//  Registration_Form_CoreData
//
//  Created by Meghana IOS on 03/12/26.
//

import SwiftUI
import CoreData

@main
struct Registration_Form_CoreDataApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}



