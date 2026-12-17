//
//  FaceView.swift
//  VisionLab
//
//  Created by Ajay Athmakuri  on 26/08/26.
//  Copyright © 2026 Ajay Athmakuri. All rights reserved.


import SwiftUI
import PhotosUI

struct FaceView: View {
    @StateObject private var viewModel = FaceViewModel()
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var selectedImage: UIImage? = nil
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // MARK: - Image with Face Overlay
                    if let image = selectedImage {
                        ZStack {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFit()
                                .cornerRadius(12)
                                .overlay(
                                    GeometryReader { geometry in
                                        ForEach(viewModel.faces) { face in
                                            let rect = convertRect(face.boundingBox, containerSize: geometry.size)
                                            Rectangle()
                                                .path(in: rect)
                                                .stroke(Color.yellow, lineWidth: 3)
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
                                Image(systemName: "person.crop.artframe")
                                    .font(.system(size: 44))
                                    .foregroundColor(.accentColor)
                                Text("Select a photo with human faces")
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
                        Text("Detected Faces: \(viewModel.faces.count)")
                            .font(.headline)
                        
                        if viewModel.isLoading {
                            ProgressView("Analyzing faces...")
                        } else if let error = viewModel.errorMessage {
                            Text(error).foregroundColor(.red)
                        } else if viewModel.faces.isEmpty && selectedImage != nil {
                            Text("No human faces detected in this image.")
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
            .navigationTitle("Face Detector")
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
    
    // Converts Vision's bottom-left origin to SwiftUI's top-left origin
    private func convertRect(_ boundingBox: CGRect, containerSize: CGSize) -> CGRect {
        let width = boundingBox.width * containerSize.width
        let height = boundingBox.height * containerSize.height
        let x = boundingBox.origin.x * containerSize.width
        let y = (1.0 - boundingBox.origin.y - boundingBox.height) * containerSize.height
        
        return CGRect(x: x, y: y, width: width, height: height)
    }
}

#Preview {
    FaceView()
}
