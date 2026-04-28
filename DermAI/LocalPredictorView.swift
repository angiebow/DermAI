//
//  LocalPredictorView.swift
//  DermAI
//
//  Created by Pelangi Masita Wati on 24/04/26.
//

import SwiftUI

struct LocalPredictorView: View {
    @StateObject var localService = LocalDermAIService()
    
    @State private var brand = ""
    @State private var product = ""
    @State private var cat1 = ""
    @State private var cat2 = ""
    @State private var origin = ""
    @State private var ageRange = "19 - 24"
    @State private var skinType = ""
    @State private var concern = ""
    @State private var ing1 = ""
    @State private var ing2 = ""
    @State private var ing3 = ""

    var body: some View {
        Form {
            Section(header: Text("DermAI Local Mode (Offline)")) {
                TextField("Brand", text: $brand)
                TextField("Product", text: $product)
                
                Picker("Age Range", selection: $ageRange) {
                    // This pulls the actual list of ages from your mapping.json
                    let ageOptions = CategoryMapper.mappings["age"]?.keys.sorted() ?? []
                    
                    ForEach(ageOptions, id: \.self) { age in
                        Text(age)
                    }
                }
            }
            
            Section(header: Text("Details & Ingredients")) {
                TextField("Skin Type", text: $skinType)
                TextField("Ingredient 1", text: $ing1)
                TextField("Ingredient 2", text: $ing2)
                TextField("Ingredient 3", text: $ing3)
            }
            
            Button("Predict Offline") {
                localService.predictLocally(
                    brand: brand, product: product, cat1: cat1, cat2: cat2,
                    origin: origin, age: ageRange, skinType: skinType,
                    concern: concern, ing1: ing1, ing2: ing2, ing3: ing3
                )
            }
            .frame(maxWidth: .infinity)
            .foregroundColor(.white)
            .listRowBackground(Color.green) // Green for local/offline
            
            if let rating = localService.predictedRating {
                Section(header: Text("On-Device Result")) {
                    HStack {
                        Text("Predicted Rating")
                        Spacer()
                        Text(String(format: "%.2f ★", rating))
                            .bold()
                            .foregroundColor(.green)
                    }
                }
            }
        }
        .navigationTitle("DermAI Offline")
    }
}
