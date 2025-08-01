//
//  AddRecipeView.swift
//  Recipe-Ranger
//
//  Created by Claude on 7/31/25.
//

import SwiftUI
import CoreData

struct AddRecipeView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var title = ""
    @State private var description = ""
    @State private var instructionSteps: [String] = []
    @State private var servings = 1
    @State private var prepTime = 0
    @State private var cookTime = 0
    @State private var difficulty = RecipeDifficulty.easy
    @State private var ingredients: [IngredientItem] = []
    @State private var showingAddIngredient = false
    @State private var showingAddInstruction = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Image("LandingBackground")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        recipeDetailsSection
                        ingredientsSection
                        instructionsSection
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(.ultraThinMaterial)
                            .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                    )
                    .padding(.horizontal)
                    .padding(.top, 100)
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationTitle("New Recipe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveRecipe()
                    }
                    .disabled(title.isEmpty || instructionSteps.isEmpty)
                }
            }
        }
        .sheet(isPresented: $showingAddIngredient) {
            AddIngredientView { ingredient in
                ingredients.append(ingredient)
            }
        }
        .sheet(isPresented: $showingAddInstruction) {
            AddInstructionView { instruction in
                instructionSteps.append(instruction)
            }
        }
    }
    
    private var recipeDetailsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Recipe Details")
                .font(.headline)
                .foregroundColor(.primary)
            
            VStack(spacing: 15) {
                TextField("Recipe Title", text: $title)
                    .padding(8)
                    .background(Color(UIColor.systemBackground))
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color(UIColor.separator), lineWidth: 1)
                    )
                
                TextField("Recipe Description (optional)", text: $description, axis: .vertical)
                    .lineLimit(3...6)
                    .padding(8)
                    .background(Color(UIColor.systemBackground))
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color(UIColor.separator), lineWidth: 1)
                    )
                
                HStack {
                    VStack(alignment: .leading) {
                        Text("Servings")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Stepper("\(servings)", value: $servings, in: 1...20)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .leading) {
                        Text("Prep Time (min)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Stepper("\(prepTime)", value: $prepTime, in: 0...300, step: 5)
                    }
                }
                
                HStack {
                    VStack(alignment: .leading) {
                        Text("Cook Time (min)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Stepper("\(cookTime)", value: $cookTime, in: 0...300, step: 5)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .leading) {
                        Text("Difficulty")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Picker("Difficulty", selection: $difficulty) {
                            ForEach(RecipeDifficulty.allCases, id: \.self) { diff in
                                Text(diff.displayName).tag(diff)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.clear)
        )
    }
    
    private var ingredientsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("Ingredients")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Button(action: { showingAddIngredient = true }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundColor(.accentColor)
                }
            }
            
            if ingredients.isEmpty {
                Text("No ingredients added yet")
                    .foregroundColor(.secondary)
                    .padding(.vertical)
            } else {
                ScrollView {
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
                                
                                Button(action: { ingredients.remove(at: index) }) {
                                    Image(systemName: "trash")
                                        .font(.subheadline)
                                        .foregroundColor(.red)
                                }
                            }
                            .padding(.vertical, 8)
                            .padding(.horizontal, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white.opacity(0.1))
                            )
                        }
                    }
                    .padding(.horizontal, 4)
                }
                .frame(maxHeight: 200)
                .scrollIndicators(.visible)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.clear)
        )
    }
    
    private var instructionsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("Instructions")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Button(action: { showingAddInstruction = true }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundColor(.accentColor)
                }
            }
            
            if instructionSteps.isEmpty {
                Text("No instructions added yet")
                    .foregroundColor(.secondary)
                    .padding(.vertical)
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 12) {
                        ForEach(instructionSteps.indices, id: \.self) { index in
                            HStack(alignment: .top, spacing: 12) {
                                Text("\(index + 1)")
                                    .font(.subheadline)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .frame(width: 24, height: 24)
                                    .background(Circle().fill(Color.blue))
                                
                                Text(instructionSteps[index])
                                    .font(.body)
                                    .foregroundColor(.primary)
                                    .multilineTextAlignment(.leading)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                Button(action: { instructionSteps.remove(at: index) }) {
                                    Image(systemName: "trash")
                                        .font(.subheadline)
                                        .foregroundColor(.red)
                                }
                            }
                            .padding(.vertical, 8)
                            .padding(.horizontal, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white.opacity(0.1))
                            )
                        }
                    }
                    .padding(.horizontal, 4)
                }
                .frame(maxHeight: 200)
                .scrollIndicators(.visible)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.clear)
        )
    }
    
    private func saveRecipe() {
        let instructions = instructionSteps.enumerated().map { index, step in
            "\(index + 1). \(step)"
        }.joined(separator: "\n")
        
        let recipe = Recipe(context: viewContext, title: title, instructions: instructions)
        recipe.recipeDescription = description.isEmpty ? nil : description
        recipe.servings = Int16(servings)
        recipe.prepTime = Int16(prepTime)
        recipe.cookTime = Int16(cookTime)
        recipe.difficultyEnum = difficulty
        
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
            print("Error saving recipe: \(error)")
        }
    }
}

struct IngredientItem: Identifiable {
    let id = UUID()
    let name: String
    let quantity: Double?
    let unit: MeasurementUnit?
    
    var displayText: String {
        var text = name
        
        if let quantity = quantity, quantity > 0 {
            let formatter = NumberFormatter()
            formatter.maximumFractionDigits = 2
            formatter.minimumFractionDigits = 0
            
            if let quantityString = formatter.string(from: NSNumber(value: quantity)) {
                let unitText = unit?.rawValue ?? ""
                text = "\(quantityString) \(unitText) \(text)".trimmingCharacters(in: .whitespaces)
            }
        }
        
        return text
    }
}

struct AddInstructionView: View {
    @Environment(\.dismiss) private var dismiss
    
    @State private var instruction = ""
    @State private var keyboardHeight: CGFloat = 0
    @FocusState private var isTextEditorFocused: Bool
    
    let onAdd: (String) -> Void
    
    var body: some View {
        NavigationView {
            ZStack {
                Image("LandingBackground")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Enter the instruction step:")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        TextEditor(text: $instruction)
                            .frame(minHeight: 100, maxHeight: 150)
                            .padding(8)
                            .background(Color(UIColor.systemBackground))
                            .cornerRadius(8)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color(UIColor.separator), lineWidth: 1)
                            )
                            .focused($isTextEditorFocused)
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(.ultraThinMaterial)
                            .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                    )
                }
                .padding(.horizontal, 16)
                .padding(.top, 350)
                .padding(.bottom, keyboardHeight > 0 ? 60 : 20)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .animation(.easeInOut(duration: 0.3), value: keyboardHeight)
            }
            .navigationTitle("Add Instruction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        onAdd(instruction.trimmingCharacters(in: .whitespacesAndNewlines))
                        dismiss()
                    }
                    .disabled(instruction.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .onAppear {
            setupKeyboardObservers()
            // Auto-focus the TextEditor when modal opens
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                isTextEditorFocused = true
            }
        }
        .onDisappear {
            removeKeyboardObservers()
        }
    }
    
    /// Set up keyboard observers to track keyboard height
    private func setupKeyboardObservers() {
        NotificationCenter.default.addObserver(
            forName: UIResponder.keyboardWillShowNotification,
            object: nil,
            queue: .main
        ) { notification in
            if let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect {
                keyboardHeight = keyboardFrame.height
            }
        }
        
        NotificationCenter.default.addObserver(
            forName: UIResponder.keyboardWillHideNotification,
            object: nil,
            queue: .main
        ) { _ in
            keyboardHeight = 0
        }
    }
    
    /// Remove keyboard observers
    private func removeKeyboardObservers() {
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillHideNotification, object: nil)
    }
}

struct AddIngredientView: View {
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var quantity: Double = 1.0
    @State private var selectedUnit: MeasurementUnit = .cups
    @State private var hasQuantity = true
    @State private var keyboardHeight: CGFloat = 0
    @FocusState private var isNameFieldFocused: Bool
    @FocusState private var isQuantityFieldFocused: Bool
    
    let onAdd: (IngredientItem) -> Void
    
    var body: some View {
        NavigationView {
            ZStack {
                Image("LandingBackground")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 15) {
                        TextEditor(text: $name)
                            .frame(minHeight: 60, maxHeight: 100)
                            .padding(8)
                            .background(Color(UIColor.systemBackground))
                            .cornerRadius(8)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color(UIColor.separator), lineWidth: 1)
                            )
                            .focused($isNameFieldFocused)
                            .overlay(alignment: .topLeading) {
                                if name.isEmpty {
                                    Text("Ingredient Name")
                                        .foregroundColor(Color(UIColor.placeholderText))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 16)
                                        .allowsHitTesting(false)
                                }
                            }
                        
                        Toggle("Has Quantity", isOn: $hasQuantity)
                        
                        if hasQuantity {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text("Quantity")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    TextField("Quantity", value: $quantity, format: .number)
                                        .padding(8)
                                        .background(Color(UIColor.systemBackground))
                                        .cornerRadius(8)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 8)
                                                .stroke(Color(UIColor.separator), lineWidth: 1)
                                        )
                                        .keyboardType(.decimalPad)
                                        .focused($isQuantityFieldFocused)
                                }
                                
                                VStack(alignment: .leading) {
                                    Text("Unit")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    Picker("Unit", selection: $selectedUnit) {
                                        ForEach(MeasurementUnit.allCases, id: \.self) { unit in
                                            Text(unit.displayName).tag(unit)
                                        }
                                    }
                                    .pickerStyle(MenuPickerStyle())
                                }
                            }
                        }
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(.ultraThinMaterial)
                            .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                    )
                }
                .padding(.horizontal, 16)
                .padding(.top, 350)
                .padding(.bottom, keyboardHeight > 0 ? 60 : 20)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .animation(.easeInOut(duration: 0.3), value: keyboardHeight)
            }
            .navigationTitle("Add Ingredient")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        let ingredient = IngredientItem(
                            name: name,
                            quantity: hasQuantity ? quantity : nil,
                            unit: hasQuantity ? selectedUnit : nil
                        )
                        onAdd(ingredient)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
        .onAppear {
            setupKeyboardObservers()
            // Auto-focus the name field when modal opens
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                isNameFieldFocused = true
            }
        }
        .onDisappear {
            removeKeyboardObservers()
        }
    }
    
    /// Set up keyboard observers to track keyboard height
    private func setupKeyboardObservers() {
        NotificationCenter.default.addObserver(
            forName: UIResponder.keyboardWillShowNotification,
            object: nil,
            queue: .main
        ) { notification in
            if let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect {
                keyboardHeight = keyboardFrame.height
            }
        }
        
        NotificationCenter.default.addObserver(
            forName: UIResponder.keyboardWillHideNotification,
            object: nil,
            queue: .main
        ) { _ in
            keyboardHeight = 0
        }
    }
    
    /// Remove keyboard observers
    private func removeKeyboardObservers() {
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillHideNotification, object: nil)
    }
}

#if DEBUG
struct AddRecipeView_Previews: PreviewProvider {
    static var previews: some View {
        AddRecipeView()
            .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
    }
}
#endif
