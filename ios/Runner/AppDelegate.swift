import AudioToolbox
import AVFoundation
import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var audioPlayer: AVAudioPlayer?
  private var lastSoundPlayedAt: Date?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let channel = FlutterMethodChannel(
      name: "com.bv.blockvoluntariado/notifications",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "requestPermission":
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
          DispatchQueue.main.async { result(granted) }
        }
      case "playSound":
        self?.playBundledSound(force: true)
        result(true)
      case "notify":
        let args = call.arguments as? [String: Any]
        let id = (args?["id"] as? NSNumber)?.stringValue ?? UUID().uuidString
        let title = args?["title"] as? String ?? "BlockVoluntariado"
        let body = args?["body"] as? String ?? ""
        let shouldPlaySound = (args?["playSound"] as? Bool) ?? true
        self?.showLocalNotification(id: id, title: title, body: body)
        if shouldPlaySound {
          self?.playBundledSound(force: false)
        }
        result(true)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    // Foreground sound is played directly via AVAudioPlayer (.playback) so silent mode/audio routing cannot swallow it
    if #available(iOS 14.0, *) {
      completionHandler([.banner, .badge])
    } else {
      completionHandler([.alert, .badge])
    }
  }

  private func showLocalNotification(id: String, title: String, body: String) {
    let content = UNMutableNotificationContent()
    content.title = title
    content.body = body
    content.sound = UNNotificationSound(named: UNNotificationSoundName("notification-sound.caf"))
    let request = UNNotificationRequest(
      identifier: "bv_notif_\(id)",
      content: content,
      trigger: nil
    )
    UNUserNotificationCenter.current().add(request, withCompletionHandler: nil)
  }

  private func playBundledSound(force: Bool) {
    DispatchQueue.main.async { [weak self] in
      guard let self = self else { return }
      let now = Date()
      if !force, let last = self.lastSoundPlayedAt, now.timeIntervalSince(last) < 1.2 {
        return
      }
      self.lastSoundPlayedAt = now

      guard let url = Bundle.main.url(forResource: "notification-sound", withExtension: "caf") else {
        AudioServicesPlaySystemSound(1007)
        return
      }
      do {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try session.setActive(true)
        self.audioPlayer?.stop()
        let player = try AVAudioPlayer(contentsOf: url)
        player.volume = 1.0
        player.prepareToPlay()
        if !player.play() {
          self.playSystemSoundFileFallback(url: url)
        }
        self.audioPlayer = player
      } catch {
        self.playSystemSoundFileFallback(url: url)
      }
    }
  }

  private func playSystemSoundFileFallback(url: URL) {
    var soundId: SystemSoundID = 0
    let status = AudioServicesCreateSystemSoundID(url as CFURL, &soundId)
    if status == kAudioServicesNoError, soundId != 0 {
      AudioServicesPlaySystemSound(soundId)
    } else {
      AudioServicesPlaySystemSound(1007)
    }
  }
}
