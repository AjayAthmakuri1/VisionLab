//
//  BarcodeView.swift
//  VisionLab
//
//  Created by Ajay Athmakuri  on 14/08/26.
//  Copyright © 2026 Ajay Athmakuri. All rights reserved.


import SwiftUI
import PhotosUI

struct BarcodeView: View {
    @StateObject private var viewModel = BarcodeViewModel()
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var selectedImage: UIImage? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // MARK: - Image Preview
                    if let image = selectedImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 260)
                            .cornerRadius(12)
                    } else {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(.secondarySystemBackground))
                                .frame(height: 180)

                            VStack(spacing: 8) {
                                Image(systemName: "qrcode.viewfinder")
                                    .font(.system(size: 44))
                                    .foregroundColor(.accentColor)
                                Text("Select a photo with QR or Barcode")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }

                    // MARK: - Photo Picker
                    PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                        Label(selectedImage == nil ? "Select Photo" : "Change Photo", systemImage: "photo.on.rectangle")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.accentColor)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }

                    // MARK: - Results Area
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Detected Barcodes (\(viewModel.barcodes.count))")
                            .font(.headline)

                        if viewModel.isLoading {
                            ProgressView("Scanning image...")
                                .frame(maxWidth: .infinity, minHeight: 100)
                        } else if viewModel.barcodes.isEmpty {
                            Text("No QR codes or barcodes detected.")
                                .foregroundColor(.secondary)
                                .frame(maxWidth: .infinity, minHeight: 80)
                        } else {
                            ForEach(viewModel.barcodes) { item in
                                BarcodeRowView(item: item)
                                Divider()
                            }
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)
                }
                .padding()
            }
            .navigationTitle("Barcode Scanner")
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
}

// MARK: - Barcode Item Row Subview
struct BarcodeRowView: View {
    let item: BarcodeItem
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                // Symbology Badge
                Text(item.readableSymbology)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.accentColor.opacity(0.15))
                    .foregroundColor(.accentColor)
                    .cornerRadius(6)
                
                Spacer()
                
                // Copy Payload Button
                Button(action: {
                    UIPasteboard.general.string = item.payload
                }) {
                    Image(systemName: "doc.on.doc")
                        .font(.subheadline)
                }
                .buttonStyle(.borderless)
            }
            
            // Decoded String Content
            Text(item.payload)
                .font(.body)
                .textSelection(.enabled)
            
            // Open Link Button (if barcode contains a valid web URL)
            if let url = URL(string: item.payload), url.scheme == "http" || url.scheme == "https" {
                Link(destination: url) {
                    Label("Open Link", systemImage: "arrow.up.right.square")
                        .font(.caption)
                }
                .padding(.top, 2)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    BarcodeView()
}
