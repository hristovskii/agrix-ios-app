import SwiftUI

// [REQ-7] Multiple views: the five-tab shell (Home, Scan, Map, Library, Profile)
struct MainTabView: View {
    @Environment(AppRouter.self) private var router

    var body: some View {
        @Bindable var router = router
        TabView(selection: $router.selectedTab) {
            HomeView()
                .tabItem { Label("Home", systemImage: "house") }
                .tag(AppRouter.Tab.home)
            ScanView()
                .tabItem { Label("Scan", systemImage: "camera.viewfinder") }
                .tag(AppRouter.Tab.scan)
            ScanMapView()
                .tabItem { Label("Map", systemImage: "map") }
                .tag(AppRouter.Tab.map)
            LibraryView()
                .tabItem { Label("Library", systemImage: "leaf") }
                .tag(AppRouter.Tab.library)
            ProfileView()
                .tabItem { Label("Profile", systemImage: "person.crop.circle") }
                .tag(AppRouter.Tab.profile)
        }
    }
}
