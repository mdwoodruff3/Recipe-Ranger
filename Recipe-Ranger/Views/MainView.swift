import SwiftUI
import CoreData
import UIKit
struct MainView: View {
    init() {
        let tabBarAppearance = UITabBarAppearance()
        tabBarAppearance.configureWithTransparentBackground()
        tabBarAppearance.shadowColor = .clear
        UITabBar.appearance().standardAppearance = tabBarAppearance
        if #available(iOS 15.0, *) {
            UITabBar.appearance().scrollEdgeAppearance = tabBarAppearance
        }
    }
    @State private var selectedTab = 0
    @State private var recipesSelection: Int = 0
    @Environment(\.managedObjectContext) private var viewContext

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Item.timestamp, ascending: true)],
        animation: .default)
    private var items: FetchedResults<Item>

    var body: some View {
        TabView(selection: $selectedTab) {
            ZStack {
                Image("LandingBackground")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea(edges: [.top, .bottom]) // fill background behind tab bar as well
                Image("Logo")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 300)
                    .position(x: 200, y: 175)
                
                VStack {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
                        Button("My Recipes") {
                            recipesSelection = 1
                            selectedTab = 1
                        }
                            .font(.headline)
                            .frame(width: 155, height: 65)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                        Button("Explore") {
                            recipesSelection = 0
                            selectedTab = 1
                        }
                            .font(.headline)
                            .frame(width: 155, height: 65)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                        Button("Recipe Ranger AI") { selectedTab = 2 }
                            .font(.headline)
                            .frame(width: 155, height: 65)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                        Button("Shopping List")    { selectedTab = 3 }
                            .font(.headline)
                            .frame(width: 150, height: 65)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                    }
                    .padding(.top, 520)
                    .padding(.horizontal)
                }
            }
            .tag(0)
            .tabItem {
                Label("Home", systemImage: "house")
            }

            RecipesView(selection: $recipesSelection)
            .tag(1)
            .tabItem {
                Label("Recipes", systemImage: "magnifyingglass")
            }

            AIView()
            .tag(2)
            .tabItem {
                Label("AI", systemImage: "brain.head.profile")
            }

            ShoppingView()
            .tag(3)
            .tabItem {
                Label("Shopping", systemImage: "cart")
            }

            PersonalView()
            .tag(4)
            .tabItem {
                Label("Personal", systemImage: "person")
            }
        }
    }
}

#if DEBUG
struct MainView_Previews: PreviewProvider {
    static var previews: some View {
        // Replace PersistenceController.preview with your actual preview context if different
        MainView()
            .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
    }
}
#endif
