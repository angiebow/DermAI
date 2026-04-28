//
//  CategoryMapper.swift
//  DermAI
//
//  Created by Pelangi Masita Wati on 24/04/26.
//

import Foundation

struct CategoryMapper {
    static var mappings: [String: [String: Int]] = {
        guard let url = Bundle.main.url(forResource: "mapping", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: [String: Int]] else {
            print("❌ Error: Could not load mapping.json")
            return [:]
        }
        return json
    }()
    
    static func getID(for text: String, in category: String) -> Double {
        // Look up the ID in the specific category (e.g., 'brand_name')
        if let categoryMap = mappings[category],
           let id = categoryMap[text] {
            return Double(id)
        }
        
        // Fallback: If not found, look for "Unknown" or return 0.0
        return Double(mappings[category]?["Unknown"] ?? 0)
    }
}
