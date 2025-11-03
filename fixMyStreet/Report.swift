//
//  Report.swift
//  fixMyStreet
//
//  Created by Filip Jaern on 28/10/2025.
//


// FILE 1: Models/Report.swift
// Create this new file in your Models folder

import Foundation

struct Report: Codable, Identifiable {
    let id: Int?
    let createdAt: String?
    let issueType: String
    let userAddress: String?
    let description: String?
    let state: Int
    let latitude: Double
    let longitude: Double
    let imageUrl: String? // NEW: Store image URL
    
    enum CodingKeys: String, CodingKey {
        case id
        case createdAt = "created_at"
        case issueType
        case userAddress
        case description
        case state
        case latitude
        case longitude
        case imageUrl = "image_url" // Maps to database column
    }
    
    init(id: Int? = nil,
         createdAt: String? = nil,
         issueType: String,
         userAddress: String?,
         description: String?,
         state: Int = 0,
         latitude: Double,
         longitude: Double,
         imageUrl: String? = nil) { // NEW parameter
        self.id = id
        self.createdAt = createdAt
        self.issueType = issueType
        self.userAddress = userAddress
        self.description = description
        self.state = state
        self.latitude = latitude
        self.longitude = longitude
        self.imageUrl = imageUrl // NEW assignment
    }
    
    // Computed property to get Date from the string
    var createdDate: Date? {
        guard let createdAt = createdAt else { return nil }
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: createdAt)
    }
    
    // Formatted date string for display
    var formattedDate: String {
        guard let date = createdDate else { return "Unknown date" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}

enum ReportState: Int, CaseIterable {
    case pending = 0
    case inProgress = 1
    case resolved = 2
    case rejected = 3
    
    var displayName: String {
        switch self {
        case .pending: return "Pending"
        case .inProgress: return "In Progress"
        case .resolved: return "Resolved"
        case .rejected: return "Rejected"
        }
    }
    
    var color: String {
        switch self {
        case .pending: return "yellow"
        case .inProgress: return "blue"
        case .resolved: return "green"
        case .rejected: return "red"
        }
    }
}
