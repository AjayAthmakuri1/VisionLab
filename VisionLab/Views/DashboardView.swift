//
//  DashboardView.swift
//  VisionLab
//
//  Created by Ajay Athmakuri  on 31/08/26.
//  Copyright © 2026 Ajay Athmakuri. All rights reserved.


import SwiftUI

struct DashboardView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                //Head Banner
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("VisionLab")
                            .font(.largeTitle)
                            .bold()
                        Text("On-device computer vision suite powered by Apple's Vision Framework.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 8)
                    
                    NavigationLink(destination: OCRView()) {
                        FeatureCardView(title: "Text Recognition (OCR)", description: "Detect 1D barcodes and 2D QR payloads.", icon: "qrcode.viewfinder", color: .green)
                    }
                    
                    NavigationLink(destination: BarcodeView()) {
                        FeatureCardView(
                            title: "Barcode & QR Scanner",
                            description: "Detect 1D barcodes and 2D QR payloads.",
                            icon: "qrcode.viewfinder",
                            color: .green
                        )
                    }
                    
                    NavigationLink(destination: FaceView()) {
                        FeatureCardView(
                            title: "Face Detector",
                            description: "Locate human faces and overlay bounding boxes.",
                            icon: "person.crop.artframe",
                            color: .orange
                        )
                    }
                    
                    NavigationLink(destination: FaceLandmarksView()) {
                        FeatureCardView(
                            title: "Face Landmarks",
                            description: "Trace facial features including eyes, nose, and lips.",
                            icon: "face.dashed",
                            color: .purple
                        )
                    }
                }
                .padding()
            }
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.inline)
            
        }
        
    }
}

// MARK: - Feature Card View Component
struct FeatureCardView: View {
    
    let title: String
    let description: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 54, height: 54)
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.primary)
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.leading)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.footnote)
                .fontWeight(.semibold)
                .foregroundColor(Color(.tertiaryLabel))
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(14)
    }
}

#Preview {
    DashboardView()
}
