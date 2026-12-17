//
//  OCRViewModel.swift
//  VisionLab
//
//  Created by Ajay Athmakuri  on 13/08/26.
//  Copyright © 2026 Ajay Athmakuri. All rights reserved.


import Foundation
import SwiftUI
import Combine

@MainActor
final class OCRViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var recognizedText: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    // MARK: - Dependencies
    private let ocrService = OCRService()
    
    // MARK: - Intent Methods
    func processImage(_ image: UIImage) {
        isLoading = true
        errorMessage = nil
        recognizedText = ""
        
        ocrService.recognizeText(in: image) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isLoading = false
                
                switch result {
                    case .success(let text):
                        self.recognizedText = text.isEmpty ? "No text detected in the image." : text
                    case .failure(let error):
                        self.errorMessage = error.localizedDescription
                }
            }
        }
    }
}
