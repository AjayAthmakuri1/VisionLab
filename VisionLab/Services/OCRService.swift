//
//  OCRService.swift
//  VisionLab
//
//  Created by Ajay Athmakuri  on 13/08/26.
//  Copyright © 2026 Ajay Athmakuri. All rights reserved.


import Foundation
import Vision
import UIKit

final class OCRService {
    
    func recognizeText(in image: UIImage, completion: @escaping (Result<String, Error>) -> Void) {
        guard let cgImage = image.cgImage else {
            let error = NSError (
                domain: "OCRService", code: 400, userInfo: [NSLocalizedDescriptionKey: "Failed to get cgImage from UIImage."]
            )
            completion(.failure(error))
            return
        }
        
        // Define the Request (VNRecognizeTextRequest)
        let request = VNRecognizeTextRequest { request, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let observations = request.results as? [VNRecognizedTextObservation] else {
                completion(.success(""))
                return
            }
            
            // Extract top text string candidate from each observation block
            let detectedStrings = observations.compactMap { observation in observation.topCandidates(1).first?.string }
            completion(.success(detectedStrings.joined(separator: "\n")))
        }
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        
        // Execute via Handler (VNImageRequestHandler)
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try handler.perform([request])
            } catch {
                completion(.failure(error))
            }
        }
    }
    
}
