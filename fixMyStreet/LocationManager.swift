//
//  LocationManager.swift
//  fixMyStreet
//
//  Created by Filip Jaern on 26/10/2025.
//


//
//  LocationManager.swift
//  fixMyStreet
//

import SwiftUI
import Foundation
import CoreLocation
import MapKit

@Observable
class LocationManager: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    var userLocation: CLLocationCoordinate2D?
    var userAddress: String = "Fetching address..."
    
    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
    }
    
    func requestLocation() {
        manager.requestWhenInUseAuthorization()
        manager.requestLocation()
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else { return }
        userLocation = location.coordinate
        
        // Reverse geocode to get address
        let geocoder = CLGeocoder()
        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, error in
            guard let placemark = placemarks?.first, error == nil else {
                self?.userAddress = "Address unavailable"
                return
            }
            
            // Format address
            var addressComponents: [String] = []
            if let street = placemark.thoroughfare {
                addressComponents.append(street)
            }
            if let number = placemark.subThoroughfare {
                addressComponents.append(number)
            }
            if let city = placemark.locality {
                addressComponents.append(city)
            }
            
            self?.userAddress = addressComponents.isEmpty ? "Address unavailable" : addressComponents.joined(separator: ", ")
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location error: \(error.localizedDescription)")
        userAddress = "Unable to get location"
    }
}
