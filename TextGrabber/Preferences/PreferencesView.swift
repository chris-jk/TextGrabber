import SwiftUI

struct PreferencesView: View {
    var body: some View {
        TabView {
            GeneralPreferencesView()
                .tabItem {
                    Label("General", systemImage: "gear")
                }

            OCRPreferencesView()
                .tabItem {
                    Label("OCR", systemImage: "text.viewfinder")
                }
        }
        .frame(width: 420, height: 280)
    }
}
