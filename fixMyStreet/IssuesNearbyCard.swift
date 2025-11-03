//
//  IssuesNearbyCard.swift
//  fixMyStreet
//
//  Created by Filip Jaern on 26/10/2025.
//

import SwiftUI

struct IssuesNearbyCard: View {
    let isExpanded: Bool
    let onTap: () -> Void
    @State private var searchText = ""
    @State private var nearbyReports: [Report] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    var body: some View {
        ZStack(alignment: .top) {
            // Background
            Color(red: 255/255, green: 193/255, blue: 59/255)
                .clipShape(
                    .rect(
                        topLeadingRadius: 25,
                        topTrailingRadius: 25
                    )
                )
                .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: -3)
                .animation(.spring(response: 0.45, dampingFraction: 0.85), value: isExpanded)
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("Issues Nearby")
                        .font(isExpanded ? .title3 : .title2)
                        .bold()
                    Spacer()
                    
                    Button(action: onTap) {
                        Image(systemName: "xmark")
                            .font(.headline)
                    }
                    .opacity(isExpanded ? 1 : 0)
                }
                .padding(.horizontal)
                .padding(.vertical, 15)
                .contentShape(Rectangle())
                .onTapGesture {
                    if !isExpanded {
                        onTap()
                    }
                }
                .animation(.spring(response: 0.45, dampingFraction: 0.85), value: isExpanded)
                
                // Expanded Content
                if isExpanded {
                    VStack {
                        TextField("Search", text: $searchText)
                            .textFieldStyle(.roundedBorder)
                            .padding(.horizontal)
                        
                        if isLoading {
                            ProgressView()
                                .padding()
                        } else if let error = errorMessage {
                            Text(error)
                                .foregroundColor(.red)
                                .font(.caption)
                                .padding()
                        } else {
                            ScrollView {
                                VStack(spacing: 12) {
                                    ForEach(filteredReports) { report in
                                        IssueRow(report: report)
                                    }
                                    
                                    if filteredReports.isEmpty {
                                        Text("No issues nearby")
                                            .foregroundColor(.white.opacity(0.7))
                                            .padding()
                                    }
                                }
                                .padding()
                            }
                        }
                    }
                    .frame(maxHeight: isExpanded ? .infinity : 0) // prevents early expansion
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .animation(.spring(response: 0.45, dampingFraction: 0.85), value: isExpanded)
                }
                
                Spacer(minLength: 0)
            }
        }
        .onChange(of: isExpanded) { _, expanded in
            if expanded {
                loadNearbyReports()
            }
        }
    }
    
    private var filteredReports: [Report] {
        if searchText.isEmpty {
            return nearbyReports
        }
        return nearbyReports.filter { report in
            report.issueType.localizedCaseInsensitiveContains(searchText) ||
            (report.userAddress?.localizedCaseInsensitiveContains(searchText) ?? false)
        }
    }
    
    private func loadNearbyReports() {
        let locationManager = LocationManager()
        locationManager.requestLocation()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            guard let userLocation = locationManager.userLocation else {
                errorMessage = "Location not available"
                return
            }
            
            isLoading = true
            errorMessage = nil
            
            Task {
                do {
                    let reports = try await ReportService.shared.getNearbyReports(
                        latitude: userLocation.latitude,
                        longitude: userLocation.longitude,
                        radiusKm: 5.0
                    )
                    
                    await MainActor.run {
                        self.nearbyReports = reports
                        self.isLoading = false
                    }
                } catch {
                    print("Error fetching nearby reports: \(error)")
                    await MainActor.run {
                        self.errorMessage = "Failed to load reports"
                        self.isLoading = false
                    }
                }
            }
        }
    }
}


struct IssueRow: View {
    let report: Report
    
    var body: some View {
        HStack(spacing: 12) {
            // Image thumbnail if available
            if let imageUrl = report.imageUrl, let url = URL(string: imageUrl) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(width: 80, height: 80)
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 80, height: 80)
                            .clipped()
                            .cornerRadius(8)
                    case .failure:
                        Image(systemName: "photo")
                            .font(.largeTitle)
                            .foregroundColor(.gray)
                            .frame(width: 80, height: 80)
                            .background(Color.gray.opacity(0.2))
                            .cornerRadius(8)
                    @unknown default:
                        EmptyView()
                    }
                }
            } else {
                // Placeholder icon if no image
                Image(systemName: getIconForIssue(report.issueType))
                    .font(.largeTitle)
                    .foregroundColor(.gray)
                    .frame(width: 80, height: 80)
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(8)
            }
            
            // Report details
            VStack(alignment: .leading, spacing: 4) {
                Text(report.userAddress ?? "Unknown location")
                    .font(.headline)
                    .lineLimit(1)
                
                Text(report.issueType)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                HStack {
                    Text(ReportState(rawValue: report.state)?.displayName ?? "Unknown")
                    Spacer()
                    Text(report.formattedDate)
                }
                .font(.caption)
                .foregroundColor(.gray)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(radius: 2)
    }
    
    private func getIconForIssue(_ issueType: String) -> String {
        switch issueType {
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
        default:
            return "exclamationmark.triangle.fill"
        }
    }
}



