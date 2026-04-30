//
//  InventoryView.swift
//  DermAI
//
//  Created by Pelangi Masita Wati on 30/04/26.
//

import SwiftUI

struct InventoryView: View {
    @State private var routine: [String] = []
    @State private var newProduct = ""
    
    var body: some View {
        NavigationView {
            VStack {
                HStack {
                    TextField("Add product (e.g. Retinol Serum)", text: $newProduct)
                        .textFieldStyle(.roundedBorder)
                    
                    Button(action: {
                        if !newProduct.isEmpty {
                            routine.append(newProduct)
                            newProduct = ""
                        }
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.dermAiNavy)
                            .font(.title)
                    }
                }
                .padding()
                
                List {
                    Section(header: Text("Current Routine").foregroundColor(.dermAiNavy)) {
                        ForEach(routine, id: \.self) { item in
                            Text(item)
                        }
                        .onDelete { indexSet in routine.remove(atOffsets: indexSet) }
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("My Inventory")
            .background(Color.dermAiSky.ignoresSafeArea())
        }
    }
}
