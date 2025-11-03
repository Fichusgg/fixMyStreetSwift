//
//  ReportService.swift
//  fixMyStreet
//
//  Created by Filip Jaern on 28/10/2025.
//


// FILE 3: Services/ReportService.swift
// Create this new file in the Services folder

import Foundation
import Supabase

class ReportService {
    static let shared = ReportService()
    private let supabase = SupabaseManager.shared.client
    
    // Create a new report
    func createReport(_ report: Report) async throws -> Report {
        print("📝 Report data being sent:")
        print("   - Issue Type: \(report.issueType)")
        print("   - Address: \(report.userAddress ?? "nil")")
        print("   - Description: \(report.description ?? "nil")")
        print("   - Latitude: \(report.latitude)")
        print("   - Longitude: \(report.longitude)")
        print("   - State: \(report.state)")
        print("   - ID: \(report.id?.description ?? "nil (will be auto-generated)")")
        print("   - Created At: \(report.createdAt?.description ?? "nil (will be auto-generated)")")
        
        let response = try await supabase
            .from("Reports")
            .insert(report)
            .select()
            .single()
            .execute()
        
        let createdReport = try JSONDecoder().decode(Report.self, from: response.data)
        
        print("✅ Report received back from database:")
        print("   - ID: \(createdReport.id?.description ?? "nil")")
        print("   - Created At: \(createdReport.createdAt?.description ?? "nil")")
        
        return createdReport
    }
    
    // Get reports within a radius (in kilometers)
    func getNearbyReports(latitude: Double, longitude: Double, radiusKm: Double = 5.0) async throws -> [Report] {
        print("🔍 Fetching nearby reports...")
        print("   - User location: \(latitude), \(longitude)")
        print("   - Radius: \(radiusKm)km")
        
        let response = try await supabase
            .from("Reports")
            .select()
            .execute()
        
        let allReports = try JSONDecoder().decode([Report].self, from: response.data)
        print("   - Total reports in database: \(allReports.count)")
        
        // Filter reports within radius
        let nearbyReports = allReports.filter { report in
            let distance = calculateDistance(
                lat1: latitude,
                lon1: longitude,
                lat2: report.latitude,
                lon2: report.longitude
            )
            return distance <= radiusKm
        }
        
        print("   - Reports within \(radiusKm)km: \(nearbyReports.count)")
        
        return nearbyReports
    }
    
    // Admin only: Get all reports
    func getAllReports() async throws -> [Report] {
        print("👑 Admin: Fetching all reports...")
        
        let response = try await supabase
            .from("Reports")
            .select()
            .order("created_at", ascending: false)
            .execute()
        
        let reports = try JSONDecoder().decode([Report].self, from: response.data)
        print("   - Total reports: \(reports.count)")
        
        return reports
    }
    
    // Admin only: Update report state
    func updateReportState(reportId: Int, newState: Int) async throws {
        print("👑 Admin: Updating report \(reportId) to state \(newState)")
        
        try await supabase
            .from("Reports")
            .update(["state": newState])
            .eq("id", value: reportId)
            .execute()
        
        print("   ✅ Report state updated")
    }
    
    // Admin only: Delete report
    func deleteReport(reportId: Int) async throws {
        print("👑 Admin: Deleting report \(reportId)")
        
        try await supabase
            .from("Reports")
            .delete()
            .eq("id", value: reportId)
            .execute()
        
        print("   ✅ Report deleted")
    }
    
    // Calculate distance between two coordinates (Haversine formula)
    private func calculateDistance(lat1: Double, lon1: Double, lat2: Double, lon2: Double) -> Double {
        let earthRadius = 6371.0 // Earth's radius in kilometers
        
        let dLat = (lat2 - lat1) * .pi / 180.0
        let dLon = (lon2 - lon1) * .pi / 180.0
        
        let a = sin(dLat / 2) * sin(dLat / 2) +
                cos(lat1 * .pi / 180.0) * cos(lat2 * .pi / 180.0) *
                sin(dLon / 2) * sin(dLon / 2)
        
        let c = 2 * atan2(sqrt(a), sqrt(1 - a))
        
        return earthRadius * c
    }
}
