//
//  FaceLandmarkItem.swift
//  VisionLab
//
//  Created by Ajay Athmakuri  on 03/09/26.
//  Copyright © 2026 Ajay Athmakuri. All rights reserved.
    

import Foundation


struct LandmarkRegion: Identifiable {
    let id: UUID = UUID()
    let points: [CGPoint] // Points normalized relative to the face bounding box
}


struct FaceLandmarkItem: Identifiable {
    let id: UUID = UUID()
    let boundingBox: CGRect // Face bounding box normalized relative to the full image
    let regions: [LandmarkRegion]
}
