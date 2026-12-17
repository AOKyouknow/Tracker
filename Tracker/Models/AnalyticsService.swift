//
//  AnalyticsService.swift
//  Tracker
//
//  Created by Алик on 15.12.2026.
//

import Foundation

import Foundation
import AppMetricaCore

enum AnalyticsEvent: String {
    case open
    case close
    case click
}

enum AnalyticsScreen: String {
    case main = "Main"
}

enum AnalyticsItem: String {
    case addTrack = "add_track"
    case track = "track"
    case filter = "filter"
    case edit = "edit"
    case delete = "delete"
}

final class AnalyticsService {
    
    static let shared = AnalyticsService()
    
    private init() {}
    
    func report(event: AnalyticsEvent, screen: AnalyticsScreen, item: AnalyticsItem? = nil) {
        var parameters: [AnyHashable: Any] = [
            "event": event.rawValue,
            "screen": screen.rawValue
        ]
        
        if let item = item {
            parameters["item"] = item.rawValue
        }
        
        AppMetrica.reportEvent(name: "ui_event", parameters: parameters) { error in
            print("REPORT ERROR: \(error.localizedDescription)")
        }
        
        print("[Analytics] Sent event: \(parameters)")
    }
}
