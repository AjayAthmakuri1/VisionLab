//
//  OCRView.swift
//  VisionLab
//
//  Created by Ajay Athmakuri  on 13/08/26.
//  Copyright © 2026 Ajay Athmakuri. All rights reserved.


import SwiftUI
import PhotosUI

struct OCRView: View {
    @StateObject private var viewModel = OCRViewModel()
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var selectedImage: UIImage? = nil
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // MARK: - Image Preview Section
                    Group {
                        if let image = selectedImage {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 280)
                                .cornerRadius(16)
                                .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
                        } else {
                            ZStack {
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color(.secondarySystemBackground))
                                    .frame(height: 180)
                                
                                VStack(spacing: 12) {
                                    Image(systemName: "doc.text.viewfinder")
                                        .font(.system(size: 48))
                                        .foregroundColor(.accentColor)
                                    Text("Select a photo with text to begin scanning")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                    
                    // MARK: - Photo Picker Button
                    PhotosPicker(
                        selection: $selectedPhotoItem,
                        matching: .images,
                        photoLibrary: .shared()
                    ) {
                        Label(selectedImage == nil ? "Select Photo" : "Change Photo", systemImage: "photo.on.rectangle")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.accentColor)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                    
                    // MARK: - Results Display Area
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Extracted Text")
                                .font(.headline)
                            
                            Spacer()
                            
                            if !viewModel.recognizedText.isEmpty && !viewModel.isLoading {
                                Button(action: copyToClipboard) {
                                    Label("Copy", systemImage: "doc.on.doc")
                                        .font(.subheadline)
                                }
                                .buttonStyle(.bordered)
                            }
                        }
                        
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.secondarySystemBackground))
                            
                            if viewModel.isLoading {
                                VStack(spacing: 12) {
                                    ProgressView()
                                    Text("Analyzing text with Vision...")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .padding()
                            } else if let error = viewModel.errorMessage {
                                Text(error)
                                    .foregroundColor(.red)
                                    .padding()
                            } else {
                                Text(viewModel.recognizedText.isEmpty ? "No text recognized yet." : viewModel.recognizedText)
                                    .font(.body)
                                    .padding()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .textSelection(.enabled)
                            }
                        }
                        .frame(minHeight: 140)
                    }
                }
                .padding()
            }
            .navigationTitle("Vision OCR")
            // iOS 16-compatible single-parameter closure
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
    
    // MARK: - Helper Methods
    private func copyToClipboard() {
        UIPasteboard.general.string = viewModel.recognizedText
    }
}

#Preview {
    OCRView()
}
