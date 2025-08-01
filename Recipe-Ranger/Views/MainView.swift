import SwiftUI
import CoreData

struct MainView: View {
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
                        .foregroundColor(.white)
                        .cornerRadius(6)
                        .glassEffect()
                        
                        Button("Explore") {
                            recipesSelection = 0
                            selectedTab = 1
                        }
                        .font(.headline)
                        .frame(width: 155, height: 65)
                        .foregroundColor(.white)
                        .cornerRadius(6)
                        .glassEffect()
                        
                        Button("Recipe Ranger AI") { selectedTab = 2 }
                        .font(.headline)
                        .frame(width: 155, height: 65)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                        .glassEffect()
                        
                        Button("Shopping List")    { selectedTab = 3 }
                        .font(.headline)
                        .frame(width: 150, height: 65)
                        .foregroundColor(.white)
                        .cornerRadius(6)
                        .glassEffect()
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
        .background(.regularMaterial)
        .onReceive(NotificationCenter.default.publisher(for: .switchToShoppingTab)) { _ in
            withAnimation {
                selectedTab = 3
            }
        }
    }
}

extension View {
    func glassEffect() -> some View {
        self.background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.regularMaterial.opacity(0.8))
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(.white.opacity(0.2), lineWidth: 1)
        )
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
