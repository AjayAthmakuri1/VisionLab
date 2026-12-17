//
//  FaceItem.swift
//  VisionLab
//
//  Created by Ajay Athmakuri  on 26/08/26.
//  Copyright © 2026 Ajay Athmakuri. All rights reserved.
    

import Foundation
import CoreGraphics

struct FaceItem: Identifiable {
    let id: UUID = UUID()
    let boundingBox: CGRect // Normalized coordinates (0.0 to 1.0)
}
