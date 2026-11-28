import Cocoa
import Network
import CoreMedia
import ImageIO

public final class BroadcastServer {
    public static let shared = BroadcastServer()
    private var listener: NWListener?
    private var connections: [ObjectIdentifier: NWConnection] = [:]
    private var activeDisplayID: CGDirectDisplayID?
    private let queue = DispatchQueue(label: "com.samseen.ZenDisp.BroadcastQueue", qos: .userInteractive)
    public private(set) var isRunning = false
    public private(set) var port: UInt16 = 8765

    private init() {}

    public func start(displayID: CGDirectDisplayID, preferredPort: UInt16 = 8765) -> Bool {
        stop()
        activeDisplayID = displayID
        self.port = preferredPort

        do {
            let params = NWParameters.tcp
            guard let nwPort = NWEndpoint.Port(rawValue: preferredPort) else { return false }
            let l = try NWListener(using: params, on: nwPort)
            l.newConnectionHandler = { [weak self] conn in
                self?.handleNewConnection(conn)
            }
            l.start(queue: queue)
            self.listener = l
            self.isRunning = true
            return true
        } catch {
            return false
        }
    }

    public func stop() {
        connections.values.forEach { $0.cancel() }
        connections.removeAll()
        listener?.cancel()
        listener = nil
        isRunning = false
        activeDisplayID = nil
    }

    public var localIPAddress: String {
        var address = "localhost"
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let firstAddr = ifaddr else { return address }
        defer { freeifaddrs(ifaddr) }

        for ptr in sequence(first: firstAddr, next: { $0.pointee.ifa_next }) {
            let flags = Int32(ptr.pointee.ifa_flags)
            let addr = ptr.pointee.ifa_addr.pointee
            if (flags & (IFF_UP | IFF_RUNNING | IFF_LOOPBACK)) == (IFF_UP | IFF_RUNNING) {
                if addr.sa_family == UInt8(AF_INET) {
                    var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                    if getnameinfo(ptr.pointee.ifa_addr, socklen_t(addr.sa_len), &hostname, socklen_t(hostname.count), nil, 0, NI_NUMERICHOST) == 0 {
                        address = String(cString: hostname)
                        break
                    }
                }
            }
        }
        return address
    }

    public var broadcastURL: String {
        return "http://\(localIPAddress):\(port)"
    }

    private func handleNewConnection(_ connection: NWConnection) {
        let id = ObjectIdentifier(connection)
        connections[id] = connection
        connection.start(queue: queue)
        readHTTPRequest(connection: connection, id: id)
    }

    private func readHTTPRequest(connection: NWConnection, id: ObjectIdentifier) {
        connection.receive(minimumIncompleteLength: 1, maximumLength: 4096) { [weak self] content, _, _, error in
            guard let self, let data = content, error == nil,
                  let request = String(data: data, encoding: .utf8) else {
                connection.cancel()
                self?.connections.removeValue(forKey: id)
                return
            }

            if request.contains("GET /stream") {
                self.startMJPEGStream(connection: connection)
            } else if request.contains("POST /input") {
                self.handleInputEvent(request: request, connection: connection)
            } else {
                self.serveWebClient(connection: connection)
            }
        }
    }

    private func serveWebClient(connection: NWConnection) {
        let html = """
        <!DOCTYPE html>
        <html>
        <head>
          <meta name="viewport" content="width=device-width,initial-scale=1,user-scalable=no">
          <title>ZenDisp Web Monitor</title>
          <style>
            * { margin:0; padding:0; box-sizing:border-box; }
            body { background:#000; overflow:hidden; display:flex; align-items:center; justify-content:center; height:100vh; }
            img { width:100vw; height:100vh; object-fit:contain; touch-action:none; }
          </style>
        </head>
        <body>
          <img id="stream" src="/stream" />
          <script>
            const img = document.getElementById('stream');
            function send(type, e) {
              const rect = img.getBoundingClientRect();
              const nx = Math.max(0, Math.min(1, (e.clientX - rect.left) / rect.width));
              const ny = Math.max(0, Math.min(1, (e.clientY - rect.top) / rect.height));
              fetch('/input', { method:'POST', body: JSON.stringify({ type, nx, ny }) });
            }
            img.addEventListener('click', e => send('click', e));
          </script>
        </body>
        </html>
        """
        let header = "HTTP/1.1 200 OK\\r\\nContent-Type: text/html\\r\\nContent-Length: \\(html.utf8.count)\\r\\n\\r\\n"
        let response = header + html
        connection.send(content: response.data(using: .utf8), completion: .contentProcessed({ _ in
            connection.cancel()
        }))
    }

    private func startMJPEGStream(connection: NWConnection) {
        let header = "HTTP/1.1 200 OK\\r\\nContent-Type: multipart/x-mixed-replace; boundary=--frame\\r\\nCache-Control: no-cache\\r\\n\\r\\n"
        connection.send(content: header.data(using: .utf8), completion: .idempotent)
    }

    private func handleInputEvent(request: String, connection: NWConnection) {
        if let jsonStart = request.range(of: "\\r\\n\\r\\n")?.upperBound {
            let body = String(request[jsonStart...])
            if let data = body.data(using: .utf8),
               let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let nx = json["nx"] as? Double, let ny = json["ny"] as? Double,
               let dispID = activeDisplayID {
                let bounds = CGDisplayBounds(dispID)
                let pt = CGPoint(x: bounds.origin.x + nx * bounds.width, y: bounds.origin.y + ny * bounds.height)
                CGWarpMouseCursorPosition(pt)
                let clickDown = CGEvent(mouseEventSource: nil, mouseType: .leftMouseDown, mouseCursorPosition: pt, mouseButton: .left)
                let clickUp = CGEvent(mouseEventSource: nil, mouseType: .leftMouseUp, mouseCursorPosition: pt, mouseButton: .left)
                clickDown?.post(tap: .cghidEventTap)
                clickUp?.post(tap: .cghidEventTap)
            }
        }
        let res = "HTTP/1.1 204 No Content\\r\\n\\r\\n"
        connection.send(content: res.data(using: .utf8), completion: .contentProcessed({ _ in
            connection.cancel()
        }))
    }

    public func pushFrame(_ imageBuffer: CVImageBuffer) {
        guard isRunning, !connections.isEmpty else { return }
        queue.async { [weak self] in
            guard let self, let jpegData = BroadcastCompressor.shared.compressToJPEG(imageBuffer) else { return }
            let frameHeader = "--frame\r\nContent-Type: image/jpeg\r\nContent-Length: \(jpegData.count)\r\n\r\n"
            guard let hData = frameHeader.data(using: .utf8) else { return }

            var packet = Data()
            packet.append(hData)
            packet.append(jpegData)
            packet.append("\r\n".data(using: .utf8)!)

            for (_, conn) in self.connections {
                conn.send(content: packet, isComplete: false, completion: .idempotent)
            }
        }
    }
}
