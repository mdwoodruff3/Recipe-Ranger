//
//  ShoppingView.swift
//  Recipe-Ranger
//
//  Created by Matthew Woodruff on 6/10/25.
//

import SwiftUI
import CoreData

struct ShoppingView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \ShoppingItem.dateAdded, ascending: true)],
        predicate: NSPredicate(format: "isCompleted == %@", NSNumber(value: false)),
        animation: .default)
    private var activeItems: FetchedResults<ShoppingItem>
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \ShoppingItem.dateCompleted, ascending: false)],
        predicate: NSPredicate(format: "isCompleted == %@", NSNumber(value: true)),
        animation: .default)
    private var completedItems: FetchedResults<ShoppingItem>
    
    @State private var showingCompletedItems = false
    @State private var showingAddItemSheet = false
    @State private var isSelectionMode = false
    @State private var selectedItems: Set<ShoppingItem> = []
    
    var body: some View {
        ZStack {
            Image("LandingBackground")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header with proper top padding
                Text("Shopping List")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                    .padding(.top, 60)
                    .padding(.bottom, 8)
                
                // Scrollable content area with frosted background
                VStack(spacing: 0) {
                    // Scrollable List for active and completed items
                    List {
                        Section("Shopping List (\(activeItems.count))") {
                            ForEach(activeItems, id: \.self) { item in
                                ShoppingItemRow(
                                    item: item,
                                    isSelectionMode: isSelectionMode,
                                    isSelected: selectedItems.contains(item),
                                    onToggleComplete: {
                                        toggleItemCompletion(item)
                                    },
                                    onDelete: {
                                        deleteItem(item)
                                    },
                                    onLongPress: {
                                        enterSelectionMode(with: item)
                                    },
                                    onToggleSelection: {
                                        toggleItemSelection(item)
                                    }
                                )
                            }
                            .onDelete(perform: deleteActiveItems)
                        }
                        
                        // Completed Items Section - Always show
                        Section {
                            DisclosureGroup("Completed Items (\(completedItems.count))", isExpanded: $showingCompletedItems) {
                                if completedItems.isEmpty {
                                    Text("No completed items")
                                        .foregroundColor(.secondary)
                                        .font(.subheadline)
                                        .padding(.vertical, 8)
                                } else {
                                    ForEach(completedItems, id: \.self) { item in
                                        CompletedItemRow(item: item, onDelete: {
                                            deleteItem(item)
                                        })
                                    }
                                    .onDelete(perform: deleteCompletedItems)
                                    
                                    Button("Clear All Completed") {
                                        clearAllCompleted()
                                    }
                                    .foregroundColor(.red)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                }
                            }
                        }
                    }
                    .scrollContentBackground(.hidden)
                    .frame(maxHeight: .infinity)
                    
                    // Spacer between content and button
                    Spacer().frame(height: 16)
                    
                    // Fixed Add Button at bottom
                    Button(action: {
                        showingAddItemSheet = true
                    }) {
                        HStack {
                            Image(systemName: "plus")
                                .font(.title2)
                                .fontWeight(.semibold)
                            Text("Add Item")
                                .font(.headline)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.accentColor)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.ultraThinMaterial)
                        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                )
                .padding(.horizontal, 16)
                .padding(.bottom, 80)
            }
        }
        .sheet(isPresented: $showingAddItemSheet) {
            AddItemBottomSheet(viewContext: viewContext)
        }
        .toolbar {
            if isSelectionMode {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        exitSelectionMode()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Group (\(selectedItems.count))") {
                        createGroupFromSelection()
                    }
                    .disabled(selectedItems.isEmpty)
                }
            }
        }
    }
    
    
    private func toggleItemCompletion(_ item: ShoppingItem) {
        withAnimation {
            item.isCompleted.toggle()
            if item.isCompleted {
                item.dateCompleted = Date()
            } else {
                item.dateCompleted = nil
            }
            
            do {
                try viewContext.save()
            } catch {
                print("Error updating item: \(error)")
            }
        }
    }
    
    private func deleteItem(_ item: ShoppingItem) {
        withAnimation {
            viewContext.delete(item)
            
            do {
                try viewContext.save()
            } catch {
                print("Error deleting item: \(error)")
            }
        }
    }
    
    private func deleteActiveItems(offsets: IndexSet) {
        withAnimation {
            offsets.map { activeItems[$0] }.forEach(viewContext.delete)
            
            do {
                try viewContext.save()
            } catch {
                print("Error deleting items: \(error)")
            }
        }
    }
    
    private func deleteCompletedItems(offsets: IndexSet) {
        withAnimation {
            offsets.map { completedItems[$0] }.forEach(viewContext.delete)
            
            do {
                try viewContext.save()
            } catch {
                print("Error deleting completed items: \(error)")
            }
        }
    }
    
    private func clearAllCompleted() {
        withAnimation {
            completedItems.forEach(viewContext.delete)
            
            do {
                try viewContext.save()
            } catch {
                print("Error clearing completed items: \(error)")
            }
        }
    }
    
    private func enterSelectionMode(with item: ShoppingItem) {
        withAnimation {
            isSelectionMode = true
            selectedItems.insert(item)
        }
        
        // Add haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
    }
    
    private func toggleItemSelection(_ item: ShoppingItem) {
        withAnimation {
            if selectedItems.contains(item) {
                selectedItems.remove(item)
            } else {
                selectedItems.insert(item)
            }
            
            // Exit selection mode if no items selected
            if selectedItems.isEmpty {
                isSelectionMode = false
            }
        }
    }
    
    private func exitSelectionMode() {
        withAnimation {
            isSelectionMode = false
            selectedItems.removeAll()
        }
    }
    
    private func createGroupFromSelection() {
        guard !selectedItems.isEmpty else { return }
        
        withAnimation {
            let group = ShoppingGroup(context: viewContext)
            group.id = UUID()
            group.dateCreated = Date()
            group.name = "Group \(DateFormatter.shortTime.string(from: Date()))"
            
            for item in selectedItems {
                item.group = group
            }
            
            do {
                try viewContext.save()
                exitSelectionMode()
            } catch {
                print("Error creating group: \(error)")
            }
        }
    }
}

struct ShoppingItemRow: View {
    let item: ShoppingItem
    let isSelectionMode: Bool
    let isSelected: Bool
    let onToggleComplete: () -> Void
    let onDelete: () -> Void
    let onLongPress: () -> Void
    let onToggleSelection: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            // Selection checkbox or complete button
            if isSelectionMode {
                Button(action: onToggleSelection) {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.title2)
                        .foregroundColor(isSelected ? .blue : .gray)
                }
                .buttonStyle(PlainButtonStyle())
            } else {
                Button(action: onToggleComplete) {
                    Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                        .font(.title2)
                        .foregroundColor(item.isCompleted ? .green : .gray)
                }
                .buttonStyle(PlainButtonStyle())
            }
            
            // Item Details
            VStack(alignment: .leading, spacing: 2) {
                Text(formatItemName(item))
                    .font(.body)
                    .strikethrough(item.isCompleted)
                    .foregroundColor(item.isCompleted ? .secondary : .primary)
                
                // Show group name if item belongs to a group
                if let group = item.group, let groupName = group.name {
                    Text(groupName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(8)
                }
            }
            
            Spacer()
            
            // Delete Button (hidden in selection mode)
            if !isSelectionMode {
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                        .font(.body)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.vertical, 4)
        .background(isSelected ? Color.blue.opacity(0.1) : Color.clear)
        .cornerRadius(8)
        .onLongPressGesture {
            if !isSelectionMode {
                onLongPress()
            }
        }
    }
    
    private func formatItemName(_ item: ShoppingItem) -> String {
        if let unit = item.unit, !unit.isEmpty, item.quantity > 0 {
            let quantityString = item.quantity.truncatingRemainder(dividingBy: 1) == 0 
                ? String(format: "%.0f", item.quantity)
                : String(item.quantity)
            return "\(quantityString) \(unit) \(item.name ?? "")"
        }
        return item.name ?? ""
    }
}

struct CompletedItemRow: View {
    let item: ShoppingItem
    let onDelete: () -> Void
    
    var body: some View {
        HStack {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
                .font(.body)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(formatItemName(item))
                    .font(.body)
                    .strikethrough()
                    .foregroundColor(.secondary)
                
                if let dateCompleted = item.dateCompleted {
                    Text("Completed \(dateCompleted, style: .date)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            Button(action: onDelete) {
                Image(systemName: "trash")
                    .foregroundColor(.red)
                    .font(.caption)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.vertical, 2)
    }
    
    private func formatItemName(_ item: ShoppingItem) -> String {
        if let unit = item.unit, !unit.isEmpty, item.quantity > 0 {
            let quantityString = item.quantity.truncatingRemainder(dividingBy: 1) == 0 
                ? String(format: "%.0f", item.quantity)
                : String(item.quantity)
            return "\(quantityString) \(unit) \(item.name ?? "")"
        }
        return item.name ?? ""
    }
}

struct UnitPickerView: View {
    @Binding var selectedUnit: MeasurementUnit
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                ForEach(MeasurementCategory.allCases, id: \.self) { category in
                    Section(category.rawValue) {
                        ForEach(category.units, id: \.self) { unit in
                            Button(action: {
                                selectedUnit = unit
                                dismiss()
                            }) {
                                HStack {
                                    Text(unit.displayName)
                                        .foregroundColor(.primary)
                                    Spacer()
                                    Text(unit.rawValue)
                                        .foregroundColor(.secondary)
                                    if selectedUnit == unit {
                                        Image(systemName: "checkmark")
                                            .foregroundColor(.blue)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Select Unit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct AddItemBottomSheet: View {
    let viewContext: NSManagedObjectContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var itemName = ""
    @State private var quantity = ""
    @State private var selectedUnit: MeasurementUnit = .ounces
    @State private var showingUnitPicker = false
    @State private var recentlyAdded: [String] = []
    @State private var currentGroup: ShoppingGroup?
    @State private var addedItemsInSession: [ShoppingItem] = []
    
    @FocusState private var isItemNameFocused: Bool
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Form Section
                VStack(spacing: 20) {
                    // Item Name
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Item Name")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        TextField("Enter item name...", text: $itemName)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .focused($isItemNameFocused)
                    }
                    
                    // Quantity and Unit Row
                    HStack(spacing: 16) {
                        // Quantity
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Quantity")
                                .font(.headline)
                                .foregroundColor(.primary)
                            
                            TextField("Amount", text: $quantity)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .keyboardType(.decimalPad)
                        }
                        .frame(maxWidth: .infinity)
                        
                        // Unit
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Unit")
                                .font(.headline)
                                .foregroundColor(.primary)
                            
                            Button(action: { showingUnitPicker = true }) {
                                HStack {
                                    Text(selectedUnit.rawValue)
                                        .foregroundColor(.primary)
                                    Spacer()
                                    Image(systemName: "chevron.down")
                                        .foregroundColor(.secondary)
                                        .font(.caption)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color.secondary.opacity(0.1))
                                .cornerRadius(8)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.secondary.opacity(0.3), lineWidth: 1)
                                )
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                // Action Buttons
                VStack(spacing: 12) {
                    // Add Item Button
                    Button(action: addItem) {
                        HStack {
                            Image(systemName: "plus")
                            Text("Add Item")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.accentColor)
                        .cornerRadius(12)
                    }
                    .disabled(itemName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    
                    // Add Another Button (if items have been added)
                    if !recentlyAdded.isEmpty {
                        Button(action: addAnother) {
                            HStack {
                                Image(systemName: "plus.circle")
                                Text("Add Another")
                            }
                            .font(.subheadline)
                            .foregroundColor(.accentColor)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.accentColor.opacity(0.1))
                            .cornerRadius(8)
                        }
                        .disabled(itemName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 30)
                
                // Recently Added Section
                if !recentlyAdded.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Recently Added")
                            .font(.headline)
                            .foregroundColor(.primary)
                            .padding(.horizontal, 20)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(recentlyAdded, id: \.self) { item in
                                    Text(item)
                                        .font(.caption)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Color.green.opacity(0.2))
                                        .foregroundColor(.green)
                                        .cornerRadius(16)
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                    }
                    .padding(.top, 20)
                }
                
                Spacer()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Add Items")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .onAppear {
            isItemNameFocused = true
        }
        .sheet(isPresented: $showingUnitPicker) {
            UnitPickerView(selectedUnit: $selectedUnit)
        }
    }
    
    private func addItem() {
        let trimmedName = itemName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }
        
        withAnimation {
            // Create group if this is the first item in session
            if currentGroup == nil && addedItemsInSession.isEmpty {
                currentGroup = createNewGroup()
            }
            
            let newItem = ShoppingItem(context: viewContext)
            newItem.name = trimmedName
            newItem.dateAdded = Date()
            newItem.isCompleted = false
            newItem.group = currentGroup
            
            if !quantity.isEmpty, let quantityValue = Double(quantity) {
                newItem.quantity = quantityValue
                newItem.unit = selectedUnit.rawValue
            }
            
            do {
                try viewContext.save()
                
                // Track items added in this session
                addedItemsInSession.append(newItem)
                
                // Add to recently added with formatted display
                let displayText = formatItemDisplay(name: trimmedName, quantity: quantity, unit: selectedUnit)
                recentlyAdded.append(displayText)
                
                // Reset form for next item
                itemName = ""
                quantity = ""
                selectedUnit = .ounces
                
                // Add haptic feedback
                let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
                impactFeedback.impactOccurred()
                
            } catch {
                print("Error saving new item: \(error)")
            }
        }
    }
    
    private func createNewGroup() -> ShoppingGroup {
        let group = ShoppingGroup(context: viewContext)
        group.id = UUID()
        group.dateCreated = Date()
        group.name = "Shopping List \(DateFormatter.shortTime.string(from: Date()))"
        return group
    }
    
    private func addAnother() {
        addItem()
        isItemNameFocused = true
    }
    
    private func formatItemDisplay(name: String, quantity: String, unit: MeasurementUnit) -> String {
        if !quantity.isEmpty, let quantityValue = Double(quantity) {
            let quantityString = quantityValue.truncatingRemainder(dividingBy: 1) == 0 
                ? String(format: "%.0f", quantityValue)
                : String(quantityValue)
            return "\(quantityString) \(unit.rawValue) \(name)"
        }
        return name
    }
}

extension DateFormatter {
    static let shortTime: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter
    }()
}

struct ShoppingView_Previews: PreviewProvider {
    static var previews: some View {
        ShoppingView()
            .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
    }
}
