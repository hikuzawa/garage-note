import CoreImage
import Flutter
import UIKit
#if canImport(Vision)
import Vision
#endif

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(
        name: "com.hikuzawa.garagenote/vehicle_icon",
        binaryMessenger: controller.binaryMessenger
      )
      channel.setMethodCallHandler { call, result in
        switch call.method {
        case "isCutoutSupported":
          if #available(iOS 17.0, *) {
            #if canImport(Vision)
            result(true)
            #else
            result(false)
            #endif
          } else {
            result(false)
          }

        case "removeBackground":
          guard let typedData = call.arguments as? FlutterStandardTypedData else {
            result(nil)
            return
          }
          Self.removeBackground(imageData: typedData.data, completion: result)

        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private static func removeBackground(
    imageData: Data,
    completion: @escaping FlutterResult
  ) {
    DispatchQueue.global(qos: .userInitiated).async {
      #if canImport(Vision)
      if #available(iOS 17.0, *) {
        guard let uiImage = UIImage(data: imageData),
              let ciInput = Self.orientedCIImage(from: uiImage) else {
          DispatchQueue.main.async { completion(nil) }
          return
        }

        let request = VNGenerateForegroundInstanceMaskRequest()
        let handler = VNImageRequestHandler(ciImage: ciInput, options: [:])
        do {
          try handler.perform([request])
          guard let observation = request.results?.first,
                !observation.allInstances.isEmpty else {
            DispatchQueue.main.async { completion(nil) }
            return
          }

          let maskedBuffer = try observation.generateMaskedImage(
            ofInstances: observation.allInstances,
            from: handler,
            croppedToInstancesExtent: true
          )
          let maskedCI = CIImage(cvPixelBuffer: maskedBuffer)
          let context = CIContext()
          guard let cgImage = context.createCGImage(maskedCI, from: maskedCI.extent),
                let pngData = UIImage(cgImage: cgImage).pngData() else {
            DispatchQueue.main.async { completion(nil) }
            return
          }

          DispatchQueue.main.async {
            completion(FlutterStandardTypedData(bytes: pngData))
          }
          return
        } catch {
          DispatchQueue.main.async { completion(nil) }
          return
        }
      }
      #endif

      DispatchQueue.main.async { completion(nil) }
    }
  }

  private static func orientedCIImage(from image: UIImage) -> CIImage? {
    if let base = CIImage(image: image) {
      let orientation = CGImagePropertyOrientation(image.imageOrientation)
      return orientation == .up ? base : base.oriented(orientation)
    }
    return nil
  }
}

private extension CGImagePropertyOrientation {
  init(_ uiOrientation: UIImage.Orientation) {
    switch uiOrientation {
    case .up: self = .up
    case .upMirrored: self = .upMirrored
    case .down: self = .down
    case .downMirrored: self = .downMirrored
    case .left: self = .left
    case .leftMirrored: self = .leftMirrored
    case .right: self = .right
    case .rightMirrored: self = .rightMirrored
    @unknown default: self = .up
    }
  }
}
