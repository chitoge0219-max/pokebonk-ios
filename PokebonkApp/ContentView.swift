import SwiftUI

struct ContentView: View {
    private let gameURL = URL(string: "https://pokebonk.com/")!
    @StateObject private var model = WebViewModel()

    private let background = Color(red: 0x1a / 255.0, green: 0x16 / 255.0, blue: 0x30 / 255.0)

    var body: some View {
        ZStack {
            background.ignoresSafeArea()

            GameWebView(url: gameURL, model: model)
                .ignoresSafeArea()

            if model.isLoading {
                background
                    .ignoresSafeArea()
                    .overlay {
                        ProgressView()
                            .tint(.white)
                            .scaleEffect(1.4)
                    }
            }

            if let message = model.errorMessage {
                background
                    .ignoresSafeArea()
                    .overlay {
                        VStack(spacing: 18) {
                            Text("PokéBonk")
                                .font(.title.bold())
                                .foregroundStyle(.white)
                            Text(message)
                                .font(.footnote)
                                .foregroundStyle(.white.opacity(0.8))
                                .multilineTextAlignment(.center)
                            Button("重试") {
                                model.load(gameURL)
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        .padding(32)
                    }
            }
        }
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .onAppear {
            // 游戏过程中不要自动锁屏。
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
        }
    }
}

#Preview {
    ContentView()
}
