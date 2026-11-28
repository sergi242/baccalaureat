import Flutter
import MultipeerConnectivity
import UIKit

/// Bridge between Dart and Apple's Multipeer Connectivity.
///
/// The hosting phone advertises its room (compact text in the discovery
/// info) and accepts every invitation into ONE session (up to 7 guests).
/// A guest browses, invites the host and talks over the same session.
/// Messages are raw bytes: Dart chunks them (see Chunker).
///
/// NOT TESTED on a device: written without Xcode or an iPhone.
public class PetitbacMpcPlugin: NSObject, FlutterPlugin, FlutterStreamHandler,
  MCSessionDelegate, MCNearbyServiceAdvertiserDelegate, MCNearbyServiceBrowserDelegate
{
  private static let serviceType = "petitbac"  // 1-15 chars [a-z0-9-]

  private var sink: FlutterEventSink?
  private let myPeer: MCPeerID
  private var session: MCSession
  private var advertiser: MCNearbyServiceAdvertiser?
  private var browser: MCNearbyServiceBrowser?
  /// Peers seen, by id (their unique display name).
  private var peers: [String: MCPeerID] = [:]

  public static func register(with registrar: FlutterPluginRegistrar) {
    let instance = PetitbacMpcPlugin()
    let methods = FlutterMethodChannel(
      name: "petitbac/mpc", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(instance, channel: methods)
    let events = FlutterEventChannel(
      name: "petitbac/mpc/events", binaryMessenger: registrar.messenger())
    events.setStreamHandler(instance)
  }

  override init() {
    // The display name is the peer id: it must be unique, and is at most 63 bytes.
    let suffix = String((0..<10).map { _ in "abcdefghijklmnopqrstuvwxyz0123456789".randomElement()! })
    myPeer = MCPeerID(displayName: "pb-" + suffix)
    session = PetitbacMpcPlugin.makeSession(peer: myPeer)
    super.init()
    session.delegate = self
  }

  private static func makeSession(peer: MCPeerID) -> MCSession {
    return MCSession(peer: peer, securityIdentity: nil, encryptionPreference: .required)
  }

  // MARK: - Flutter

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "advertise":
      let info = args["info"] as? String ?? ""
      advertiser?.stopAdvertisingPeer()
      let adv = MCNearbyServiceAdvertiser(
        peer: myPeer, discoveryInfo: ["a": info], serviceType: PetitbacMpcPlugin.serviceType)
      adv.delegate = self
      adv.startAdvertisingPeer()
      advertiser = adv
      result(nil)
    case "stopAdvertise":
      advertiser?.stopAdvertisingPeer()
      advertiser = nil
      result(nil)
    case "browse":
      browser?.stopBrowsingForPeers()
      let b = MCNearbyServiceBrowser(peer: myPeer, serviceType: PetitbacMpcPlugin.serviceType)
      b.delegate = self
      b.startBrowsingForPeers()
      browser = b
      result(nil)
    case "stopBrowse":
      browser?.stopBrowsingForPeers()
      browser = nil
      result(nil)
    case "invite":
      guard let id = args["peerId"] as? String, let peer = peers[id], let b = browser else {
        result(FlutterError(code: "unknown_peer", message: "peer not found", details: nil))
        return
      }
      b.invitePeer(peer, to: session, withContext: nil, timeout: 20)
      result(nil)
    case "send":
      guard let id = args["peerId"] as? String, let peer = peers[id],
        let data = args["data"] as? FlutterStandardTypedData
      else {
        result(FlutterError(code: "bad_args", message: "peerId/data", details: nil))
        return
      }
      do {
        try session.send(data.data, toPeers: [peer], with: .reliable)
        result(nil)
      } catch {
        result(FlutterError(code: "send_failed", message: "\(error)", details: nil))
      }
    case "disconnect":
      // cancelConnectPeer only cancels a connection still being set up. A guest
      // has a single peer (the host), so it leaves the whole session; the host
      // drops its guests together with `stop`.
      if advertiser == nil {
        session.disconnect()
      } else if let id = args["peerId"] as? String, let peer = peers[id] {
        session.cancelConnectPeer(peer)
      }
      result(nil)
    case "stop":
      advertiser?.stopAdvertisingPeer()
      advertiser = nil
      browser?.stopBrowsingForPeers()
      browser = nil
      let gone = session.connectedPeers.map { $0.displayName }
      session.delegate = nil  // late callbacks of the old session must not leak
      session.disconnect()
      for id in gone { emit(["type": "disconnected", "peerId": id]) }
      session = PetitbacMpcPlugin.makeSession(peer: myPeer)
      session.delegate = self
      peers.removeAll()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  public func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink)
    -> FlutterError?
  {
    sink = events
    return nil
  }

  public func onCancel(withArguments arguments: Any?) -> FlutterError? {
    sink = nil
    return nil
  }

  /// Multipeer calls its delegates on background queues, Flutter on the main
  /// one: `peers` and the event sink are only touched on the main queue.
  private func onMain(_ work: @escaping () -> Void) {
    if Thread.isMainThread { work() } else { DispatchQueue.main.async(execute: work) }
  }

  private func emit(_ event: [String: Any]) {
    onMain { self.sink?(event) }
  }

  // MARK: - Browser (guest)

  public func browser(
    _ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID,
    withDiscoveryInfo info: [String: String]?
  ) {
    onMain {
      self.peers[peerID.displayName] = peerID
      self.sink?(["type": "found", "peerId": peerID.displayName, "info": info?["a"] ?? ""])
    }
  }

  public func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {
    emit(["type": "lost", "peerId": peerID.displayName])
  }

  public func browser(_ browser: MCNearbyServiceBrowser, didNotStartBrowsingForPeers error: Error) {
    emit(["type": "error", "message": "browse: \(error)"])
  }

  // MARK: - Advertiser (host)

  public func advertiser(
    _ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID,
    withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void
  ) {
    onMain { self.peers[peerID.displayName] = peerID }
    // A session holds at most kMCSessionMaximumNumberOfPeers peers, host included.
    invitationHandler(
      session.connectedPeers.count < kMCSessionMaximumNumberOfPeers - 1, session)
  }

  public func advertiser(
    _ advertiser: MCNearbyServiceAdvertiser, didNotStartAdvertisingPeer error: Error
  ) {
    emit(["type": "error", "message": "advertise: \(error)"])
  }

  // MARK: - Session

  public func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
    switch state {
    case .connected:
      onMain {
        self.peers[peerID.displayName] = peerID
        self.sink?(["type": "connected", "peerId": peerID.displayName])
      }
    case .notConnected:
      emit(["type": "disconnected", "peerId": peerID.displayName])
    case .connecting:
      break
    @unknown default:
      break
    }
  }

  public func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
    emit([
      "type": "data", "peerId": peerID.displayName, "data": FlutterStandardTypedData(bytes: data),
    ])
  }

  public func session(
    _ session: MCSession, didReceive stream: InputStream, withName streamName: String,
    fromPeer peerID: MCPeerID
  ) {}

  public func session(
    _ session: MCSession, didStartReceivingResourceWithName resourceName: String,
    fromPeer peerID: MCPeerID, with progress: Progress
  ) {}

  public func session(
    _ session: MCSession, didFinishReceivingResourceWithName resourceName: String,
    fromPeer peerID: MCPeerID, at localURL: URL?, withError error: Error?
  ) {}

  public func session(
    _ session: MCSession, didReceiveCertificate certificate: [Any]?, fromPeer peerID: MCPeerID,
    certificateHandler: @escaping (Bool) -> Void
  ) {
    certificateHandler(true)
  }
}
