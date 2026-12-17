//
//  FaceDetectionService.swift
//  VisionLab
//
//  Created by Ajay Athmakuri  on 26/08/26.
//  Copyright © 2026 Ajay Athmakuri. All rights reserved.


import Foundation
import Vision
import UIKit


final class FaceDetectionService {
    
    func detectFaces(in image: UIImage, completion: @escaping (Result <[FaceItem], Error>) -> Void) {
        let normalizedImage = image.fixedOrientation()
        
        guard let cgImage = normalizedImage.cgImage else {
            let error = NSError(domain: "FaceDetectionService", code: 400, userInfo: [NSLocalizedDescriptionKey: "Failed to extract CGImage."])
            completion(.failure(error))
            return
        }
        
        let request = VNDetectFaceRectanglesRequest { request, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let observations = request.results as? [VNFaceObservation] else {
                completion(.success([]))
                return
            }
            
            let detectedFaces = observations.map {
                FaceItem(boundingBox: $0.boundingBox)
            }
            completion(.success(detectedFaces))
        }
        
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
