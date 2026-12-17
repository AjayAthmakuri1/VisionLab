//
//  BarcodeViewModel.swift
//  VisionLab
//
//  Created by Ajay Athmakuri  on 14/08/26.
//  Copyright © 2026 Ajay Athmakuri. All rights reserved.
    

import Foundation
import Combine
import SwiftUI

@MainActor
final class BarcodeViewModel: ObservableObject {
    @Published var barcodes: [BarcodeItem] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    // MARK: - Dependencies
    private let barcodeService = BarcodeService()
    
    func processImage(_ image: UIImage) {
        errorMessage = nil
        isLoading = true
        barcodes = []
        
        barcodeService.detectBarcodes(in: image) { [weak self] result in
            Task { @MainActor [weak self] in
                guard let self = self else { return }
                self.isLoading = false
                
                switch result {
                case .success(let items):
                    self.barcodes = items
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
}
