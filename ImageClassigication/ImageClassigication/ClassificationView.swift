import SwiftUI

struct ClassificationView: View {
    @StateObject private var cameraManager = CameraManager()

    var body: some View {
        ZStack {
            CameraView(session: cameraManager.session)
                .ignoresSafeArea()

            VStack {
                Spacer()
                Text(cameraManager.prediction)
                    .font(.title.bold())
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.black.opacity(0.7))
            }
        }
        .navigationTitle("Fruits And Vegitables")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            cameraManager.startSession()
        }
        .onDisappear {
            cameraManager.stopSession()
        }
    }
}
