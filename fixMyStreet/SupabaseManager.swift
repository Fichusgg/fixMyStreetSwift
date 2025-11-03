//
//  SupabaseManager.swift
//  fixMyStreet
//
//  Created by Filip Jaern on 28/10/2025.
//


// ============================================
// FILE 2: Services/SupabaseManager.swift
// Create this new file in a Services folder

import Foundation
import Supabase

class SupabaseManager {
    static let shared = SupabaseManager()
    
    let client: SupabaseClient
    
    private init() {
        // Replace with your Supabase URL and anon key
        let supabaseURL = URL(string: "https://mqldristzmqmuzoqvzre.supabase.co")!
        let supabaseKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im1xbGRyaXN0em1xbXV6b3F2enJlIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjE2NDU1NDUsImV4cCI6MjA3NzIyMTU0NX0.hGsRFlVWH-VRVYr-chstkSVoFPKGrMix3--MF89oxdM"
        
        client = SupabaseClient(supabaseURL: supabaseURL, supabaseKey: supabaseKey)
    }
}
