//
//  ContentView.swift
//  DermAI
//
//  Created by Pelangi Masita Wati on 23/04/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject var onlineService = DermAIService()
    @StateObject var localService = LocalDermAIService()
    @State private var isOfflineMode = false
    
    // Form States
    @State private var brand = ""
    @State private var product = ""
    @State private var cat1 = ""
    @State private var cat2 = ""
    @State private var origin = ""
    @State private var ageRange = "19 - 24"
    @State private var skinType = ""
    @State private var concern = ""
    @State private var ing1 = ""; @State private var ing2 = ""; @State private var ing3 = ""
    
    // Autocomplete States
    @State private var allBrands: [String] = []
    @State private var filteredBrands: [String] = []
    @State private var showBrandDropdown = false
    @State private var allProductsForBrand: [String] = []
    @State private var filteredProducts: [String] = []
    @State private var showProductDropdown = false
    @State private var allConcerns: [String] = []
    @State private var filteredConcerns: [String] = []
    @State private var showConcernDropdown = false
    @State private var allCategories1: [String] = []
    @State private var filteredCategories2: [String] = []
    @State private var allSkinTypes: [String] = []

    // Helper to check if any field has been filled
    private var isAnyFieldFilled: Bool {
        !brand.isEmpty || !product.isEmpty || !cat1.isEmpty || !cat2.isEmpty ||
        !origin.isEmpty || !skinType.isEmpty || !concern.isEmpty ||
        !ing1.isEmpty || !ing2.isEmpty || !ing3.isEmpty || ageRange != "19 - 24"
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Prediction Mode")) {
                    Picker("Regression Model", selection: $isOfflineMode) {
                        Text("Online").tag(false)
                        Text("Offline").tag(true)
                    }.pickerStyle(.segmented)
                }

                Section(header: Text("Product Details")) {
                    // Brand Autocomplete
                    VStack(alignment: .leading) {
                        TextField("Brand Name", text: $brand, onEditingChanged: { editing in
                            withAnimation { showBrandDropdown = editing }
                        })
                        .onChange(of: brand) { newValue in
                            filteredBrands = newValue.isEmpty ? [] : allBrands.filter { $0.localizedCaseInsensitiveContains(newValue) }
                        }
                        if showBrandDropdown && !filteredBrands.isEmpty {
                            autocompleteList(items: filteredBrands) { selection in
                                self.brand = selection
                                self.showBrandDropdown = false
                                self.allProductsForBrand = BrandDataManager.loadProducts(for: selection)
                            }
                        }
                    }

                    // Product Autocomplete + Auto-fill
                    VStack(alignment: .leading) {
                        TextField("Product Name", text: $product, onEditingChanged: { editing in
                            withAnimation { showProductDropdown = editing }
                        })
                        .onChange(of: product) { newValue in
                            filteredProducts = newValue.isEmpty ? [] : allProductsForBrand.filter { $0.localizedCaseInsensitiveContains(newValue) }
                        }
                        .disabled(brand.isEmpty)
                        if showProductDropdown && !filteredProducts.isEmpty {
                            autocompleteList(items: filteredProducts) { selection in
                                self.product = selection
                                self.showProductDropdown = false
                                if let details = BrandDataManager.getDetails(for: self.brand, product: selection) {
                                    self.cat1 = details.cat1
                                    self.origin = details.origin
                                    self.ing1 = details.ing1; self.ing2 = details.ing2; self.ing3 = details.ing3
                                    self.filteredCategories2 = BrandDataManager.loadCategories2(filteredBy: details.cat1)
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { self.cat2 = details.cat2 }
                                }
                            }
                        }
                    }

                    Picker("Category", selection: $cat1) {
                        Text("Select").tag("")
                        ForEach(allCategories1, id: \.self) { Text($0).tag($0) }
                    }.onChange(of: cat1) { newValue in
                        filteredCategories2 = BrandDataManager.loadCategories2(filteredBy: newValue)
                    }

                    Picker("Sub-Category", selection: $cat2) {
                        Text("Select").tag("")
                        ForEach(filteredCategories2, id: \.self) { Text($0).tag($0) }
                    }

                    TextField("Country of Origin", text: $origin)
                }

                Section(header: Text("User Profile")) {
                    Picker("Age Range", selection: $ageRange) {
                        ForEach(["18 and Under", "19 - 24", "25 - 29", "30 - 34", "35 - 39", "40 - 44", "45 and Above"], id: \.self) { Text($0).tag($0) }
                    }
                    
                    Picker("Skin Type", selection: $skinType) {
                        Text("Select").tag("")
                        ForEach(allSkinTypes, id: \.self) { Text($0).tag($0) }
                    }
                    
                    VStack(alignment: .leading) {
                        TextField("Skin Concern", text: $concern, onEditingChanged: { editing in
                            withAnimation { showConcernDropdown = editing }
                        })
                        .onChange(of: concern) { newValue in
                            filteredConcerns = newValue.isEmpty ? [] : allConcerns.filter { $0.localizedCaseInsensitiveContains(newValue) }
                        }
                        if showConcernDropdown && !filteredConcerns.isEmpty {
                            autocompleteList(items: filteredConcerns) { selection in
                                self.concern = selection
                                self.showConcernDropdown = false
                            }
                        }
                    }
                }

                Section(header: Text("Ingredients")) {
                    TextField("Ingredient 1", text: $ing1); TextField("Ingredient 2", text: $ing2); TextField("Ingredient 3", text: $ing3)
                }

                Section {
                    Button(action: {
                        if isOfflineMode {
                            localService.predictLocally(brand: brand, product: product, cat1: cat1, cat2: cat2, origin: origin, age: ageRange, skinType: skinType, concern: concern, ing1: ing1, ing2: ing2, ing3: ing3)
                        } else {
                            onlineService.fetchPrediction(brand: brand, product: product, cat1: cat1, cat2: cat2, origin: origin, age: ageRange, skinType: skinType, concern: concern, ing1: ing1, ing2: ing2, ing3: ing3)
                        }
                    }) {
                        if onlineService.isLoading { ProgressView().frame(maxWidth: .infinity) }
                        else { Text("Analyze with DermAI").bold().frame(maxWidth: .infinity).foregroundColor(.white) }
                    }
                    .listRowBackground(Color.dermAiNavy)
                    .disabled(brand.isEmpty || product.isEmpty)

                    // --- RESET BUTTON ---
                    if isAnyFieldFilled {
                        Button(action: resetAllFields) {
                            Text("Reset all fields")
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity)
                        }
                    }
                }

                if let rating = isOfflineMode ? localService.predictedRating : onlineService.predictedRating {
                    Section(header: Text("DermAI Analysis")) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Predicted Rating")
                                Spacer()
                                Text(String(format: "%.2f ★", rating))
                                    .font(.title3).bold()
                                    .foregroundColor(getRatingColor(rating))
                            }
                            HStack {
                                Spacer()
                                Text(getRatingDescription(rating))
                                    .font(.subheadline).bold()
                                    .padding(.horizontal, 12).padding(.vertical, 4)
                                    .background(getRatingColor(rating).opacity(0.1))
                                    .foregroundColor(getRatingColor(rating))
                                    .cornerRadius(8)
                            }
                        }
                    }

                    Section(header: Text("Rating Legend")) {
                        VStack(alignment: .leading, spacing: 10) {
                            legendRow(stars: "4.5 - 5.0", label: "Very Recommended", color: .green)
                            legendRow(stars: "3.8 - 4.4", label: "Highly Recommended", color: .green.opacity(0.7))
                            legendRow(stars: "3.0 - 3.7", label: "Recommended", color: .orange)
                            legendRow(stars: "2.0 - 2.9", label: "Mediocre", color: .orange.opacity(0.7))
                            legendRow(stars: "0.0 - 1.9", label: "Not Recommended", color: .red)
                        }.padding(.vertical, 5)
                    }
                }
            }
            .navigationTitle("DermAI")
            .onAppear {
                allBrands = BrandDataManager.loadBrands()
                allCategories1 = BrandDataManager.loadCategories1()
                allSkinTypes = BrandDataManager.loadSkinTypes()
                allConcerns = BrandDataManager.loadUniqueConcerns()
            }
            .scrollContentBackground(.hidden)
            .background(Color.dermAiSky.ignoresSafeArea())
        }
    }

    // --- RESET LOGIC ---
    private func resetAllFields() {
        brand = ""; product = ""; cat1 = ""; cat2 = ""; origin = ""
        ageRange = "19 - 24"; skinType = ""; concern = ""
        ing1 = ""; ing2 = ""; ing3 = ""
        localService.predictedRating = nil
        onlineService.predictedRating = nil
    }

    // --- HELPERS ---
    private func legendRow(stars: String, label: String, color: Color) -> some View {
        HStack {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(stars).font(.system(.caption, design: .monospaced)).foregroundColor(.secondary)
            Spacer()
            Text(label).font(.caption).bold().foregroundColor(color)
        }
    }

    private func getRatingDescription(_ rating: Double) -> String {
        switch rating {
        case 4.5...5.0: return "Very Recommended"
        case 3.8..<4.5: return "Highly Recommended"
        case 3.0..<3.8: return "Recommended"
        case 2.0..<3.0: return "Mediocre"
        default: return "Not Recommended"
        }
    }

    private func getRatingColor(_ rating: Double) -> Color {
        switch rating {
        case 4.0...5.0: return .green
        case 3.0..<4.0: return .orange
        default: return .red
        }
    }

    @ViewBuilder
    func autocompleteList(items: [String], onSelect: @escaping (String) -> Void) -> some View {
        ForEach(items.prefix(5), id: \.self) { item in
            Button(action: { onSelect(item); hideKeyboard() }) {
                HStack {
                    Text(item).foregroundColor(.blue); Spacer()
                    Image(systemName: "plus.circle").foregroundColor(.gray)
                }.padding(.vertical, 4)
            }
        }
    }

    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
