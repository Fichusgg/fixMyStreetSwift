//
//  SettingsCard.swift
//  fixMyStreet
//
//  Created by Filip Jaern on 26/10/2025.
//

//
//  SettingsCard.swift
//  fixMyStreet
//
//  Created by Filip Jaern on 26/10/2025.
//

import SwiftUI

struct SettingsCard: View {
    let isExpanded: Bool
    let onTap: () -> Void
    @State private var notificationsEnabled = true
    @Bindable public var themeManager: ThemeManager
    
    var body: some View {
        ZStack(alignment: .top) {
            // Background that fills entire frame - changes with dark mode
            (themeManager.isDarkMode ? Color(red: 0.15, green: 0.15, blue: 0.15) : Color.white)
                .clipShape(
                    .rect(
                        topLeadingRadius: 25,
                        topTrailingRadius: 25
                    )
                )
                .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: -3)
            
            // Content on top
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("Settings")
                        .font(isExpanded ? .title3 : .title2)
                        .bold()
                        .foregroundColor(themeManager.isDarkMode ? .white : .black)
                    Spacer()
                    
                    Button(action: onTap) {
                        Image(systemName: "xmark")
                            .font(.headline)
                            .foregroundColor(themeManager.isDarkMode ? .white : .black)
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
                
                // Expanded content - always present, just hidden when collapsed
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Account Section
                        /*
                         VStack(alignment: .leading, spacing: 12) {
                             Text("Account")
                                 .font(.headline)
                                 .foregroundColor(.gray)
                                 .padding(.horizontal)
                             
                             VStack(spacing: 10) {
                                 SettingRow(
                                     title: "Profile",
                                     value: "USER",
                                     symbol: "person.circle.fill",
                                     isDarkMode: themeManager.isDarkMode
                                 )
                                 SettingRow(
                                     title: "Email",
                                     value: "user@email.com",
                                     symbol: "envelope.fill",
                                     isDarkMode: themeManager.isDarkMode
                                 )
                             }
                         }
                         */
                        
                        
                        // Preferences Section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Preferences")
                                .font(.headline)
                                .foregroundColor(.gray)
                                .padding(.horizontal)
                            
                            VStack(spacing: 10) {
                                SettingRow(
                                    title: "Language",
                                    value: "English",
                                    symbol: "globe",
                                    isDarkMode: themeManager.isDarkMode
                                )
                                SettingRow(
                                    title: "Region",
                                    value: "Brasil",
                                    symbol: "mappin.circle.fill",
                                    isDarkMode: themeManager.isDarkMode
                                )
                                /*
                                 // Toggle for notifications
                                 HStack {
                                     Image(systemName: "bell.fill")
                                         .foregroundColor(themeManager.isDarkMode ? .white : .primary)
                                     Text("Notifications")
                                         .foregroundColor(themeManager.isDarkMode ? .white : .primary)
                                     Spacer()
                                     Toggle("", isOn: $notificationsEnabled)
                                         .labelsHidden()
                                 }
                                 .padding()
                                 .background(themeManager.isDarkMode ? Color.white.opacity(0.1) : Color.gray.opacity(0.3))
                                 .cornerRadius(10)
                                 .padding(.horizontal)
                                 */
                                
                                // Toggle for dark mode
                                HStack {
                                    Image(systemName: "moon.fill")
                                        .foregroundColor(themeManager.isDarkMode ? .white : .primary)
                                    Text("Dark Mode")
                                        .foregroundColor(themeManager.isDarkMode ? .white : .primary)
                                    Spacer()
                                    Toggle("", isOn: $themeManager.isDarkMode)
                                        .labelsHidden()
                                }
                                .padding()
                                .background(themeManager.isDarkMode ? Color.white.opacity(0.1) : Color.gray.opacity(0.3))
                                .cornerRadius(10)
                                .padding(.horizontal)
                            }
                        }
                        
                        // App Section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("About")
                                .font(.headline)
                                .foregroundColor(.gray)
                                .padding(.horizontal)
                            
                            VStack(spacing: 10) {
                                SettingRow(
                                    title: "Help & Support",
                                    value: "",
                                    symbol: "questionmark.circle.fill",
                                    isDarkMode: themeManager.isDarkMode
                                )
                                SettingRow(
                                    title: "Privacy Policy",
                                    value: "",
                                    symbol: "lock.shield.fill",
                                    isDarkMode: themeManager.isDarkMode
                                )
                                SettingRow(
                                    title: "Terms of Service",
                                    value: "",
                                    symbol: "doc.text.fill",
                                    isDarkMode: themeManager.isDarkMode
                                )
                                SettingRow(
                                    title: "Version",
                                    value: "1.0.0",
                                    symbol: "info.circle.fill",
                                    isDarkMode: themeManager.isDarkMode
                                )
                            }
                        }
                        /*
                         // Sign Out Button
                         Button(action: {
                             // Sign out action
                             print("Sign out tapped")
                         }) {
                             HStack {
                                 Image(systemName: "rectangle.portrait.and.arrow.right")
                                 Text("Sign Out")
                                     .fontWeight(.semibold)
                             }
                             .frame(maxWidth: .infinity)
                             .padding()
                             .background(Color.red.opacity(0.1))
                             .foregroundColor(.red)
                             .cornerRadius(10)
                         }
                         .padding(.horizontal)
                         .padding(.top, 10)
                         */
                        
                    }
                    .padding(.vertical, 20)
                }
                .opacity(isExpanded ? 1 : 0)
            }
        }
    }
}

struct SettingRow: View {
    let title: String
    let value: String
    let symbol: String
    let isDarkMode: Bool
    
    var body: some View {
        HStack {
            Image(systemName: symbol)
                .foregroundColor(isDarkMode ? .white : .primary)
            Text(title)
                .foregroundColor(isDarkMode ? .white : .primary)
            Spacer()
            if !value.isEmpty {
                Text(value)
                    .foregroundColor(.gray)
                    .lineLimit(1)
            }
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.gray)
        }
        .padding()
        .background(isDarkMode ? Color.white.opacity(0.1) : Color.gray.opacity(0.3))
        .cornerRadius(10)
        .padding(.horizontal)
    }
}

/*
 #Preview {
     SettingsCard(isExpanded: true, onTap: {})
         .frame(height: 600)
 }
 
 */

