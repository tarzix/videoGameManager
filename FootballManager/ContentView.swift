import SwiftUI

struct ContentView: View {

    var body: some View {
        TabView {

            NavigationStack {
                HomeContentView()
            }
            .tabItem {
                Label("Home", systemImage: "house")
            }

            RAWGAPITestView()
                .tabItem {
                    Label("Search", systemImage: "magnifyingglass")
                }
        }
    }
}

#Preview {
    ContentView()
}

