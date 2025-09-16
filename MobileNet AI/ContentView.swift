//
//  ContentView.swift
//  MobileNet AI
//
//  Created by Sylvan  on 14/09/2025.
//

//import CoreML
import SwiftUI
import PhotosUI
import Vision

struct ContentView: View {
    @State private var selectedImage: UIImage?
    @State private var classificationResult: String = "Pick an image to classify"
    @State private var showImagePicker: Bool = false

    var body: some View {
        VStack(spacing: 20) {
            if let selectedImage {
                Image(uiImage: selectedImage)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 300)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .shadow(radius: 4)
            } else {
                Rectangle()
                    .fill(Color.gray.opacity(0.2))
                    .frame(height: 300)
                    .overlay(Text("No image selected"))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }

            Text(classificationResult)
                .font(.headline)
                .padding()

            Button("Choose Photo") {
                showImagePicker = true
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .photosPicker(isPresented: $showImagePicker, selection: Binding(
            get: { nil },
            set: { newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                       let uiImage = UIImage(data: data) {
                        selectedImage = uiImage
                        classifyImage(uiImage)
                    }
                }
            }
        ))
    }

    private func classifyImage(_ image: UIImage) {
        guard let ciImage = CIImage(image: image) else {
            classificationResult = "Failed to create CIImage."
            return
        }

        guard let model = try? VNCoreMLModel(for: MobileNetV2(configuration: MLModelConfiguration()).model) else {
            classificationResult = "Failed to load model."
            return
        }

        let request = VNCoreMLRequest(model: model) { request, error in
            guard let results = request.results as? [VNClassificationObservation], let top = results.first else {
                return
            }
            DispatchQueue.main.async {
                classificationResult = "I think this is: \(top.identifier) with \(Int(top.confidence * 100))% confidence"
            }
        }

        let handler = VNImageRequestHandler(ciImage: ciImage)
        DispatchQueue.global(qos: .userInitiated).async {
            try? handler.perform([request])
        }
    }
}

#Preview {
    ContentView()
}
