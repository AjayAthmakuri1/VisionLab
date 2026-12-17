//
//  FaceLandmarksViewModel.swift
//  VisionLab
//
//  Created by Ajay Athmakuri  on 03/09/26.
//  Copyright © 2026 Ajay Athmakuri. All rights reserved.
    

import SwiftUI
import Combine

@MainActor
final class FaceLandmarksViewModel: ObservableObject {
 
    @Published var faceItems: [FaceLandmarkItem] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    private let service = FaceLandmarksService()
    
    func processImage(_ image: UIImage) {
        isLoading = true
        errorMessage = nil
        faceItems = []
        
        service.detectLandmarks(in: image) { [weak self] result in
            Task { @MainActor [weak self] in
                guard let self = self else { return }
                self.isLoading = false
                
                switch result {
                    case .success(let items):
                        self.faceItems = items
                    case .failure(let error):
                        self.errorMessage = error.localizedDescription
                }
            }
        }
    }
}
