import Foundation
import AVFoundation
import Vision
import CoreML
import Combine

@MainActor
final class CameraManager: NSObject, ObservableObject {
    @Published var prediction = "None"

    let session = AVCaptureSession()
    private let videoOutput = AVCaptureVideoDataOutput()
    private var classificationRequest: VNCoreMLRequest?
    private var lastPredictionTime = Date.distantPast

    override init() {
        super.init()
        setupRequest()
        setupCamera()
    }

    private func setupRequest() {
        do {
            let model = try VNCoreMLModel(for: FruitsAndVegetables(configuration: MLModelConfiguration()).model)
            classificationRequest = VNCoreMLRequest(model: model) { [weak self] request, error in
                guard error == nil,
                      let result = request.results?.first as? VNClassificationObservation else {
                    return
                }

                DispatchQueue.main.async {
                    self?.prediction = result.identifier
                }
            }
            classificationRequest?.imageCropAndScaleOption = .centerCrop
        } catch {
            prediction = "Unable to load model"
            print("Core ML model error:", error)
        }
    }

    private func setupCamera() {
        session.beginConfiguration()
        session.sessionPreset = .high

        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: camera),
              session.canAddInput(input) else {
            session.commitConfiguration()
            return
        }

        session.addInput(input)
        videoOutput.setSampleBufferDelegate(self, queue: DispatchQueue(label: "camera.classification"))
        videoOutput.alwaysDiscardsLateVideoFrames = true

        if session.canAddOutput(videoOutput) {
            session.addOutput(videoOutput)
        }
        session.commitConfiguration()
    }

    func startSession() {
        guard !session.isRunning else { return }
        let session = session
        DispatchQueue.global(qos: .userInitiated).async {
            session.startRunning()
        }
    }

    func stopSession() {
        guard session.isRunning else { return }
        let session = session
        DispatchQueue.global(qos: .userInitiated).async {
            session.stopRunning()
        }
    }
}

extension CameraManager: AVCaptureVideoDataOutputSampleBufferDelegate {
    nonisolated func captureOutput(
        _ output: AVCaptureOutput,
        didOutput sampleBuffer: CMSampleBuffer,
        from connection: AVCaptureConnection
    ) {
        let now = Date()
        Task { @MainActor in
            guard now.timeIntervalSince(lastPredictionTime) >= 0.25,
                  let request = classificationRequest else {
                return
            }
            lastPredictionTime = now

            let handler = VNImageRequestHandler(
                cmSampleBuffer: sampleBuffer,
                orientation: .up,
                options: [:]
            )
            try? handler.perform([request])
        }
    }
}
