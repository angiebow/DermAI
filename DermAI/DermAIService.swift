//
//  DermAIService.swift
//  DermAI
//
//  Created by Pelangi Masita Wati on 23/04/26.
//

import Foundation
import Combine

final class DermAIService: ObservableObject {
    @Published var predictedRating: Double? = nil
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    func fetchPrediction(
        brand: String, product: String, cat1: String, cat2: String,
        origin: String, age: String, skinType: String, concern: String,
        ing1: String, ing2: String, ing3: String
    ) {
        let baseUrl = "https://angiebow-dermai.hf.space/gradio_api/call/predict_rating"
        guard let url = URL(string: baseUrl) else { return }
        
        self.isLoading = true
        self.errorMessage = nil
        self.predictedRating = nil
        
        // --- STEP 1: Join the Queue ---
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let parameters: [String: Any] = [
            "data": [brand, product, cat1, cat2, origin, age, skinType, concern, ing1, ing2, ing3]
        ]
        
        request.httpBody = try? JSONSerialization.data(withJSONObject: parameters)
        
        URLSession.shared.dataTask(with: request) { data, _, error in
            if let data = data,
               let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let eventId = json["event_id"] as? String {
                
                print("Queue Joined. Event ID: \(eventId)")
                // --- STEP 2: Listen for the Result ---
                self.listenForResults(eventId: eventId)
                
            } else {
                DispatchQueue.main.async {
                    self.isLoading = false
                    self.errorMessage = "Failed to join queue. Status: \(error?.localizedDescription ?? "Unknown")"
                }
            }
        }.resume()
    }
    
    private func listenForResults(eventId: String) {
        let streamUrl = URL(string: "https://angiebow-dermai.hf.space/gradio_api/call/predict_rating/\(eventId)")!
        
        URLSession.shared.dataTask(with: streamUrl) { data, _, error in
            DispatchQueue.main.async {
                self.isLoading = false
                
                guard let data = data, let responseString = String(data: data, encoding: .utf8) else {
                    self.errorMessage = "No response from stream."
                    return
                }
                
                print("Raw Stream Response:\n\(responseString)")
                
                // --- STEP 3: Parse the SSE Stream ---
                // We look for 'event: complete' followed by 'data: '
                if let completeRange = responseString.range(of: "event: complete\ndata: ") {
                    let remainingString = responseString[completeRange.upperBound...]
                    
                    // Isolate the JSON array (the [4.63] part)
                    if let endOfLine = remainingString.firstIndex(of: "\n") {
                        let jsonPart = String(remainingString[..<endOfLine]).trimmingCharacters(in: .whitespaces)
                        
                        if let jsonData = jsonPart.data(using: .utf8),
                           let resultList = try? JSONSerialization.jsonObject(with: jsonData) as? [Any],
                           let rating = resultList.first as? Double {
                            self.predictedRating = rating
                            return
                        }
                    }
                }
                
                self.errorMessage = "Prediction finished but rating could not be parsed."
            }
        }.resume()
    }
}
