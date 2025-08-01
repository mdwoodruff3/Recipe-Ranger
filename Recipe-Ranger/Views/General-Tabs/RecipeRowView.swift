//
//  RecipeRowView.swift
//  Recipe-Ranger
//
//  Created by Claude on 7/31/25.
//

import SwiftUI
import CoreData

struct RecipeRowView: View {
    let recipe: Recipe
    @State private var showingDetail = false
    
    var body: some View {
        Button(action: { showingDetail = true }) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text(recipe.title ?? "Untitled Recipe")
                        .font(.headline)
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.leading)
                    
                    HStack {
                        if recipe.servings > 0 {
                            Label("\(recipe.servings)", systemImage: "person.2")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        if recipe.prepTime > 0 || recipe.cookTime > 0 {
                            let totalTime = recipe.prepTime + recipe.cookTime
                            Label("\(totalTime) min", systemImage: "clock")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Text(recipe.difficultyEnum.displayName)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.secondary.opacity(0.2))
                            .cornerRadius(4)
                    }
                    
                    if !recipe.ingredientsArray.isEmpty {
                        Text("\(recipe.ingredientsArray.count) ingredients")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                if recipe.isFavorite {
                    Image(systemName: "heart.fill")
                        .foregroundColor(.red)
                        .font(.caption)
                }
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(UIColor.secondarySystemBackground))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
        .sheet(isPresented: $showingDetail) {
            RecipeDetailView(recipe: recipe)
        }
        .padding(.horizontal, 15)
    }
}

#if DEBUG
struct RecipeRowView_Previews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext
        let recipe = Recipe(context: context, title: "Sample Recipe", instructions: "Cook it well")
        recipe.servings = 4
        recipe.prepTime = 15
        recipe.cookTime = 30
        recipe.difficultyEnum = .medium
        recipe.isFavorite = true
        
        return RecipeRowView(recipe: recipe)
            .padding()
            .background(Color.gray.opacity(0.1))
    }
}
#endif
