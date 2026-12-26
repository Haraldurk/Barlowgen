import SwiftUI

/// The web instrument fills the screen. A small button on the left edge opens
/// the native routing panel (AUv3 instrument per voice, virtual MIDI output).
struct ContentView: View {
    @State private var showRouting = false

    var body: some View {
        WebView()
            .ignoresSafeArea()
            .overlay(alignment: .leading) {
                Button {
                    showRouting = true
                } label: {
                    Image(systemName: "pianokeys")
                        .font(.system(size: 18))
                        .foregroundColor(Color(red: 0.91, green: 0.78, blue: 0.25))
                        .padding(10)
                        .background(Color.black.opacity(0.55))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .padding(.leading, 8)
                .accessibilityLabel("Instruments and MIDI routing")
            }
            .sheet(isPresented: $showRouting) {
                RoutingView()
            }
            .preferredColorScheme(.dark)
            .statusBarHidden(true)
    }
}
