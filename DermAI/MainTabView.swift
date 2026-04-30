//
//  MainTabView.swift
//  DermAI
//
//  Created by Pelangi Masita Wati on 30/04/26.
//

import SwiftUI
import Combine

struct MainTabView: View {
    @StateObject var profileManager = UserProfileManager()

    var body: some View {
        TabView {
            ProfileView()
                .tabItem { Label("Profile", systemImage: "person.circle") }
            
            InventoryView() // New Page
                .tabItem { Label("Inventory", systemImage: "archivebox") }
            
            ProductListView()
                .tabItem { Label("Products", systemImage: "sparkles") }
            
            ContentView()
                .tabItem { Label("DermAI", systemImage: "brain") }
        }
        .accentColor(.dermAiNavy)
        .environmentObject(profileManager)
    }
}

class UserProfileManager: ObservableObject {
    @Published var skinType: String = ""
    @Published var personalColor: String = ""
}
