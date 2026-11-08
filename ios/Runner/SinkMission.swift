import AVFoundation
import Flutter
import SoundAnalysis
import UIKit
import Vision

/// Native side of the "sink" alarm mission: the user photographs their own
/// sink and lets the water run to stop the alarm.
///
/// Everything stays on the phone. Photos are compared with Vision's image
/// feature prints (no model of ours, no network), and the water is heard
/// with Apple's built-in sound classifier. Dart owns the flow and the
/// thresholds; this side only captures, measures and reports.
///
/// Method channel `…/sink`:
///   - `isSupported` → Bool (iOS 17+ with a camera)
///   - `capturePhoto` {path} → Bool (true = saved, false = cancelled)
///   - `distances` {candidate, references} → [Double] feature-print
///     distances, one per reference that could be read
///   - `requestMicrophone` → Bool (asks once; true = allowed)
/// Event channel `…/sink_water`: while listened to, the microphone runs and
/// each ~0.75 s brings {water: 0…1, top: label}.
final class SinkMissionBridge: NSObject, FlutterStreamHandler {
  static let methodChannelName = "com.osmyildiz.digitalminaret/sink"
  static let eventChannelName = "com.osmyildiz.digitalminaret/sink_water"

  private let methods: FlutterMethodChannel
  private let events: FlutterEventChannel
  private var capture: PhotoCapture?
  private var listener: AnyObject?

  init(messenger: FlutterBinaryMessenger) {
    methods = FlutterMethodChannel(name: Self.methodChannelName, binaryMessenger: messenger)
    events = FlutterEventChannel(name: Self.eventChannelName, binaryMessenger: messenger)
    super.init()
    methods.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result: result)
    }
    events.setStreamHandler(self)
  }

  private static var supported: Bool {
    guard #available(iOS 17.0, *) else { return false }
    return UIImagePickerController.isSourceTypeAvailable(.camera)
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "isSupported":
      result(Self.supported)
    case "capturePhoto":
      guard let path = args["path"] as? String else {
        result(FlutterError(code: "ARGS", message: "path missing", details: nil))
        return
      }
      capturePhoto(to: path, result: result)
    case "distances":
      guard let candidate = args["candidate"] as? String,
            let references = args["references"] as? [String] else {
        result(FlutterError(code: "ARGS", message: "paths missing", details: nil))
        return
      }
      DispatchQueue.global(qos: .userInitiated).async {
        let out = Self.distances(candidate: candidate, references: references)
        DispatchQueue.main.async { result(out) }
      }
    case "requestMicrophone":
      // Asked at setup, so the first prompt never comes at night.
      let done: (Bool) -> Void = { granted in
        DispatchQueue.main.async { result(granted) }
      }
      if #available(iOS 17.0, *) {
        AVAudioApplication.requestRecordPermission(completionHandler: done)
      } else {
        AVAudioSession.sharedInstance().requestRecordPermission(done)
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: Camera

  private func capturePhoto(to path: String, result: @escaping FlutterResult) {
    guard Self.supported else {
      result(FlutterError(code: "UNSUPPORTED", message: "No camera", details: nil))
      return
    }
    switch AVCaptureDevice.authorizationStatus(for: .video) {
    case .authorized:
      presentCamera(path: path, result: result)
    case .notDetermined:
      AVCaptureDevice.requestAccess(for: .video) { granted in
        DispatchQueue.main.async {
          if granted {
            self.presentCamera(path: path, result: result)
          } else {
            result(FlutterError(code: "CAMERA_DENIED", message: nil, details: nil))
          }
        }
      }
    default:
      result(FlutterError(code: "CAMERA_DENIED", message: nil, details: nil))
    }
  }

  private func presentCamera(path: String, result: @escaping FlutterResult) {
    guard let top = Self.topViewController() else {
      result(FlutterError(code: "NO_UI", message: nil, details: nil))
      return
    }
    // Live camera only: no photo library, so an old picture can't be used.
    let capture = PhotoCapture(path: path) { [weak self] outcome in
      self?.capture = nil
      switch outcome {
      case .saved: result(true)
      case .cancelled: result(false)
      case .failed(let message):
        result(FlutterError(code: "SAVE_FAILED", message: message, details: nil))
      }
    }
    self.capture = capture
    top.present(capture.picker, animated: true)
  }

  private static func topViewController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    let window = scenes.flatMap { $0.windows }.first { $0.isKeyWindow }
    var top = window?.rootViewController
    while let presented = top?.presentedViewController { top = presented }
    return top
  }

  // MARK: Feature prints

  private static func distances(candidate: String, references: [String]) -> [Double] {
    guard #available(iOS 17.0, *), let c = featurePrint(path: candidate) else { return [] }
    return references.compactMap { ref -> Double? in
      guard let r = featurePrint(path: ref) else { return nil }
      var d: Float = 0
      do { try c.computeDistance(&d, to: r) } catch { return nil }
      return Double(d)
    }
  }

  @available(iOS 17.0, *)
  private static func featurePrint(path: String) -> VNFeaturePrintObservation? {
    guard let image = UIImage(contentsOfFile: path)?.cgImage else { return nil }
    let request = VNGenerateImageFeaturePrintRequest()
    request.revision = VNGenerateImageFeaturePrintRequestRevision2
    do {
      try VNImageRequestHandler(cgImage: image, options: [:]).perform([request])
    } catch {
      return nil
    }
    return request.results?.first
  }

  // MARK: Water sound

  func onListen(withArguments arguments: Any?, eventSink: @escaping FlutterEventSink) -> FlutterError? {
    guard #available(iOS 17.0, *) else {
      return FlutterError(code: "UNSUPPORTED", message: nil, details: nil)
    }
    AVAudioApplication.requestRecordPermission { granted in
      DispatchQueue.main.async {
        guard granted else {
          eventSink(FlutterError(code: "MIC_DENIED", message: nil, details: nil))
          return
        }
        let listener = WaterListener { water, top in
          eventSink(["water": water, "top": top])
        }
        do {
          try listener.start()
          self.listener = listener
        } catch {
          eventSink(FlutterError(code: "MIC_FAILED", message: error.localizedDescription, details: nil))
        }
      }
    }
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    if #available(iOS 17.0, *) {
      (listener as? WaterListener)?.stop()
    }
    listener = nil
    return nil
  }
}

/// One live-camera capture written to [path] as a downscaled, upright JPEG.
private final class PhotoCapture: NSObject, UIImagePickerControllerDelegate,
  UINavigationControllerDelegate {
  enum Outcome { case saved, cancelled, failed(String) }

  let picker = UIImagePickerController()
  private let path: String
  private let done: (Outcome) -> Void

  init(path: String, done: @escaping (Outcome) -> Void) {
    self.path = path
    self.done = done
    super.init()
    picker.sourceType = .camera
    picker.cameraCaptureMode = .photo
    picker.cameraDevice = .rear
    picker.allowsEditing = false
    picker.modalPresentationStyle = .fullScreen
    picker.delegate = self
  }

  func imagePickerController(
    _ picker: UIImagePickerController,
    didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
  ) {
    let image = info[.originalImage] as? UIImage
    picker.dismiss(animated: true) {
      guard let image else { return self.done(.failed("no image")) }
      DispatchQueue.global(qos: .userInitiated).async {
        let ok = Self.write(image, to: self.path)
        DispatchQueue.main.async { self.done(ok ? .saved : .failed("write")) }
      }
    }
  }

  func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
    picker.dismiss(animated: true) { self.done(.cancelled) }
  }

  /// Redraw upright at most 1280 px on the long side (feature prints don't
  /// need more, and the files stay small).
  private static func write(_ image: UIImage, to path: String) -> Bool {
    let maxSide: CGFloat = 1280
    let scale = min(1, maxSide / max(image.size.width, image.size.height))
    let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    let upright = UIGraphicsImageRenderer(size: size, format: format).image { _ in
      image.draw(in: CGRect(origin: .zero, size: size))
    }
    guard let data = upright.jpegData(compressionQuality: 0.85) else { return false }
    let url = URL(fileURLWithPath: path)
    try? FileManager.default.createDirectory(
      at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    return (try? data.write(to: url, options: .atomic)) != nil
  }
}

/// Microphone → Apple's built-in sound classifier → "how much does this
/// sound like running water" (the highest score among the water labels).
@available(iOS 17.0, *)
private final class WaterListener: NSObject, SNResultsObserving {
  /// Water labels of the built-in classifier (version1, 303 labels; checked
  /// against `knownClassifications` on 2026-11-07).
  static let waterLabels: Set<String> = [
    "water_tap_faucet", "sink_filling_washing", "water",
    "liquid_filling_container", "liquid_pouring", "liquid_trickle_dribble",
    "liquid_splashing", "liquid_spraying", "bathtub_filling_washing",
  ]

  private let engine = AVAudioEngine()
  private var analyzer: SNAudioStreamAnalyzer?
  private let queue = DispatchQueue(label: "com.osmyildiz.digitalminaret.water")
  private let report: (Double, String) -> Void

  init(report: @escaping (Double, String) -> Void) {
    self.report = report
  }

  func start() throws {
    let session = AVAudioSession.sharedInstance()
    try session.setCategory(.playAndRecord, mode: .measurement, options: [.mixWithOthers, .defaultToSpeaker])
    try session.setActive(true)

    let input = engine.inputNode
    let format = input.outputFormat(forBus: 0)
    let analyzer = SNAudioStreamAnalyzer(format: format)
    let request = try SNClassifySoundRequest(classifierIdentifier: .version1)
    request.windowDuration = CMTime(seconds: 1.5, preferredTimescale: 48_000)
    request.overlapFactor = 0.5
    try analyzer.add(request, withObserver: self)
    self.analyzer = analyzer

    input.installTap(onBus: 0, bufferSize: 8192, format: format) { [weak self] buffer, time in
      self?.queue.async { analyzer.analyze(buffer, atAudioFramePosition: time.sampleTime) }
    }
    engine.prepare()
    try engine.start()
  }

  func stop() {
    engine.inputNode.removeTap(onBus: 0)
    engine.stop()
    queue.async { [analyzer] in analyzer?.completeAnalysis() }
    analyzer = nil
    try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.duckOthers])
  }

  func request(_ request: SNRequest, didProduce result: SNResult) {
    guard let result = result as? SNClassificationResult else { return }
    let water = result.classifications
      .filter { Self.waterLabels.contains($0.identifier) }
      .map(\.confidence)
      .max() ?? 0
    let top = result.classifications.first?.identifier ?? ""
    DispatchQueue.main.async { self.report(water, top) }
  }
}
