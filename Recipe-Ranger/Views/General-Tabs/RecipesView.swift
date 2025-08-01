//
//  RecipesView.swift
//  Recipe-Ranger
//
//  Created by Matthew Woodruff on 6/10/25.
//

import SwiftUI
import UIKit
import CoreData

struct RecipesView: View {
    @Binding var selection: Int
    private let segmentFont = UIFont.systemFont(ofSize: 22, weight: .medium)
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Recipe.dateCreated, ascending: false)],
        animation: .default)
    private var recipes: FetchedResults<Recipe>
    
    @State private var showingAddRecipe = false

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

    init(selection: Binding<Int>) {
        self._selection = selection
    }

    private var activeColor: Color {
        Color.accentColor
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
                        Text("Explore Recipes").tag(0)
                        Text("My Recipes").tag(1)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(.horizontal)
                    .padding(.vertical, geometry.size.height * 0.015)
                    .frame(height: 40)
                    .font(.system(size: 22, weight: .medium))

                    TabView(selection: $selection) {
                        ZStack {
                            Text("Explore Recipes")
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(.ultraThinMaterial)
                                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                        )
                        .padding(.horizontal)
                        .tag(0)
                        myRecipesTab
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
                .onAppear { configureSegmentedControlAppearance() }
                .onChange(of: colorScheme) { _ in configureSegmentedControlAppearance() }
            }
        }
        .sheet(isPresented: $showingAddRecipe) {
            AddRecipeView()
        }
    }
    
    private var myRecipesTab: some View {
        VStack {
            if recipes.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "book.closed")
                        .font(.system(size: 50))
                        .foregroundColor(.secondary)
                    
                    Text("No recipes yet")
                        .font(.title2)
                        .foregroundColor(.secondary)
                    
                    Text("Tap the + button to add your first recipe")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(recipes, id: \.id) { recipe in
                            RecipeRowView(recipe: recipe)
                        }
                    }
                    .padding(.vertical)
                }
            }
            
            HStack {
                Spacer()
                Button(action: { showingAddRecipe = true }) {
                    Image(systemName: "plus")
                        .font(.title2)
                        .foregroundColor(.white)
                        .frame(width: 56, height: 56)
                        .background(Color.accentColor)
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
                }
                .padding(.trailing)
                .padding(.bottom)
            }
        }
    }
}

#if DEBUG
struct RecipesView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            RecipesView(selection: .constant(0))
                .preferredColorScheme(.light)
            RecipesView(selection: .constant(0))
                .preferredColorScheme(.dark)
        }
    }
}
#endif
