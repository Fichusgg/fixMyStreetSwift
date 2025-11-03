//
//  SelectIssueView.swift
//  fixMyStreet
//
//  Created by Filip Jaern on 26/10/2025.
//


import SwiftUI
import MapKit
import PhotosUI

struct SelectIssueCard: View {
    @Binding var selectedIssue: String?
    let onClose: () -> Void
    let themeManager: ThemeManager // Add ThemeManager parameter
    
    let issues = ["Water Leak", "Broken Lamp", "Pothole", "Graffiti", "Trash", "Other"]
    
    var body: some View {
        ZStack(alignment: .top) {
            // Background changes with dark mode - same logic as SettingsCard
            (themeManager.isDarkMode ? Color.black : Color.white)
            
            VStack(spacing: 20) {
                HStack {
                    Text("Select Issue Type")
                        .font(.title3)
                        .bold()
                        .foregroundColor(themeManager.isDarkMode ? .white : .black)
                    Spacer()
                    Button(action: onClose) {
                        Image(systemName: "xmark")
                            .font(.headline)
                            .foregroundColor(themeManager.isDarkMode ? .white : .black)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 20)
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 20) {
                        ForEach(issues, id: \.self) { issue in
                            IssueCard(
                                title: issue,
                                isSelected: selectedIssue == issue,
                                isDarkMode: themeManager.isDarkMode,
                                onTap: {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        selectedIssue = issue
                                    }
                                }
                            )
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 15)
                }
                .padding(.bottom, 20)
            }
        }
        .frame(height: 300)
        .clipShape(
            .rect(
                topLeadingRadius: 25,
                topTrailingRadius: 25
            )
        )
        .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: -5)
    }
}

// MARK: - Issue Card
struct IssueCard: View {
    let title: String
    let isSelected: Bool
    let isDarkMode: Bool
    let onTap: () -> Void
    
    // SF Symbol for each issue type
    var symbolName: String {
        switch title {
        case "Water Leak":
            return "drop.fill"
        case "Broken Lamp":
            return "lightbulb.slash.fill"
        case "Pothole":
            return "road.lanes"
        case "Graffiti":
            return "paintbrush.fill"
        case "Trash":
            return "trash.fill"
        case "Other":
            return "ellipsis.circle.fill"
        default:
            return "exclamationmark.triangle.fill"
        }
    }
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 12) {
                Image(systemName: symbolName)
                    .font(.system(size: 40))
                    .foregroundColor(isSelected ? .black : (isDarkMode ? .white : .gray))
                
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(isSelected ? .black : (isDarkMode ? .white : .gray))
            }
            .frame(width: 120, height: 140)
            .background(isSelected ? Color.yellow.opacity(0.8) : (isDarkMode ? Color.white.opacity(0.1) : Color.gray.opacity(0.2)))
            .cornerRadius(15)
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(isSelected ? Color.yellow : Color.clear, lineWidth: 3)
            )
        }
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}


// MARK: - Report Confirmation Card




struct ReportConfirmationCard: View {
    let selectedIssue: String
    let userAddress: String
    let userLocation: CLLocationCoordinate2D?
    let onClose: () -> Void
    let onConfirm: () -> Void
    
    @State private var address: String = ""
    @State private var description: String = ""
    @State private var selectedImage: UIImage?
    @State private var showImagePicker = false
    @State private var isSubmitting = false
    @State private var errorMessage: String?
    @State private var uploadProgress: String = ""
    
    var body: some View {
        ZStack(alignment: .top) {
            Color.white
            
            ScrollView {
                VStack(spacing: 16) {
                    HStack {
                        Text("Report Confirmation")
                            .font(.title3)
                            .bold()
                        Spacer()
                        Button(action: onClose) {
                            Image(systemName: "xmark")
                                .font(.headline)
                        }
                        .disabled(isSubmitting)
                    }
                    .padding(.horizontal)
                    .padding(.top, 20)
                    
                    if let error = errorMessage {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.red)
                            Text(error)
                                .foregroundColor(.red)
                                .font(.caption)
                        }
                        .padding()
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(8)
                        .padding(.horizontal)
                    }
                    
                    if !uploadProgress.isEmpty {
                        HStack {
                            ProgressView()
                                .scaleEffect(0.8)
                            Text(uploadProgress)
                                .font(.caption)
                                .foregroundColor(.blue)
                        }
                        .padding(.horizontal)
                    }
                    
                    VStack(spacing: 12) {
                        // Issue Type (pre-filled)
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Issue Type")
                                .font(.caption)
                                .foregroundColor(.gray)
                            
                            TextField("Issue", text: .constant(selectedIssue))
                                .textFieldStyle(.roundedBorder)
                                .disabled(true)
                        }
                        
                        // Image Upload Section
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Photo (Optional)")
                                .font(.caption)
                                .foregroundColor(.gray)
                            
                            if let image = selectedImage {
                                // Show selected image
                                ZStack(alignment: .topTrailing) {
                                    Image(uiImage: image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(height: 200)
                                        .clipped()
                                        .cornerRadius(12)
                                    
                                    // Remove button
                                    Button(action: {
                                        selectedImage = nil
                                    }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.title2)
                                            .foregroundColor(.white)
                                            .background(Color.black.opacity(0.6))
                                            .clipShape(Circle())
                                    }
                                    .padding(8)
                                    .disabled(isSubmitting)
                                }
                            } else {
                                // Image picker button
                                Button(action: { showImagePicker = true }) {
                                    Rectangle()
                                        .fill(Color.gray.opacity(0.2))
                                        .frame(height: 150)
                                        .overlay(
                                            VStack(spacing: 8) {
                                                Image(systemName: "camera.fill")
                                                    .font(.largeTitle)
                                                    .foregroundColor(.gray)
                                                Text("Upload Picture")
                                                    .foregroundColor(.gray)
                                            }
                                        )
                                        .cornerRadius(12)
                                }
                                .disabled(isSubmitting)
                            }
                        }
                        
                        // Address (editable, pre-filled with user location)
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Address")
                                .font(.caption)
                                .foregroundColor(.gray)
                            
                            TextField("Address", text: $address)
                                .textFieldStyle(.roundedBorder)
                                .disabled(isSubmitting)
                            
                            // Show coordinates if available
                            if let location = userLocation {
                                Text("📍 \(String(format: "%.6f", location.latitude)), \(String(format: "%.6f", location.longitude))")
                                    .font(.caption2)
                                    .foregroundColor(.gray)
                            }
                        }
                        
                        // Description
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Description (Optional)")
                                .font(.caption)
                                .foregroundColor(.gray)
                            
                            TextEditor(text: $description)
                                .frame(height: 100)
                                .padding(4)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.gray.opacity(0.3))
                                )
                                .disabled(isSubmitting)
                        }
                        
                        // Confirm Button
                        Button(action: submitReport) {
                            HStack {
                                if isSubmitting {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    Text("Submitting...")
                                } else {
                                    Text("Confirm Report")
                                }
                            }
                            .font(.system(size: 20, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(isSubmitting ? Color.gray : Color.black)
                            .foregroundColor(.white)
                            .cornerRadius(25)
                        }
                        .disabled(isSubmitting || userLocation == nil)
                        .padding(.top, 10)
                        
                        if userLocation == nil {
                            Text("⚠️ Waiting for location...")
                                .font(.caption)
                                .foregroundColor(.orange)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 40)
                }
            }
        }
        .frame(height: UIScreen.main.bounds.height * 0.75)
        .clipShape(
            .rect(
                topLeadingRadius: 25,
                topTrailingRadius: 25
            )
        )
        .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: -5)
        .onAppear {
            address = userAddress
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(image: $selectedImage)
        }
    }
    
    private func submitReport() {
        guard let location = userLocation else {
            errorMessage = "Location not available. Please try again."
            return
        }
        
        print("🚀 Starting report submission...")
        isSubmitting = true
        errorMessage = nil
        uploadProgress = ""
        
        Task {
            do {
                var imageUrl: String? = nil
                
                // Upload image if selected
                if let image = selectedImage {
                    uploadProgress = "Uploading image..."
                    imageUrl = try await ImageUploadService.shared.uploadImage(image)
                    print("✅ Image uploaded: \(imageUrl ?? "nil")")
                }
                
                uploadProgress = "Creating report..."
                
                let report = Report(
                    issueType: selectedIssue,
                    userAddress: address.isEmpty ? userAddress : address,
                    description: description.isEmpty ? nil : description,
                    latitude: location.latitude,
                    longitude: location.longitude,
                    imageUrl: imageUrl
                )
                
                print("📤 Sending report to Supabase...")
                let createdReport = try await ReportService.shared.createReport(report)
                print("✅ Report created successfully with ID: \(createdReport.id ?? 0)")
                
                // Wait a moment to ensure the database transaction completes
                try await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
                
                await MainActor.run {
                    print("✅ Calling onConfirm callback")
                    isSubmitting = false
                    uploadProgress = ""
                    onConfirm()
                }
            } catch {
                print("❌ Error creating report: \(error)")
                print("❌ Error details: \(error.localizedDescription)")
                
                await MainActor.run {
                    isSubmitting = false
                    uploadProgress = ""
                    errorMessage = "Failed to submit report: \(error.localizedDescription)"
                }
            }
        }
    }
}

// MARK: - Image Picker
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .photoLibrary
        picker.allowsEditing = true
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let editedImage = info[.editedImage] as? UIImage {
                parent.image = editedImage
            } else if let originalImage = info[.originalImage] as? UIImage {
                parent.image = originalImage
            }
            
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}
