import Network

public protocol DENNetworkMonitorProtocol {
    var isConnected: Bool { get }
    func startMonitoring()
    func stopMonitoring()
}

public final class DENNetworkMonitor: DENNetworkMonitorProtocol {
    // MARK: Properties

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "com.dennetworking.networkmonitor")
    private var _isConnected = true

    // MARK: Computed Properties

    public var isConnected: Bool {
        // Thread-safe read using serial queue
        queue.sync { _isConnected }
    }

    // MARK: Lifecycle

    public init() {}

    // MARK: Functions

    public func startMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            guard let self = self else {
                return
            }

            // Thread-safe write - already executing on queue, so direct write is safe
            self._isConnected = path.status == .satisfied
        }
        monitor.start(queue: queue)
    }

    public func stopMonitoring() {
        monitor.cancel()
    }
}
