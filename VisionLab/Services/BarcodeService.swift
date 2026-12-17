//
//  BarcodeService.swift
//  VisionLab
//
//  Created by Ajay Athmakuri  on 14/08/26.
//  Copyright © 2026 Ajay Athmakuri. All rights reserved.


import Foundation
import Vision
import UIKit
import CoreML // 1. Added CoreML import for MLComputeDevice

final class BarcodeService {
    
    /// Scans an image for any supported 1D or 2D barcodes
    func detectBarcodes(in image: UIImage, completion: @escaping (Result<[BarcodeItem], Error>) -> Void) {
        
        // 1. Convert UIImage to CGImage
        guard let cgImage = image.cgImage else {
            let error = NSError(
                domain: "BarcodeService",
                code: 400,
                userInfo: [NSLocalizedDescriptionKey: "Failed to extract CGImage."]
            )
            completion(.failure(error))
            return
        }
        
        // 2. Map UIImage orientation to CGImagePropertyOrientation
        let orientation = CGImagePropertyOrientation(image.imageOrientation)
        
        // 3. Create the Barcode Request
        let request = VNDetectBarcodesRequest { request, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let observations = request.results as? [VNBarcodeObservation] else {
                completion(.success([]))
                return
            }
            
            let detectedBarcodes = observations.compactMap { observation -> BarcodeItem? in
                guard let payload = observation.payloadStringValue else { return nil }
                return BarcodeItem(
                    payload: payload,
                    symbology: observation.symbology.rawValue
                )
            }
            
            completion(.success(detectedBarcodes))
        }
        
        // 4. Force Revision 2 for 100% Simulator compatibility
#if targetEnvironment(simulator)
        request.revision = VNDetectBarcodesRequestRevision2
#endif
        
        // 5. Perform request on background queue
        let handler = VNImageRequestHandler(cgImage: cgImage, orientation: orientation, options: [:])
        
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try handler.perform([request])
            } catch {
                completion(.failure(error))
            }
        }
    }
}

// MARK: - EXIF Orientation Mapping
private extension CGImagePropertyOrientation {
    init(_ uiOrientation: UIImage.Orientation) {
        switch uiOrientation {
            case .up: self = .up
            case .upMirrored: self = .upMirrored
            case .down: self = .down
            case .downMirrored: self = .downMirrored
            case .left: self = .left
            case .leftMirrored: self = .leftMirrored
            case .right: self = .right
            case .rightMirrored: self = .rightMirrored
            @unknown default: self = .up
        }
    }
}
