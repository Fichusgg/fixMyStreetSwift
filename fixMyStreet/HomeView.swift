import SwiftUI

struct HomeView: View {
    @State private var expandedCard: CardType? = nil
    @State private var reportingState: ReportingState = .idle
    @State private var selectedIssue: String? = nil
    @State private var showSuccessNotification = false
    @State private var locationManager = LocationManager()
    @State private var themeManager = ThemeManager()
    
    enum CardType {
        case issues, settings
    }
    
    enum ReportingState {
        case idle
        case selectingIssue
        case confirmingReport
        case success
    }
    
    var body: some View {
        ZStack {
            // Background map - changes with dark mode
            MapViewTest(isDarkMode: themeManager.isDarkMode)
            
            VStack(spacing: 0) {
                // Greeting - hides when reporting or card expanded, changes with dark mode
                VStack(alignment: .leading, spacing: 8) {
                    Text("GOOD MORNING!")
                        .font(.title2)
                        .fontWeight(.regular)
                        .foregroundColor(themeManager.isDarkMode ? .white : .black)
                    Text("USER")
                        .font(.largeTitle)
                        .bold()
                        .foregroundColor(themeManager.isDarkMode ? .white : .black)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)
                .padding(.top, 50)
                .opacity(expandedCard == nil && reportingState == .idle ? 1 : 0)
                
                Spacer()
                
                // Report Button - changes based on state
                if reportingState == .idle && expandedCard == nil {
                    ReportButton(title: "Report") {
                        // Fetch location when report is clicked
                        locationManager.requestLocation()
                        
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            reportingState = .selectingIssue
                        }
                    }
                    .padding(.bottom, 10)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                
                if reportingState == .selectingIssue && selectedIssue != nil {
                    ReportButton(title: "Report") {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            reportingState = .confirmingReport
                        }
                    }
                    .padding(.bottom, 10)
                    .transition(.scale.combined(with: .opacity))
                }
                
                // Bottom Cards - only show when idle
                if reportingState == .idle {
                    ZStack(alignment: .bottom) {
                        // Issues Nearby Card
                        IssuesNearbyCard(
                            isExpanded: expandedCard == .issues,
                            onTap: {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                    expandedCard = expandedCard == .issues ? nil : .issues
                                }
                            }
                        )
                        .frame(height: expandedCard == .issues ? UIScreen.main.bounds.height * 0.4 : 170)
                        .offset(y: expandedCard == nil ? 1 : 0)
                        .opacity(expandedCard == .settings ? 0 : 1)
                        .zIndex(expandedCard == .issues ? 1 : 0)
                        
                        // Settings Card - pass theme manager
                        SettingsCard(
                            isExpanded: expandedCard == .settings,
                            onTap: {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                    expandedCard = expandedCard == .settings ? nil : .settings
                                }
                            },
                            themeManager: themeManager
                        )
                        .frame(height: expandedCard == .settings ? UIScreen.main.bounds.height * 0.4 : 170)
                        .offset(y: expandedCard == nil ? 50 : 0)
                        .opacity(expandedCard == .issues ? 0 : 1)
                        .zIndex(expandedCard == .settings ? 1 : 0)
                    }
                    .animation(.spring(response: 0.45, dampingFraction: 0.85), value: expandedCard)
                }
                
                if reportingState == .selectingIssue {
                    SelectIssueCard(
                        selectedIssue: $selectedIssue,
                        onClose: {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                reportingState = .idle
                                selectedIssue = nil
                            }
                        },
                        themeManager: themeManager
                    )
                    .transition(.move(edge: .bottom))
                }
                
                // Confirm Report View
                if reportingState == .confirmingReport {
                    ReportConfirmationCard(
                        selectedIssue: selectedIssue ?? "Unknown Issue",
                        userAddress: locationManager.userAddress,
                        userLocation: locationManager.userLocation,
                        onClose: {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                reportingState = .idle
                                selectedIssue = nil
                            }
                        },
                        onConfirm: {
                            // This is called AFTER the report is successfully saved to Supabase
                            print("✅ onConfirm called - showing success")
                            
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                reportingState = .success
                                showSuccessNotification = true
                            }
                            
                            // Return to home after 2.5 seconds
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                    reportingState = .idle
                                    selectedIssue = nil
                                    showSuccessNotification = false
                                }
                            }
                        }
                    )
                    .transition(.move(edge: .bottom))
                }
            }
            .ignoresSafeArea(edges: .bottom)
            
            // Success Notification Overlay
            if showSuccessNotification {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .onTapGesture {
                        // Allow tapping to dismiss
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            reportingState = .idle
                            selectedIssue = nil
                            showSuccessNotification = false
                        }
                    }
                
                VStack(spacing: 20) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.green)
                    
                    Text("Issue Posted Successfully!")
                        .font(.title2)
                        .bold()
                        .foregroundColor(.white)
                    
                    Text("Thank you for reporting")
                        .font(.body)
                        .foregroundColor(.white.opacity(0.8))
                    
                    Text("Report saved to database ✅")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }
                .padding(40)
                .background(Color.white.opacity(0.15))
                .cornerRadius(20)
                .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: reportingState)
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: expandedCard)
    }
}

// MARK: - Report Button
struct ReportButton: View {
    let title: String
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 25, weight: .semibold))
                .frame(width: 300, height: 60)
                .background(Color.black)
                .foregroundColor(.white)
                .cornerRadius(30)
        }
    }
}

#Preview {
    HomeView()
}
