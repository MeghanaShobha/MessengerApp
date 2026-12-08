//
//  ContentView.swift
//  Registration_Form_CoreData
//
//  Created by Meghana IOS on 03/12/26.
//
import SwiftUI
import CoreData

struct ContentView: View {
    var body: some View {
        Registrationform1()
    }
}

#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
