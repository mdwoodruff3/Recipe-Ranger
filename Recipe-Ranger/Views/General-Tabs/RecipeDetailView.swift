//
//  RecipeDetailView.swift
//  Recipe-Ranger
//
//  Created by Claude on 7/31/25.
//

import SwiftUI
import CoreData

struct RecipeDetailView: View {
    let recipe: Recipe
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    @State private var showingEditView = false
    @State private var showingDeleteAlert = false
    @State private var servingCount = 6
    
    var body: some View {
        ZStack {
            ScrollView {
                VStack(spacing: 0) {
                    heroImageSection
                    contentSection
                }
            }
            .ignoresSafeArea(edges: .top)
            
            VStack {
                Spacer()
                bottomActionBar
            }
        }
        .sheet(isPresented: $showingEditView) {
            EditRecipeView(recipe: recipe)
        }
        .alert("Delete Recipe", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                deleteRecipe()
            }
        } message: {
            Text("Are you sure you want to delete this recipe? This action cannot be undone.")
        }
    }
    
    private var heroImageSection: some View {
        ZStack {
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [Color.green.opacity(0.3), Color.brown.opacity(0.2)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: 300)
            
            VStack {
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.title2)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                            .padding(12)
                            .background(Circle().fill(.ultraThinMaterial))
                    }
                    
                    Spacer()
                    
                    HStack(spacing: 12) {
                        Button(action: toggleFavorite) {
                            Image(systemName: recipe.isFavorite ? "bookmark.fill" : "bookmark")
                                .font(.title2)
                                .fontWeight(.medium)
                                .foregroundColor(.primary)
                                .padding(12)
                                .background(Circle().fill(.ultraThinMaterial))
                        }
                        
                        Button(action: { showingEditView = true }) {
                            Image(systemName: "square.and.pencil")
                                .font(.title2)
                                .fontWeight(.medium)
                                .foregroundColor(.primary)
                                .padding(12)
                                .background(Circle().fill(.ultraThinMaterial))
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 60)
                
                Spacer()
                
                if recipe.isFavorite {
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Button(action: {}) {
                                Image(systemName: "play.fill")
                                    .font(.title)
                                    .foregroundColor(.white)
                                    .padding(20)
                                    .background(Circle().fill(.black.opacity(0.6)))
                            }
                            .padding(.bottom, 20)
                            .padding(.trailing, 20)
                        }
                    }
                }
            }
        }
    }
    
    private var contentSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            titleAndAuthorSection
            descriptionSection
            quickStatsSection
            ingredientsSectionNew
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 100)
    }
    
    private var titleAndAuthorSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(recipe.title ?? "Recipe")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            HStack {
                Text("by @recipe_author")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text("•")
                    .foregroundColor(.secondary)
                
                Button("See Original Link") {
                    
                }
                .font(.subheadline)
                .foregroundColor(.blue)
            }
        }
        .padding(.top, 20)
    }
    
    private var descriptionSection: some View {
        Text({
            if let instructions = recipe.instructions, !instructions.isEmpty {
                let trimmed = String(instructions.prefix(100))
                return instructions.count > 100 ? trimmed + "..." : trimmed
            } else {
                return "A delicious recipe that will tantalize your taste buds."
            }
        }())
            .font(.body)
            .foregroundColor(.secondary)
            .lineLimit(3)
    }
    
    private var quickStatsSection: some View {
        HStack(spacing: 40) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Skill Level")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(recipe.difficultyEnum.displayName)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Cook Time")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("\(recipe.prepTime + recipe.cookTime)m")
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Ingredients")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("\(recipe.ingredientsArray.count)")
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Est. Calories")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("210")
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            
            Spacer()
        }
    }
    
    private var ingredientsSectionNew: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("Ingredients")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Spacer()
                
                Button("Add All +") {
                    
                }
                .font(.subheadline)
                .foregroundColor(.blue)
            }
            
            if recipe.ingredientsArray.isEmpty {
                Text("No ingredients listed")
                    .foregroundColor(.secondary)
                    .italic()
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(Array(recipe.ingredientsArray.prefix(4).enumerated()), id: \.element.id) { index, ingredient in
                            ingredientCard(ingredient: ingredient, number: index + 1)
                        }
                    }
                    .padding(.horizontal, 4)
                }
            }
        }
    }
    
    private func ingredientCard(ingredient: Ingredient, number: Int) -> some View {
        VStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.gray.opacity(0.1))
                    .frame(width: 80, height: 80)
                    .overlay(
                        Text(String(ingredient.name?.prefix(2).uppercased() ?? "IN"))
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                    )
                
                VStack {
                    HStack {
                        Text("\(number)")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(4)
                            .background(Circle().fill(Color.orange))
                        Spacer()
                    }
                    Spacer()
                }
                .padding(6)
            }
            
            VStack(spacing: 2) {
                Text(ingredient.name?.capitalized ?? "Ingredient")
                    .font(.caption)
                    .fontWeight(.medium)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                
                if ingredient.quantity > 0 {
                    Text(ingredient.displayText.components(separatedBy: " ").first ?? "")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .frame(width: 80)
    }
    
    private var bottomActionBar: some View {
        HStack {
            HStack {
                Button(action: {
                    if servingCount > 1 {
                        servingCount -= 1
                    }
                }) {
                    Image(systemName: "minus")
                        .font(.title3)
                        .foregroundColor(.primary)
                }
                
                Text("Cooking for \(servingCount)")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .padding(.horizontal, 8)
                
                Button(action: {
                    servingCount += 1
                }) {
                    Image(systemName: "plus")
                        .font(.title3)
                        .foregroundColor(.primary)
                }
            }
            
            Spacer()
            
            Button("Ask") {
                
            }
            .font(.subheadline)
            .fontWeight(.medium)
            .foregroundColor(.primary)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 25)
                    .stroke(Color.primary.opacity(0.3), lineWidth: 1)
            )
            
            Button("Cook") {
                
            }
            .font(.subheadline)
            .fontWeight(.medium)
            .foregroundColor(.white)
            .padding(.horizontal, 30)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 25)
                    .fill(Color.orange)
            )
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            Rectangle()
                .fill(.ultraThinMaterial)
                .ignoresSafeArea()
        )
    }
    
    
    private func toggleFavorite() {
        recipe.isFavorite.toggle()
        
        do {
            try viewContext.save()
        } catch {
            print("Error toggling favorite: \(error)")
        }
    }
    
    private func deleteRecipe() {
        viewContext.delete(recipe)
        
        do {
            try viewContext.save()
            dismiss()
        } catch {
            print("Error deleting recipe: \(error)")
        }
    }
}

struct EditRecipeView: View {
    let recipe: Recipe
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var title: String
    @State private var instructions: String
    @State private var servings: Int
    @State private var prepTime: Int
    @State private var cookTime: Int
    @State private var difficulty: RecipeDifficulty
    @State private var ingredients: [IngredientItem]
    @State private var showingAddIngredient = false
    
    init(recipe: Recipe) {
        self.recipe = recipe
        _title = State(initialValue: recipe.title ?? "")
        _instructions = State(initialValue: recipe.instructions ?? "")
        _servings = State(initialValue: Int(recipe.servings))
        _prepTime = State(initialValue: Int(recipe.prepTime))
        _cookTime = State(initialValue: Int(recipe.cookTime))
        _difficulty = State(initialValue: recipe.difficultyEnum)
        _ingredients = State(initialValue: recipe.ingredientsArray.enumerated().map { index, ingredient in
            IngredientItem(
                name: ingredient.name ?? "",
                quantity: ingredient.quantity > 0 ? ingredient.quantity : nil,
                unit: ingredient.measurementUnit
            )
        })
    }
    
    var body: some View {
        ZStack {
            ScrollView {
                VStack(spacing: 0) {
                    editHeroImageSection
                    editContentSection
                }
            }
            .ignoresSafeArea(edges: .top)
            
            VStack {
                Spacer()
                editBottomActionBar
            }
        }
        .sheet(isPresented: $showingAddIngredient) {
            AddIngredientView { ingredient in
                ingredients.append(ingredient)
            }
        }
    }
    
    private var editHeroImageSection: some View {
        ZStack {
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [Color.blue.opacity(0.3), Color.purple.opacity(0.2)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: 250)
            
            VStack {
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                            .padding(12)
                            .background(Circle().fill(.ultraThinMaterial))
                    }
                    
                    Spacer()
                    
                    Text("Edit Recipe")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    Button(action: { saveChanges() }) {
                        Text("Save")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(title.isEmpty || instructions.isEmpty ? Color.gray : Color.blue)
                            )
                    }
                    .disabled(title.isEmpty || instructions.isEmpty)
                }
                .padding(.horizontal, 20)
                .padding(.top, 60)
                
                Spacer()
            }
        }
    }
    
    private var editContentSection: some View {
        VStack(alignment: .leading, spacing: 25) {
            editRecipeDetailsSection
            editIngredientsSection
            editInstructionsSection
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 25)
        .padding(.bottom, 100)
    }
    
    private var editRecipeDetailsSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Recipe Details")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Recipe Name")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                    
                    TextField("Enter recipe name", text: $title)
                        .font(.body)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(UIColor.systemGray6))
                        )
                }
                
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Servings")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.secondary)
                        
                        HStack {
                            Button(action: { if servings > 1 { servings -= 1 } }) {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundColor(servings > 1 ? .blue : .gray)
                            }
                            .disabled(servings <= 1)
                            
                            Text("\(servings)")
                                .font(.body)
                                .fontWeight(.medium)
                                .frame(minWidth: 30)
                            
                            Button(action: { if servings < 20 { servings += 1 } }) {
                                Image(systemName: "plus.circle.fill")
                                    .foregroundColor(servings < 20 ? .blue : .gray)
                            }
                            .disabled(servings >= 20)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Prep Time")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.secondary)
                        
                        HStack {
                            Button(action: { if prepTime >= 5 { prepTime -= 5 } }) {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundColor(prepTime >= 5 ? .blue : .gray)
                            }
                            .disabled(prepTime < 5)
                            
                            Text("\(prepTime)m")
                                .font(.body)
                                .fontWeight(.medium)
                                .frame(minWidth: 40)
                            
                            Button(action: { if prepTime < 300 { prepTime += 5 } }) {
                                Image(systemName: "plus.circle.fill")
                                    .foregroundColor(prepTime < 300 ? .blue : .gray)
                            }
                            .disabled(prepTime >= 300)
                        }
                    }
                }
                
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Cook Time")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.secondary)
                        
                        HStack {
                            Button(action: { if cookTime >= 5 { cookTime -= 5 } }) {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundColor(cookTime >= 5 ? .blue : .gray)
                            }
                            .disabled(cookTime < 5)
                            
                            Text("\(cookTime)m")
                                .font(.body)
                                .fontWeight(.medium)
                                .frame(minWidth: 40)
                            
                            Button(action: { if cookTime < 300 { cookTime += 5 } }) {
                                Image(systemName: "plus.circle.fill")
                                    .foregroundColor(cookTime < 300 ? .blue : .gray)
                            }
                            .disabled(cookTime >= 300)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Difficulty")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.secondary)
                        
                        Menu {
                            ForEach(RecipeDifficulty.allCases, id: \.self) { diff in
                                Button(diff.displayName) {
                                    difficulty = diff
                                }
                            }
                        } label: {
                            HStack {
                                Text(difficulty.displayName)
                                    .font(.body)
                                    .fontWeight(.medium)
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding(12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color(UIColor.systemGray6))
                            )
                        }
                    }
                }
            }
        }
    }
    
    private var editIngredientsSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Text("Ingredients")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Button(action: { showingAddIngredient = true }) {
                    HStack(spacing: 6) {
                        Image(systemName: "plus")
                        Text("Add")
                    }
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.blue)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.blue, lineWidth: 1)
                    )
                }
            }
            
            if ingredients.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "list.bullet")
                        .font(.title2)
                        .foregroundColor(.secondary)
                    
                    Text("No ingredients added yet")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    
                    Button("Add your first ingredient") {
                        showingAddIngredient = true
                    }
                    .font(.subheadline)
                    .foregroundColor(.blue)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 30)
            } else {
                LazyVStack(alignment: .leading, spacing: 12) {
                    ForEach(ingredients.indices, id: \.self) { index in
                        HStack(spacing: 12) {
                            Text("\(index + 1)")
                                .font(.subheadline)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .frame(width: 24, height: 24)
                                .background(Circle().fill(Color.orange))
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(ingredients[index].name)
                                    .font(.body)
                                    .fontWeight(.medium)
                                    .foregroundColor(.primary)
                                
                                if let quantity = ingredients[index].quantity, quantity > 0 {
                                    let unitText = ingredients[index].unit?.rawValue ?? ""
                                    Text("\(quantity, specifier: "%.1f") \(unitText)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            
                            Spacer()
                            
                            HStack(spacing: 8) {
                                Image(systemName: "line.3.horizontal")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                
                                Button(action: { ingredients.remove(at: index) }) {
                                    Image(systemName: "trash")
                                        .font(.subheadline)
                                        .foregroundColor(.red)
                                }
                            }
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(UIColor.systemGray6).opacity(0.5))
                        )
                    }
                    .onMove(perform: moveIngredient)
                }
            }
        }
    }
    
    private var editInstructionsSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Instructions")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Cooking Steps")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
                
                TextEditor(text: $instructions)
                    .frame(minHeight: 150)
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(UIColor.systemGray6))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(UIColor.separator).opacity(0.3), lineWidth: 1)
                    )
            }
        }
    }
    
    private var editBottomActionBar: some View {
        HStack {
            Button("Cancel") {
                dismiss()
            }
            .font(.subheadline)
            .fontWeight(.medium)
            .foregroundColor(.primary)
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 25)
                    .stroke(Color.primary.opacity(0.3), lineWidth: 1)
            )
            
            Spacer()
            
            Button("Save Changes") {
                saveChanges()
            }
            .font(.subheadline)
            .fontWeight(.medium)
            .foregroundColor(.white)
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 25)
                    .fill(title.isEmpty || instructions.isEmpty ? Color.gray : Color.blue)
            )
            .disabled(title.isEmpty || instructions.isEmpty)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            Rectangle()
                .fill(.ultraThinMaterial)
                .ignoresSafeArea()
        )
    }
    
    private func moveIngredient(from source: IndexSet, to destination: Int) {
        ingredients.move(fromOffsets: source, toOffset: destination)
    }
    
    private func saveChanges() {
        recipe.title = title
        recipe.instructions = instructions
        recipe.servings = Int16(servings)
        recipe.prepTime = Int16(prepTime)
        recipe.cookTime = Int16(cookTime)
        recipe.difficultyEnum = difficulty
        
        // Remove existing ingredients
        if let existingIngredients = recipe.ingredients as? Set<Ingredient> {
            for ingredient in existingIngredients {
                viewContext.delete(ingredient)
            }
        }
        
        // Add updated ingredients
        for ingredientItem in ingredients {
            let ingredient = Ingredient(context: viewContext)
            ingredient.id = UUID()
            ingredient.name = ingredientItem.name
            ingredient.quantity = ingredientItem.quantity ?? 0.0
            ingredient.unit = ingredientItem.unit?.rawValue
            ingredient.recipe = recipe
            // Note: Ingredient ordering will be handled when Core Data regenerates
        }
        
        do {
            try viewContext.save()
            dismiss()
        } catch {
            print("Error saving recipe changes: \(error)")
        }
    }
}

#if DEBUG
struct RecipeDetailView_Previews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext
        let recipe = Recipe(context: context, title: "Sample Recipe", instructions: "Cook it well")
        recipe.servings = 4
        recipe.prepTime = 15
        recipe.cookTime = 30
        recipe.difficultyEnum = .medium
        recipe.isFavorite = true
        
        return RecipeDetailView(recipe: recipe)
            .environment(\.managedObjectContext, context)
    }
}
#endif
