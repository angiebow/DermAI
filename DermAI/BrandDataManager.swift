//
//  BrandDataManager.swift
//  DermAI
//
//  Created by Pelangi Masita Wati on 28/04/26.
//

import Foundation

struct ProductDetails {
    let cat1: String
    let cat2: String
    let origin: String
    let ing1: String
    let ing2: String
    let ing3: String
}

class BrandDataManager {
    
    static func loadSkinTypes() -> [String] {
            return [
                "Combination",
                "Oily Skin",
                "Dry Skin",
                "Oily",
                "Normal Skin",
                "Dry",
                "Normal"
            ]
        }
    
    static func loadBrands() -> [String] {
        guard let path = Bundle.main.path(forResource: "female_daily", ofType: "csv") else { return [] }
        let content = (try? String(contentsOfFile: path)) ?? ""
        let lines = content.components(separatedBy: "\n")
        var brands = Set<String>()
        for line in lines.dropFirst() {
            let columns = line.components(separatedBy: ",")
            if columns.count > 2 {
                let name = columns[2].trimmingCharacters(in: .whitespacesAndNewlines)
                if !name.isEmpty { brands.insert(name) }
            }
        }
        return Array(brands).sorted()
    }

    static func loadProducts(for brand: String) -> [String] {
        guard let path = Bundle.main.path(forResource: "female_daily", ofType: "csv") else { return [] }
        let content = (try? String(contentsOfFile: path)) ?? ""
        let lines = content.components(separatedBy: "\n")
        var products = Set<String>()
        for line in lines.dropFirst() {
            let columns = line.components(separatedBy: ",")
            if columns.count > 3 {
                let bName = columns[2].trimmingCharacters(in: .whitespacesAndNewlines)
                let pName = columns[3].trimmingCharacters(in: .whitespacesAndNewlines)
                if bName.lowercased() == brand.lowercased() {
                    products.insert(pName)
                }
            }
        }
        return Array(products).sorted()
    }

    static func getDetails(for brand: String, product: String) -> ProductDetails? {
            guard let path = Bundle.main.path(forResource: "female_daily", ofType: "csv") else { return nil }
            let content = (try? String(contentsOfFile: path)) ?? ""
            let lines = content.components(separatedBy: "\n")
            
            for line in lines.dropFirst() {
                let columns = line.components(separatedBy: ",")
                // Check count to ensure we don't index out of bounds
                if columns.count >= 8 {
                    let bName = columns[2].lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
                    let pName = columns[3].lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
                    
                    if bName == brand.lowercased() && pName == product.lowercased() {
                        return ProductDetails(
                            cat1: columns[0],
                            cat2: columns[1],
                            origin: columns[4],
                            ing1: columns[5],
                            ing2: columns[6],
                            ing3: columns[7]
                        )
                    }
                }
            }
            return nil
        }

    static func loadCategories1() -> [String] {
        guard let path = Bundle.main.path(forResource: "female_daily", ofType: "csv") else { return [] }
        let content = (try? String(contentsOfFile: path)) ?? ""
        let lines = content.components(separatedBy: "\n")
        return Array(Set(lines.dropFirst().compactMap { $0.components(separatedBy: ",")[0] })).sorted()
    }

    static func loadCategories2(filteredBy cat1: String) -> [String] {
        guard let path = Bundle.main.path(forResource: "female_daily", ofType: "csv") else { return [] }
        let content = (try? String(contentsOfFile: path)) ?? ""
        let lines = content.components(separatedBy: "\n")
        var results = Set<String>()
        for line in lines.dropFirst() {
            let cols = line.components(separatedBy: ",")
            if cols.count > 1 && cols[0].lowercased() == cat1.lowercased() {
                results.insert(cols[1])
            }
        }
        return Array(results).sorted()
    }
    
    static func loadUniqueConcerns() -> [String] {
            guard let path = Bundle.main.path(forResource: "female_daily", ofType: "csv") else { return [] }
            let content = (try? String(contentsOfFile: path)) ?? ""
            let lines = content.components(separatedBy: "\n")
            var uniqueConcerns = Set<String>()
            
            for line in lines.dropFirst() {
                let columns = line.components(separatedBy: ",")
                if columns.count > 11 {
                    let fullString = columns[11]
                    let separated = fullString.components(separatedBy: ",")
                    for item in separated {
                        let cleaned = item.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !cleaned.isEmpty { uniqueConcerns.insert(cleaned) }
                    }
                }
            }
            return Array(uniqueConcerns).sorted()
        }
}
