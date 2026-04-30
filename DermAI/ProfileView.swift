//
//  ProfileView.swift
//  DermAI
//
//  Created by Pelangi Masita Wati on 30/04/26.
//

import SwiftUI
import Vision

struct ProfileView: View {
    @EnvironmentObject var profileManager: UserProfileManager
    @State private var showingCamera = false
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Skin & Color Analysis")
                .font(.largeTitle).bold()
                .foregroundColor(.dermAiNavy)
            
            // Daisy Placeholder for Analysis
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 200, height: 200)
                    .shadow(radius: 10)
                
                Image(systemName: "sun.max.fill")
                    .resizable()
                    .frame(width: 100, height: 100)
                    .foregroundColor(.dermAiYellow)
            }
            
            Button("Start Visual Analysis") {
                showingCamera = true
            }
            .buttonStyle(.borderedProminent)
            .tint(.dermAiNavy)
            
            if !profileManager.skinType.isEmpty {
                Text("Detected Skin Type: \(profileManager.skinType)")
                    .font(.headline)
                    .padding()
                    .background(Color.white.opacity(0.8))
                    .cornerRadius(10)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.dermAiSky.ignoresSafeArea())
    }
}
