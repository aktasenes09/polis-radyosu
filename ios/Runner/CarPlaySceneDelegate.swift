import AVFoundation
import CarPlay
import MediaPlayer
import UIKit

/// Apple CarPlay ekranında Türkiye Polis Radyosu (Ulusal Yayın ve TSM Yayını)
/// istasyonlarını listeleyen ve "Şimdi Çalınıyor" kontrollerini yöneten sahne delegesi.
@available(iOS 14.0, *)
class CarPlaySceneDelegate: UIResponder, CPTemplateApplicationSceneDelegate {
  private var interfaceController: CPInterfaceController?

  // Telefon arayüzü açılmadan doğrudan CarPlay'den oynatma başlatıldığında kullanılan
  // hafif yerel yedek oynatıcı. Uygulama açılınca Flutter oynatıcısına devredilir.
  private static var fallbackPlayer: AVPlayer?
  private static var fallbackStation: String?
  private static var remoteConfigured = false

  private static let ulusalUrl = "https://m.egm.gov.tr:8093/;"
  private static let tsmUrl = "https://m.egm.gov.tr:8095/;"

  func templateApplicationScene(
    _ templateApplicationScene: CPTemplateApplicationScene,
    didConnect interfaceController: CPInterfaceController
  ) {
    self.interfaceController = interfaceController

    let ulusalItem = CPListItem(
      text: "Ulusal Yayın",
      detailText: "Türkiye Polis Radyosu • Canlı Yayın",
      image: UIImage(named: "AppIcon")
    )
    ulusalItem.handler = { [weak self] _, completion in
      self?.selectStation("ulusal")
      completion()
    }

    let tsmItem = CPListItem(
      text: "TSM Yayını",
      detailText: "TSM / 94.4 Ankara Radyosu",
      image: UIImage(named: "AppIcon")
    )
    tsmItem.handler = { [weak self] _, completion in
      self?.selectStation("tsm")
      completion()
    }

    let section = CPListSection(
      items: [ulusalItem, tsmItem],
      header: "Canlı Yayın Kanalları",
      sectionIndexTitle: nil
    )
    let listTemplate = CPListTemplate(
      title: "Türkiye Polis Radyosu",
      sections: [section]
    )

    interfaceController.setRootTemplate(listTemplate, animated: true, completion: nil)
  }

  func templateApplicationScene(
    _ templateApplicationScene: CPTemplateApplicationScene,
    didDisconnectInterfaceController interfaceController: CPInterfaceController
  ) {
    self.interfaceController = nil
  }

  private func selectStation(_ station: String) {
    if let channel = AppDelegate.carPlayChannel {
      CarPlaySceneDelegate.stopStandalonePlayer()
      channel.invokeMethod("play", arguments: station)
    } else {
      CarPlaySceneDelegate.startStandalonePlayer(station: station)
    }

    if let ic = interfaceController, !(ic.topTemplate is CPNowPlayingTemplate) {
      ic.pushTemplate(CPNowPlayingTemplate.shared, animated: true, completion: nil)
    }
  }

  // MARK: - Başsız (Headless) CarPlay Oynatma Desteği

  static func takeOverStandalonePlayback() -> String? {
    guard let station = fallbackStation else { return nil }
    stopStandalonePlayer()
    return station
  }

  private static func startStandalonePlayer(station: String) {
    let isTsm = (station == "tsm")
    guard let url = URL(string: isTsm ? tsmUrl : ulusalUrl) else { return }

    do {
      let session = AVAudioSession.sharedInstance()
      try session.setCategory(.playback, mode: .default)
      try session.setActive(true)
    } catch {}

    fallbackPlayer?.pause()
    let player = AVPlayer(url: url)
    player.play()
    fallbackPlayer = player
    fallbackStation = station

    updateNowPlaying(isTsm: isTsm, playing: true)
    configureRemoteCommands()
  }

  private static func stopStandalonePlayer() {
    fallbackPlayer?.pause()
    fallbackPlayer = nil
    fallbackStation = nil
  }

  private static func updateNowPlaying(isTsm: Bool, playing: Bool) {
    var info: [String: Any] = [
      MPMediaItemPropertyTitle: isTsm ? "Türkiye Polis Radyosu • TSM" : "Türkiye Polis Radyosu",
      MPMediaItemPropertyArtist: isTsm ? "TSM / 94.4 Ankara Radyosu" : "Ulusal Yayın",
      MPMediaItemPropertyAlbumTitle: "Canlı Yayın",
      MPNowPlayingInfoPropertyIsLiveStream: true,
      MPNowPlayingInfoPropertyPlaybackRate: playing ? 1.0 : 0.0,
    ]
    if let img = UIImage(named: "AppIcon") {
      info[MPMediaItemPropertyArtwork] = MPMediaItemArtwork(boundsSize: img.size) { _ in img }
    }
    MPNowPlayingInfoCenter.default().nowPlayingInfo = info
  }

  private static func configureRemoteCommands() {
    guard !remoteConfigured else { return }
    remoteConfigured = true
    let center = MPRemoteCommandCenter.shared()
    center.playCommand.addTarget { _ in
      guard AppDelegate.carPlayChannel == nil else { return .commandFailed }
      startStandalonePlayer(station: fallbackStation ?? "ulusal")
      return .success
    }
    center.pauseCommand.addTarget { _ in
      guard AppDelegate.carPlayChannel == nil else { return .commandFailed }
      let wasTsm = (fallbackStation == "tsm")
      fallbackPlayer?.pause()
      updateNowPlaying(isTsm: wasTsm, playing: false)
      return .success
    }
    center.stopCommand.addTarget { _ in
      guard AppDelegate.carPlayChannel == nil else { return .commandFailed }
      stopStandalonePlayer()
      return .success
    }
    center.nextTrackCommand.addTarget { _ in
      guard AppDelegate.carPlayChannel == nil else { return .commandFailed }
      startStandalonePlayer(station: fallbackStation == "tsm" ? "ulusal" : "tsm")
      return .success
    }
    center.previousTrackCommand.addTarget { _ in
      guard AppDelegate.carPlayChannel == nil else { return .commandFailed }
      startStandalonePlayer(station: fallbackStation == "tsm" ? "ulusal" : "tsm")
      return .success
    }
  }
}
