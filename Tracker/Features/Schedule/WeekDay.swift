//
//  WeekDay.swift
//  Tracker
//
//  Created by Алик on 08.11.2026.
//

import Foundation

enum WeekDay: String, Codable, CaseIterable {
    case monday = "Понедельник"
    case tuesday = "Вторник"
    case wednesday = "Среда"
    case thursday = "Четверг"
    case friday = "Пятница"
    case saturday = "Суббота"
    case sunday = "Воскресенье"
    
    var shortName: String {
        switch self {
        case .monday: return "Пн"
        case .tuesday: return "Вт"
        case .wednesday: return "Ср"
        case .thursday: return "Чт"
        case .friday: return "Пт"
        case .saturday: return "Сб"
        case .sunday: return "Вс"
        }
    }
    
    var localizedName: String {
        switch self {
        case .monday: return NSLocalizedString("weekDay.monday", comment: "")
        case .tuesday: return NSLocalizedString("weekDay.tuesday", comment: "")
        case .wednesday: return NSLocalizedString("weekDay.wednesday", comment: "")
        case .thursday: return NSLocalizedString("weekDay.thursday", comment: "")
        case .friday: return NSLocalizedString("weekDay.friday", comment: "")
        case .saturday: return NSLocalizedString("weekDay.saturday", comment: "")
        case .sunday: return NSLocalizedString("weekDay.sunday", comment: "")
        }
    }
}
