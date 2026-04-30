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
            
            ProductListView()
                .tabItem { Label("Products", systemImage: "sparkles") }
            
            ContentView()
                .tabItem { Label("DermAI", systemImage: "brain") }
        }
        .accentColor(.dermAiNavy) // Sets the active tab and button colors globally
        .environmentObject(profileManager)
    }
}

class UserProfileManager: ObservableObject {
    @Published var skinType: String = ""
    @Published var personalColor: String = ""
}

// Temporary Placeholders so your code runs:
struct ProfileView: View {
    var body: some View { Text("Personal Color & Skin Analysis") }
}

struct ProductListView: View {
    var body: some View { Text("Product Overview & Reviews") }
}
