import Flutter
import Foundation
import UIKit

/// Coordinates incoming `"Open PDF With..."` file URLs across cold-start and
/// warm-resume lifecycles over `'com.scanbinder.pdfconverter/open_with'`.
final class OpenWithPdfBridge {
  static let shared = OpenWithPdfBridge()
  static let channelName = "com.scanbinder.pdfconverter/open_with"

  private let copyQueue = DispatchQueue(
    label: "com.scanbinder.pdfconverter.open_with",
    qos: .userInitiated
  )
  private var channel: FlutterMethodChannel?
  private var isDartListening = false
  private var pendingInitialPdf: [String: String]?

  private init() {}

  func register(with messenger: FlutterBinaryMessenger) {
    let openWithChannel = FlutterMethodChannel(
      name: Self.channelName,
      binaryMessenger: messenger
    )
    openWithChannel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else {
        result(nil)
        return
      }
      switch call.method {
      case "consumeInitialSharedPdf":
        self.copyQueue.async {
          DispatchQueue.main.async {
            self.isDartListening = true
            let payload = self.pendingInitialPdf
            self.pendingInitialPdf = nil
            result(payload)
          }
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    self.channel = openWithChannel
  }

  @discardableResult
  func handleIncomingUrl(_ url: URL) -> Bool {
    guard url.isFileURL else { return false }

    copyQueue.async { [weak self] in
      guard let self = self else { return }
      let scoped = url.startAccessingSecurityScopedResource()
      defer {
        if scoped {
          url.stopAccessingSecurityScopedResource()
        }
      }

      guard let payload = self.copyAndValidateIncomingPdf(from: url) else {
        return
      }

      DispatchQueue.main.async {
        if self.isDartListening, let activeChannel = self.channel {
          activeChannel.invokeMethod("onIncomingPdf", arguments: payload)
        } else {
          self.pendingInitialPdf = payload
        }
      }
    }
    return true
  }

  private func copyAndValidateIncomingPdf(from sourceUrl: URL) -> [String: String]? {
    do {
      let docsDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
      let incomingDir = docsDir.appendingPathComponent("incoming", isDirectory: true)
      try FileManager.default.createDirectory(
        at: incomingDir,
        withIntermediateDirectories: true
      )

      let rawName = sourceUrl.lastPathComponent
      let safeName = sanitizeIncomingFileName(rawName)
      let timestamp = Int(Date().timeIntervalSince1970 * 1000)
      let destUrl = incomingDir.appendingPathComponent("\(timestamp)_\(safeName)")

      if FileManager.default.fileExists(atPath: destUrl.path) {
        try FileManager.default.removeItem(at: destUrl)
      }
      try FileManager.default.copyItem(at: sourceUrl, to: destUrl)

      guard hasValidPdfHeader(at: destUrl) else {
        try? FileManager.default.removeItem(at: destUrl)
        return nil
      }

      let cleanTitle = (safeName as NSString).deletingPathExtension
      return [
        "path": destUrl.path,
        "title": cleanTitle.isEmpty ? "Shared PDF" : cleanTitle,
      ]
    } catch {
      return nil
    }
  }

  private func sanitizeIncomingFileName(_ raw: String) -> String {
    let stripped = raw
      .replacingOccurrences(of: "..", with: "_")
      .replacingOccurrences(of: "/", with: "_")
      .replacingOccurrences(of: "\\", with: "_")
      .trimmingCharacters(in: .whitespacesAndNewlines)
    let fallback = stripped.isEmpty ? "shared_document.pdf" : stripped
    return fallback.lowercased().hasSuffix(".pdf") ? fallback : "\(fallback).pdf"
  }

  private func hasValidPdfHeader(at url: URL) -> Bool {
    guard let handle = try? FileHandle(forReadingFrom: url) else { return false }
    defer { try? handle.close() }
    guard let header = try? handle.read(upToCount: 5), header.count == 5 else {
      return false
    }
    return header == Data([0x25, 0x50, 0x44, 0x46, 0x2D]) // "%PDF-"
  }
}

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "NativePdfPlugin") {
      NativePdfPlugin.register(with: registrar)
      OpenWithPdfBridge.shared.register(with: registrar.messenger())
    }
  }

  override func application(
    _ app: UIApplication,
    open url: URL,
    options: [UIApplication.OpenURLOptionsKey: Any] = [:]
  ) -> Bool {
    if OpenWithPdfBridge.shared.handleIncomingUrl(url) {
      return true
    }
    return super.application(app, open: url, options: options)
  }
}
