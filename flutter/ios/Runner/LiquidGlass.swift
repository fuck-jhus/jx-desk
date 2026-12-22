import Flutter
import UIKit

/// Glass drawn behind Flutter widgets. See lib/mobile/widgets/liquid_glass.dart.
final class LiquidGlassFactory: NSObject, FlutterPlatformViewFactory {
  static let viewType = "jx/liquid-glass"

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    LiquidGlassView(frame: frame, params: args as? [String: Any] ?? [:])
  }
}

final class LiquidGlassView: NSObject, FlutterPlatformView {
  private let effectView: UIVisualEffectView

  init(frame: CGRect, params: [String: Any]) {
    effectView = UIVisualEffectView(frame: frame)
    super.init()
    effectView.isUserInteractionEnabled = false
    // The app has its own theme setting, which can differ from the system's.
    effectView.overrideUserInterfaceStyle = params["dark"] as? Bool == true ? .dark : .light

    let radius = params["radius"] as? Double
    let tint = (params["tint"] as? NSNumber).map { Self.color(argb: $0.uint32Value) }
    if #available(iOS 26.0, *) {
      let glass = UIGlassEffect(style: .regular)
      glass.tintColor = tint
      effectView.effect = glass
      if let radius = radius {
        effectView.cornerConfiguration = .corners(radius: .fixed(radius))
      } else {
        effectView.cornerConfiguration = .capsule()
      }
    }
  }

  func view() -> UIView { effectView }

  private static func color(argb: UInt32) -> UIColor {
    let channel = { (shift: UInt32) in CGFloat((argb >> shift) & 0xFF) / 255 }
    return UIColor(red: channel(16), green: channel(8), blue: channel(0), alpha: channel(24))
  }
}
