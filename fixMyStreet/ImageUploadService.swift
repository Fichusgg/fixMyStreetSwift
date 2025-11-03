import Foundation
import Supabase
import UIKit

class ImageUploadService {
    static let shared = ImageUploadService()
    private let supabase = SupabaseManager.shared.client
    private let bucketName = "report-images"
    
    // Upload an image and return the public URL
    func uploadImage(_ image: UIImage, reportId: String? = nil) async throws -> String {
        // Compress image to JPEG
        guard let imageData = image.jpegData(compressionQuality: 0.7) else {
            throw ImageUploadError.compressionFailed
        }
        
        print("📸 Compressing image...")
        print("   - Original size: \(imageData.count / 1024)KB")
        
        // Generate unique filename
        let timestamp = Int(Date().timeIntervalSince1970)
        let randomString = UUID().uuidString.prefix(8)
        let fileName = reportId != nil ?
            "\(reportId!)-\(timestamp).jpg" :
            "temp-\(timestamp)-\(randomString).jpg"
        
        print("📤 Uploading image to Supabase Storage...")
        print("   - Filename: \(fileName)")
        
        // Upload to Supabase Storage (updated API)
        let path = try await supabase.storage
            .from(bucketName)
            .upload(
                fileName,
                data: imageData,
                options: FileOptions(
                    contentType: "image/jpeg"
                )
            )
        
        print("✅ Image uploaded successfully")
        print("   - Path: \(path)")
        
        // Get public URL
        let publicURL = try supabase.storage
            .from(bucketName)
            .getPublicURL(path: fileName)
        
        print("   - Public URL: \(publicURL)")
        
        return publicURL.absoluteString
    }
    
    // Delete an image from storage
    func deleteImage(url: String) async throws {
        // Extract filename from URL
        guard let filename = url.components(separatedBy: "/").last else {
            throw ImageUploadError.invalidURL
        }
        
        print("🗑️ Deleting image: \(filename)")
        
        try await supabase.storage
            .from(bucketName)
            .remove(paths: [filename])
        
        print("✅ Image deleted successfully")
    }
}

enum ImageUploadError: Error, LocalizedError {
    case compressionFailed
    case invalidURL
    
    var errorDescription: String? {
        switch self {
        case .compressionFailed:
            return "Failed to compress image"
        case .invalidURL:
            return "Invalid image URL"
        }
    }
}
