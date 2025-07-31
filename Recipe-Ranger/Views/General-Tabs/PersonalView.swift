//
//  RecipesView.swift
//  Recipe-Ranger
//
//  Created by Matthew Woodruff on 6/10/25.
//

import SwiftUI
import UIKit

struct PersonalView: View {
    init() {
        let font = UIFont.systemFont(ofSize: 22, weight: .medium)
        UISegmentedControl.appearance().setTitleTextAttributes([.font: font], for: .normal)
        UISegmentedControl.appearance().setTitleTextAttributes([.font: font], for: .selected)
    }
    @Environment(\.colorScheme) private var colorScheme
    @State private var selection: Int = 0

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
                        Text("My Preferences").tag(0)
                        Text("My Settings").tag(1)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(.horizontal)
                    .padding(.vertical, geometry.size.height * 0.015)
                    .frame(height: 40)
                    .font(.system(size: 22, weight: .medium))

                    TabView(selection: $selection) {
                        ZStack {
                            Text("My Preferences")
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(.ultraThinMaterial)
                                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                        )
                        .padding(.horizontal)
                        .tag(0)
                        ZStack {
                            Text("My Settings")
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
