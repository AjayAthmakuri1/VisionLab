//
//  BarcodeItem.swift
//  VisionLab
//
//  Created by Ajay Athmakuri  on 14/08/26.
//  Copyright © 2026 Ajay Athmakuri. All rights reserved.
    

import Foundation

struct BarcodeItem: Identifiable {
    let id: UUID
    let payload: String
    let symbology: String
    
    // Explicit initializer with default 'id'
    init(id: UUID = UUID(), payload: String, symbology: String) {
        self.id = id
        self.payload = payload
        self.symbology = symbology
    }
}
