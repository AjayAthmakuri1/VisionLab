//
//  FaceLandmarksService.swift
//  VisionLab
//
//  Created by Ajay Athmakuri  on 03/09/26.
//  Copyright © 2026 Ajay Athmakuri. All rights reserved.


import Foundation
import Vision
import UIKit

final class FaceLandmarksService {
    
    func detectLandmarks(in image: UIImage, completion: @escaping (Result<[FaceLandmarkItem], Error>) -> Void) {
        let normalizedImage = image.fixedOrientation()
        
        guard let cgImage = normalizedImage.cgImage else {
            let error = NSError(domain: "FaceLandmarksService", code: 400, userInfo: [NSLocalizedDescriptionKey: "Failed to extract CGImage."])
            completion(.failure(error))
            return
        }
        
        let request = VNDetectFaceLandmarksRequest { request, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let observations = request.results as? [VNFaceObservation] else {
                completion(.success([]))
                return
            }
            
            let items = observations.compactMap { observation -> FaceLandmarkItem? in
                guard let landmarks = observation.landmarks else { return nil }
                
                var regions: [LandmarkRegion] = []
                
                let featureRegions: [VNFaceLandmarkRegion2D?] = [
                    landmarks.faceContour,
                    landmarks.leftEye,
                    landmarks.rightEye,
                    landmarks.leftEyebrow,
                    landmarks.rightEyebrow,
                    landmarks.nose,
                    landmarks.noseCrest,
                    landmarks.outerLips,
                    landmarks.innerLips,
                    landmarks.medianLine
                ]
                
                for region in featureRegions.compactMap({ $0 }) {
                    let points = (0..<region.pointCount).map { region.normalizedPoints[$0] }
                    regions.append(LandmarkRegion(points: points))
                }
                
                return FaceLandmarkItem(boundingBox: observation.boundingBox, regions: regions)
            }
            completion(.success(items))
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
