//
//  FaceLandmarksView.swift
//  VisionLab
//
//  Created by Ajay Athmakuri  on 03/09/26.
//  Copyright © 2026 Ajay Athmakuri. All rights reserved.


import SwiftUI
import PhotosUI

struct FaceLandmarksView: View {
    @StateObject private var viewModel = FaceLandmarksViewModel()
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var selectedImage: UIImage? = nil
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // MARK: - Image with Landmarks Overlay
                    if let image = selectedImage {
                        ZStack {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFit()
                                .cornerRadius(12)
                                .overlay(
                                    GeometryReader { geometry in
                                        ForEach(viewModel.faceItems) { face in
                                            ForEach(face.regions) { region in
                                                drawPath(for: region, boundingBox: face.boundingBox, containerSize: geometry.size)
                                                    .stroke(Color.cyan, lineWidth: 2)
                                            }
                                        }
                                    }
                                )
                        }
                        .frame(maxHeight: 350)
                    } else {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(.secondarySystemBackground))
                                .frame(height: 200)
                            
                            VStack(spacing: 8) {
                                Image(systemName: "face.dashed")
                                    .font(.system(size: 44))
                                    .foregroundColor(.accentColor)
                                Text("Select a photo with faces to map landmarks")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    
                    // MARK: - Photo Picker Button
                    PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                        Label(selectedImage == nil ? "Select Photo" : "Change Photo", systemImage: "photo.on.rectangle")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.accentColor)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                    
                    // MARK: - Results Summary
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Detected Faces with Landmarks: \(viewModel.faceItems.count)")
                            .font(.headline)
                        
                        if viewModel.isLoading {
                            ProgressView("Mapping facial features...")
                        } else if let error = viewModel.errorMessage {
                            Text(error).foregroundColor(.red)
                        } else if viewModel.faceItems.isEmpty && selectedImage != nil {
                            Text("No facial landmarks detected.")
                                .foregroundColor(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)
                }
                .padding()
            }
            .navigationTitle("Face Landmarks")
            .onChange(of: selectedPhotoItem) { newItem in
                Task {
                    if let image = await newItem?.loadUIImage() {
                        selectedImage = image
                        viewModel.processImage(image)
                    }
                }
            }
        }
    }
    
    // Maps bounding-box relative Vision points to full SwiftUI view coordinates
    private func drawPath(for region: LandmarkRegion, boundingBox: CGRect, containerSize: CGSize) -> Path {
        var path = Path()
        guard let firstPoint = region.points.first else { return path }
        
        let startPoint = convertPoint(firstPoint, boundingBox: boundingBox, containerSize: containerSize)
        path.move(to: startPoint)
        
        for point in region.points.dropFirst() {
            let converted = convertPoint(point, boundingBox: boundingBox, containerSize: containerSize)
            path.addLine(to: converted)
        }
        
        return path
    }
    
    private func convertPoint(_ point: CGPoint, boundingBox: CGRect, containerSize: CGSize) -> CGPoint {
        // Translate region point relative to face bounding box
        let imgX = boundingBox.origin.x + (point.x * boundingBox.width)
        let imgY = boundingBox.origin.y + (point.y * boundingBox.height)
        
        // Flip Vision Y-axis to match SwiftUI coordinate system
        let screenX = imgX * containerSize.width
        let screenY = (1.0 - imgY) * containerSize.height
        
        return CGPoint(x: screenX, y: screenY)
    }
}

#Preview {
    FaceLandmarksView()
}
