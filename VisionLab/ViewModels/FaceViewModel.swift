//
//  FaceViewModel.swift
//  VisionLab
//
//  Created by Ajay Athmakuri  on 26/08/26.
//  Copyright © 2026 Ajay Athmakuri. All rights reserved.
    

import Foundation
import Combine
import UIKit

@MainActor
final class FaceViewModel: ObservableObject {
    @Published var faces: [FaceItem] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    private let faceService = FaceDetectionService()
    
    func processImage(_ image: UIImage) {
        isLoading = true
        errorMessage = nil
        faces = []
        
        faceService.detectFaces(in: image) { [weak self] result in
            Task { @MainActor [weak self] in
                guard let self = self else { return }
                self.isLoading = false
                
                switch result {
                case .success(let items):
                    self.faces = items
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
}
