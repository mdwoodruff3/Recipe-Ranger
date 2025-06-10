//
//  RecipesView.swift
//  Recipe-Ranger
//
//  Created by Matthew Woodruff on 6/10/25.
//

import SwiftUI

struct RecipesView: View {
    var body: some View {
        ZStack {
            Image("LandingBackground")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            VStack {
                Text("Recipes")
            }
        }
    }
}
