//
//  LocalDermAIService.swift
//  DermAI
//
//  Created by Pelangi Masita Wati on 24/04/26.
//

import Foundation
import CoreML
import Combine

final class LocalDermAIService: ObservableObject {
    @Published var predictedRating: Double? = nil
    @Published var errorMessage: String? = nil
    
    func predictLocally(
        brand: String, product: String, cat1: String, cat2: String,
        origin: String, age: String, skinType: String, concern: String,
        ing1: String, ing2: String, ing3: String
    ) {
        do {
            // 1. Initialize the CoreML model
            let config = MLModelConfiguration()
            let model = try SkincareRatingPredictor(configuration: config)
            
            // 2. Perform the prediction
            // Passing 11 mapped doubles to match your numerical-only model
            // Inside LocalDermAIService.swift -> predictLocally function

            let prediction = try model.prediction(
                feature_0: CategoryMapper.getID(for: brand, in: "brand_name"),
                feature_1: CategoryMapper.getID(for: product, in: "product_name"),
                feature_2: CategoryMapper.getID(for: cat1, in: "1st_category"),
                feature_3: CategoryMapper.getID(for: cat2, in: "2nd_category"),
                feature_4: CategoryMapper.getID(for: origin, in: "brand_country_origin"),
                feature_5: CategoryMapper.getID(for: age, in: "age"),
                feature_6: CategoryMapper.getID(for: skinType, in: "skin_type"),
                feature_7: CategoryMapper.getID(for: concern, in: "skin_concern"),
                feature_8: CategoryMapper.getID(for: ing1, in: "ingredient_1"),
                feature_9: CategoryMapper.getID(for: ing2, in: "ingredient_2"),
                feature_10: CategoryMapper.getID(for: ing3, in: "ingredient_3")
            )
            
            // 3. Update the UI on the main thread
            DispatchQueue.main.async {
                // Since 'prediction.prediction' is an MLMultiArray,
                // we extract the first value at index [0]
                if let ratingValue = prediction.prediction[0] as? Double {
                    self.predictedRating = ratingValue
                } else {
                    // Fallback for different internal MultiArray types
                    self.predictedRating = prediction.prediction[0].doubleValue
                }
                print("Local Prediction Success: \(self.predictedRating ?? 0.0)")
            }
            
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "CoreML Error: \(error.localizedDescription)"
            }
        }
    }
}
