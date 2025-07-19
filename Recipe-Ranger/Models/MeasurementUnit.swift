//
//  MeasurementUnit.swift
//  Recipe-Ranger
//
//  Created by Claude on 7/19/25.
//

import Foundation

enum MeasurementUnit: String, CaseIterable {
    // Weight
    case grams = "g"
    case ounces = "oz"
    case pounds = "lbs"
    case kilograms = "kg"
    
    // Volume
    case teaspoons = "tsp"
    case tablespoons = "tbsp"
    case cups = "cups"
    case fluidOunces = "fl oz"
    case milliliters = "ml"
    case liters = "L"
    case pints = "pt"
    case quarts = "qt"
    case gallons = "gal"
    
    // Count
    case pieces = "pieces"
    case each = "each"
    case dozen = "dozen"
    case cloves = "cloves"
    case slices = "slices"
    
    // Custom
    case custom = "custom"
    
    var displayName: String {
        switch self {
        case .grams: return "Grams"
        case .ounces: return "Ounces"
        case .pounds: return "Pounds"
        case .kilograms: return "Kilograms"
        case .teaspoons: return "Teaspoons"
        case .tablespoons: return "Tablespoons"
        case .cups: return "Cups"
        case .fluidOunces: return "Fluid Ounces"
        case .milliliters: return "Milliliters"
        case .liters: return "Liters"
        case .pints: return "Pints"
        case .quarts: return "Quarts"
        case .gallons: return "Gallons"
        case .pieces: return "Pieces"
        case .each: return "Each"
        case .dozen: return "Dozen"
        case .cloves: return "Cloves"
        case .slices: return "Slices"
        case .custom: return "Custom"
        }
    }
    
    var category: MeasurementCategory {
        switch self {
        case .grams, .ounces, .pounds, .kilograms:
            return .weight
        case .teaspoons, .tablespoons, .cups, .fluidOunces, .milliliters, .liters, .pints, .quarts, .gallons:
            return .volume
        case .pieces, .each, .dozen, .cloves, .slices:
            return .count
        case .custom:
            return .custom
        }
    }
}

enum MeasurementCategory: String, CaseIterable {
    case weight = "Weight"
    case volume = "Volume"
    case count = "Count"
    case custom = "Custom"
    
    var units: [MeasurementUnit] {
        return MeasurementUnit.allCases.filter { $0.category == self }
    }
}