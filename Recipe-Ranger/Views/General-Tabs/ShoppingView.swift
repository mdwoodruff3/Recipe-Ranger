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
    @State private var itemsBeingCompleted: Set<ShoppingItem> = []
    @State private var completionTimers: [ObjectIdentifier: Timer] = [:]
    @State private var itemsBeingUncompleted: Set<ShoppingItem> = []
    @State private var uncompletionTimers: [ObjectIdentifier: Timer] = [:]
    @State private var keyboardHeight: CGFloat = 0
    @State private var selection: Int = 0
    @Environment(\.colorScheme) private var colorScheme
    private let segmentFont = UIFont.systemFont(ofSize: 22, weight: .medium)
    
    private func configureSegmentedControlAppearance() {
        if colorScheme == .light {
            UISegmentedControl.appearance().backgroundColor = UIColor.white
            UISegmentedControl.appearance().selectedSegmentTintColor = UIColor.white
            UISegmentedControl.appearance().setTitleTextAttributes(
              [.foregroundColor: UIColor.white, .font: segmentFont],
              for: .normal
            )
            UISegmentedControl.appearance().setTitleTextAttributes(
              [.foregroundColor: UIColor.black, .font: segmentFont],
              for: .selected
            )
        } else {
            let bg = UIColor(white: 0.2, alpha: 1)
            UISegmentedControl.appearance().backgroundColor = bg
            UISegmentedControl.appearance().selectedSegmentTintColor = bg
            UISegmentedControl.appearance().setTitleTextAttributes(
              [.foregroundColor: UIColor.darkGray, .font: segmentFont],
              for: .normal
            )
            UISegmentedControl.appearance().setTitleTextAttributes(
              [.foregroundColor: UIColor.white, .font: segmentFont],
              for: .selected
            )
        }
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Image("LandingBackground")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                
                VStack {
                    Picker("", selection: $selection) {
                        Text("Active Items").tag(0)
                        Text("Completed Items").tag(1)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(.horizontal)
                    .padding(.vertical, geometry.size.height * 0.015)
                    .frame(height: 40)
                    .font(.system(size: 22, weight: .medium))

                    TabView(selection: $selection) {
                        VStack(spacing: 0) {
                            // Scrollable List for active items
                            List {
                                Section("Active Items (\(activeItems.count))") {
                                    ForEach(activeItems, id: \.self) { item in
                                        ShoppingItemRow(
                                            item: item,
                                            isSelectionMode: isSelectionMode,
                                            isSelected: selectedItems.contains(item),
                                            isBeingCompleted: itemsBeingCompleted.contains(item),
                                            onToggleComplete: {
                                                toggleItemCompletion(item)
                                            },
                                            onCancelCompletion: {
                                                cancelItemCompletion(item)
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
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(.ultraThinMaterial)
                                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                        )
                        .padding(.horizontal)
                        .tag(0)
                        
                        // Completed Items Tab
                        VStack(spacing: 0) {
                            List {
                                Section("Completed Items (\(completedItems.count))") {
                                    if completedItems.isEmpty {
                                        Text("No completed items")
                                            .foregroundColor(.secondary)
                                            .font(.subheadline)
                                            .padding(.vertical, 8)
                                    } else {
                                        ForEach(completedItems, id: \.self) { item in
                                            CompletedItemRow(
                                                item: item,
                                                isBeingUncompleted: itemsBeingUncompleted.contains(item),
                                                onUncomplete: {
                                                    toggleItemUncomplete(item)
                                                },
                                                onCancelUncomplete: {
                                                    cancelItemUncomplete(item)
                                                },
                                                onDelete: {
                                                    deleteItem(item)
                                                }
                                            )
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
                            .scrollContentBackground(.hidden)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(.ultraThinMaterial)
                                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                        )
                        .padding(.horizontal)
                        .tag(1)
                    }
                    .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                    .frame(height: geometry.size.height * 0.90)
                    .frame(maxWidth: .infinity)
                }
                .offset(y: -geometry.size.height * 0.1)
                .onAppear { 
                    configureSegmentedControlAppearance()
                    setupKeyboardObservers()
                }
                .onChange(of: colorScheme) { _ in configureSegmentedControlAppearance() }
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
        .onDisappear {
            removeKeyboardObservers()
            // Clean up any running timers
            for timer in completionTimers.values {
                timer.invalidate()
            }
            for timer in uncompletionTimers.values {
                timer.invalidate()
            }
            completionTimers.removeAll()
            uncompletionTimers.removeAll()
            itemsBeingCompleted.removeAll()
            itemsBeingUncompleted.removeAll()
        }
    }
    
    
    private func toggleItemCompletion(_ item: ShoppingItem) {
        // If item is already being completed, cancel it
        if itemsBeingCompleted.contains(item) {
            cancelItemCompletion(item)
            return
        }
        
        // If item is already completed, uncomplete it immediately
        if item.isCompleted {
            withAnimation {
                item.isCompleted = false
                item.dateCompleted = nil
                
                do {
                    try viewContext.save()
                } catch {
                    print("Error updating item: \(error)")
                }
            }
            return
        }
        
        // Start completion animation
        withAnimation(.easeInOut(duration: 0.3)) {
            itemsBeingCompleted.insert(item)
        }
        
        // Add haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
        
        // Set timer for actual completion
        let timer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: false) { _ in
            completeItem(item)
        }
        
        completionTimers[ObjectIdentifier(item)] = timer
    }
    
    private func cancelItemCompletion(_ item: ShoppingItem) {
        withAnimation(.easeInOut(duration: 0.2)) {
            itemsBeingCompleted.remove(item)
        }
        
        // Cancel the timer
        if let timer = completionTimers[ObjectIdentifier(item)] {
            timer.invalidate()
            completionTimers.removeValue(forKey: ObjectIdentifier(item))
        }
        
        // Add haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
    }
    
    private func completeItem(_ item: ShoppingItem) {
        withAnimation {
            item.isCompleted = true
            item.dateCompleted = Date()
            itemsBeingCompleted.remove(item)
            
            do {
                try viewContext.save()
            } catch {
                print("Error updating item: \(error)")
            }
        }
        
        // Clean up timer
        completionTimers.removeValue(forKey: ObjectIdentifier(item))
        
        // Add completion haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .heavy)
        impactFeedback.impactOccurred()
    }
    
    private func toggleItemUncomplete(_ item: ShoppingItem) {
        // If item is already being uncompleted, cancel it
        if itemsBeingUncompleted.contains(item) {
            cancelItemUncomplete(item)
            return
        }
        
        // If item is not completed, do nothing
        if !item.isCompleted {
            return
        }
        
        // Start uncomplete animation
        withAnimation(.easeInOut(duration: 0.3)) {
            itemsBeingUncompleted.insert(item)
        }
        
        // Add haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
        
        // Set timer for actual uncomplete
        let timer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: false) { _ in
            uncompleteItem(item)
        }
        
        uncompletionTimers[ObjectIdentifier(item)] = timer
    }
    
    private func cancelItemUncomplete(_ item: ShoppingItem) {
        withAnimation(.easeInOut(duration: 0.2)) {
            itemsBeingUncompleted.remove(item)
        }
        
        // Cancel the timer
        if let timer = uncompletionTimers[ObjectIdentifier(item)] {
            timer.invalidate()
            uncompletionTimers.removeValue(forKey: ObjectIdentifier(item))
        }
        
        // Add haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
    }
    
    private func uncompleteItem(_ item: ShoppingItem) {
        withAnimation {
            item.isCompleted = false
            item.dateCompleted = nil
            itemsBeingUncompleted.remove(item)
            
            do {
                try viewContext.save()
            } catch {
                print("Error updating item: \(error)")
            }
        }
        
        // Clean up timer
        uncompletionTimers.removeValue(forKey: ObjectIdentifier(item))
        
        // Add uncomplete haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .heavy)
        impactFeedback.impactOccurred()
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

struct ShoppingItemRow: View {
    let item: ShoppingItem
    let isSelectionMode: Bool
    let isSelected: Bool
    let isBeingCompleted: Bool
    let onToggleComplete: () -> Void
    let onCancelCompletion: () -> Void
    let onDelete: () -> Void
    let onLongPress: () -> Void
    let onToggleSelection: () -> Void
    
    @State private var animationProgress: CGFloat = 0
    
    var body: some View {
        ZStack {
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
                        Image(systemName: isBeingCompleted ? "checkmark.circle.fill" : (item.isCompleted ? "checkmark.circle.fill" : "circle"))
                            .font(.title2)
                            .foregroundColor(isBeingCompleted ? .green : (item.isCompleted ? .green : .gray))
                            .scaleEffect(isBeingCompleted ? 1.2 : 1.0)
                            .animation(.easeInOut(duration: 0.3), value: isBeingCompleted)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                
                // Item Details
                VStack(alignment: .leading, spacing: 2) {
                    Text(formatItemName(item))
                        .font(.body)
                        .strikethrough(item.isCompleted || isBeingCompleted)
                        .foregroundColor(item.isCompleted ? .secondary : (isBeingCompleted ? .green : .primary))
                    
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
                    
                    // Show "Tap to cancel" message during completion
                    if isBeingCompleted {
                        Text("Tap to cancel")
                            .font(.caption)
                            .foregroundColor(.orange)
                            .opacity(0.8)
                    }
                }
                
                Spacer()
                
                // Delete Button (hidden in selection mode)
                if !isSelectionMode && !isBeingCompleted {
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
                if !isSelectionMode && !isBeingCompleted {
                    onLongPress()
                }
            }
            .onTapGesture {
                if isBeingCompleted {
                    onCancelCompletion()
                } else if !isSelectionMode {
                    onToggleComplete()
                }
            }
            
            // Completion animation overlay
            if isBeingCompleted {
                GeometryReader { geometry in
                    Rectangle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color.green.opacity(0.3),
                                    Color.green.opacity(0.6),
                                    Color.green.opacity(0.3)
                                ]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * animationProgress)
                        .animation(.linear(duration: 1.5), value: animationProgress)
                        .cornerRadius(8)
                }
                .allowsHitTesting(false)
            }
        }
        .onChange(of: isBeingCompleted) { newValue in
            if newValue {
                animationProgress = 1.0
            } else {
                animationProgress = 0.0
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
    let isBeingUncompleted: Bool
    let onUncomplete: () -> Void
    let onCancelUncomplete: () -> Void
    let onDelete: () -> Void
    
    @State private var animationProgress: CGFloat = 0
    
    var body: some View {
        ZStack {
            HStack {
                Button(action: onUncomplete) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(isBeingUncompleted ? .blue : .green)
                        .font(.body)
                        .scaleEffect(isBeingUncompleted ? 0.8 : 1.0)
                        .animation(.easeInOut(duration: 0.3), value: isBeingUncompleted)
                }
                .buttonStyle(PlainButtonStyle())
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(formatItemName(item))
                        .font(.body)
                        .strikethrough(!isBeingUncompleted)
                        .foregroundColor(isBeingUncompleted ? .blue : .secondary)
                    
                    if let dateCompleted = item.dateCompleted, !isBeingUncompleted {
                        Text("Completed \(dateCompleted, style: .date)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    // Show "Tap to cancel" message during uncomplete
                    if isBeingUncompleted {
                        Text("Tap to cancel")
                            .font(.caption)
                            .foregroundColor(.orange)
                            .opacity(0.8)
                    }
                }
                
                Spacer()
                
                if !isBeingUncompleted {
                    Button(action: onDelete) {
                        Image(systemName: "trash")
                            .foregroundColor(.red)
                            .font(.caption)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.vertical, 2)
            .onTapGesture {
                if isBeingUncompleted {
                    onCancelUncomplete()
                }
            }
            
            // Uncomplete animation overlay
            if isBeingUncompleted {
                GeometryReader { geometry in
                    Rectangle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color.blue.opacity(0.3),
                                    Color.blue.opacity(0.6),
                                    Color.blue.opacity(0.3)
                                ]),
                                startPoint: .trailing,
                                endPoint: .leading
                            )
                        )
                        .frame(width: geometry.size.width * animationProgress)
                        .animation(.linear(duration: 1.5), value: animationProgress)
                        .cornerRadius(8)
                        .offset(x: geometry.size.width * (1 - animationProgress))
                }
                .allowsHitTesting(false)
            }
        }
        .onChange(of: isBeingUncompleted) { newValue in
            if newValue {
                animationProgress = 1.0
            } else {
                animationProgress = 0.0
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
    @State private var keyboardHeight: CGFloat = 0
    
    @FocusState private var isItemNameFocused: Bool
    
    var body: some View {
        NavigationView {
            ScrollView {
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
                    
                    // Bottom spacing to account for keyboard
                    Spacer(minLength: keyboardHeight > 0 ? 20 : 40)
                }
            }
            .background(Color(.systemGroupedBackground))
            .safeAreaInset(edge: .bottom) {
                Rectangle()
                    .fill(Color.clear)
                    .frame(height: keyboardHeight)
            }
            .animation(.easeInOut(duration: 0.3), value: keyboardHeight)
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
            setupKeyboardObservers()
        }
        .onDisappear {
            removeKeyboardObservers()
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
