//
//  RecipesView.swift
//  Recipe-Ranger
//
//  Created by Matthew Woodruff on 6/10/25.
//

import SwiftUI

struct PersonalView: View {
    @Environment(\.colorScheme) private var colorScheme

    private var activeColor: Color {
        Color.accentColor
    }

    var body: some View {
        ZStack {
            Image("LandingBackground")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            VStack {
                Text("Personal")
            }
        }
    }
}

#if DEBUG
struct PersonalView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            PersonalView()
                .preferredColorScheme(.light)
            PersonalView()
                .preferredColorScheme(.dark)
        }
    }
}
#endif
