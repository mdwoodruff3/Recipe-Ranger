//
//  Ingredient+CoreDataExtensions.swift
//  Recipe-Ranger
//
//  Created by Claude on 7/31/25.
//

import Foundation
import CoreData

extension Ingredient {
    
    convenience init(context: NSManagedObjectContext, name: String, quantity: Double? = nil, unit: String? = nil) {
        self.init(context: context)
        self.id = UUID()
        self.name = name
        self.quantity = quantity ?? 0.0
        self.unit = unit
        // Note: orderIndex will be set when Core Data regenerates the class
    }
    
    var displayText: String {
        var text = name ?? ""
        
        if quantity > 0 {
            let formatter = NumberFormatter()
            formatter.maximumFractionDigits = 2
            formatter.minimumFractionDigits = 0
            
            if let quantityString = formatter.string(from: NSNumber(value: quantity)) {
                text = "\(quantityString) \(unit ?? "") \(text)".trimmingCharacters(in: .whitespaces)
            }
        }
        
        return text
    }
    
    var measurementUnit: MeasurementUnit? {
        guard let unit = unit else { return nil }
        return MeasurementUnit(rawValue: unit)
    }
}