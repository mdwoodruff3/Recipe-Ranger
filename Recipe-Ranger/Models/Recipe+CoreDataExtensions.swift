//
//  Recipe+CoreDataExtensions.swift
//  Recipe-Ranger
//
//  Created by Claude on 7/31/25.
//

import Foundation
import CoreData

extension Recipe {
    
    convenience init(context: NSManagedObjectContext, title: String, instructions: String) {
        self.init(context: context)
        self.id = UUID()
        self.title = title
        self.instructions = instructions
        self.dateCreated = Date()
        self.isFavorite = false
        self.difficulty = "Easy"
        self.servings = 1
        self.prepTime = 0
        self.cookTime = 0
    }
    
    var difficultyEnum: RecipeDifficulty {
        get {
            RecipeDifficulty(rawValue: difficulty ?? "Easy") ?? .easy
        }
        set {
            difficulty = newValue.rawValue
        }
    }
    
    var ingredientsArray: [Ingredient] {
        let set = ingredients as? Set<Ingredient> ?? []
        // Fallback to name sorting until Core Data regenerates with orderIndex
        return set.sorted { ($0.name ?? "") < ($1.name ?? "") }
    }
    
    func addIngredient(name: String, quantity: Double?, unit: String?, context: NSManagedObjectContext) {
        let ingredient = Ingredient(context: context)
        ingredient.id = UUID()
        ingredient.name = name
        ingredient.quantity = quantity ?? 0.0
        ingredient.unit = unit
        ingredient.recipe = self
        
        // Note: orderIndex will be set when Core Data regenerates the class
    }
    
    func reorderIngredients(_ ingredients: [Ingredient]) {
        for (index, ingredient) in ingredients.enumerated() {
            ingredient.orderIndex = Int16(index)
        }
    }
}

enum RecipeDifficulty: String, CaseIterable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"
    
    var displayName: String {
        return rawValue
    }
}