//
//  PhotosPicker+Extension.swift
//  VisionLab
//
//  Created by Ajay Athmakuri  on 13/08/26.
//  Copyright © 2026 Ajay Athmakuri. All rights reserved.
    

import Foundation
import SwiftUI
import PhotosUI

extension PhotosPickerItem {
    func loadUIImage() async -> UIImage? {
        do {
            // Request the raw image data from the selected photo item
            guard let data = try await self.loadTransferable(type: Data.self) else {
                return nil
            }
            return UIImage(data: data)
        } catch {
            print("Failed to load image data: \(error.localizedDescription)")
            return nil
        }
    }
}

extension BarcodeItem {
    
    /// Formats Vision symbology string into a user-friendly label
    var readableSymbology : String {
       let clean = symbology.replacingOccurrences(of: "VNBarcodeSymbology", with: " ")
        switch clean {
            case "QR" : return "QR Code"
            case "EAN13": return "EAN-13 (Product)"
            case "UPCE": return "UPC-E"
            case "Code128": return "Code 128"
            case "PDF417": return "PDF417 (ID/Pass)"
            default: return clean
        }
    }
}

extension UIImage {
    /// Normalizes image pixels upright to fix orientation bugs in Vision
    func fixedOrientation() -> UIImage {
        if imageOrientation == .up { return self }
        
        let format = UIGraphicsImageRendererFormat()
        format.scale = self.scale
        let renderer = UIGraphicsImageRenderer(size: self.size, format: format)
        
        return renderer.image { _ in
            self.draw(in: CGRect(origin: .zero, size: self.size))
        }
    }
}
