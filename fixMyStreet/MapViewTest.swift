//
//  MapViewTest.swift
//  fixMyStreet
//
//  Created by Filip Jaern on 23/10/2025.
//

import MapKit
import SwiftUI

/*
 

struct MapViewTest: View{
    //this will have to be state var when it moves
    let cameraPosition: MapCameraPosition = .region(.init(center: .init(latitude: 37.3346, longitude: -122.0090), latitudinalMeters: 1300, longitudinalMeters: 1300))
    
    
    let locationManager = CLLocationManager()
    
    var body: some View{
        Map(initialPosition: cameraPosition) {
            //Map stuff
            //Marker("Visitor", systemImage: "figure.walk", coordinate: .appleVisitorCenter)
            
            UserAnnotation()
        }
        .onAppear(){
            locationManager.requestWhenInUseAuthorization()
        }
        .mapControls {
            MapUserLocationButton()
            MapCompass()
            MapScaleView()
        }
        .mapStyle(.standard(elevation: .flat, emphasis: .muted))
        .colorScheme(.dark)
    }
    
    func getUserLocation() async -> CLLocationCoordinate2D? {
        let updates = CLLocationUpdate.liveUpdates()
        
        do {
            let update = try await updates.first { $0.location?.coordinate != nil }
            return update?.location?.coordinate
            
        } catch{
            print("Can not get user location")
            return nil
        }
    }
}


#Preview{
    MapViewTest()
}

extension CLLocationCoordinate2D {
    static let homeStreet = CLLocationCoordinate2D(latitude: -23.65146, longitude: -46.69457)
    static let appleHQ = CLLocationCoordinate2D(latitude: 37.3346, longitude: -122.0090)
    static let appleVisitorCenter = CLLocationCoordinate2D(latitude: 37.332753, longitude: -122.005372)
}

 */

import MapKit
import SwiftUI

struct MapViewTest: View {
    let isDarkMode: Bool
    @State private var cameraPosition: MapCameraPosition = .automatic
    
    let locationManager = CLLocationManager()
    
    var body: some View {
        Map(position: $cameraPosition) {
            UserAnnotation()
        }
        .onAppear() {
            locationManager.requestWhenInUseAuthorization()
            // Center on user location when map appears
            centerOnUserLocation()
        }
        .mapControls {
            MapUserLocationButton()
            MapCompass()
            MapScaleView()
        }
        .mapStyle(isDarkMode ? .standard(elevation: .flat, emphasis: .muted) : .standard(elevation: .flat))
        .colorScheme(isDarkMode ? .dark : .light)
    }
    
    private func centerOnUserLocation() {
        Task {
            // Get user location
            let updates = CLLocationUpdate.liveUpdates()
            
            do {
                if let update = try await updates.first(where: { $0.location != nil }) {
                    if let location = update.location {
                        // Center map on user with appropriate zoom
                        await MainActor.run {
                            cameraPosition = .region(
                                MKCoordinateRegion(
                                    center: location.coordinate,
                                    latitudinalMeters: 1000,
                                    longitudinalMeters: 1000
                                )
                            )
                        }
                    }
                }
            } catch {
                print("Could not get user location: \(error)")
            }
        }
    }
}
