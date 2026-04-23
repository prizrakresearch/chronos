import SwiftUI
import Combine
import Foundation

class SystemMonitor: ObservableObject {
    @Published var cpuUsage: Double = 0.0
    @Published var memoryStatus: String = "0.00 / 16.00 GB (0.00%)"
    @Published var networkStatus: String = "0.0 MB/s ↓  0.0 MB/s ↑"
    @Published var deviceName: String = Host.current().localizedName ?? "Mac"
    
    private var timer: AnyCancellable?
    
    // For CPU diff calculation
    private var prevCPUInfo: processor_info_array_t?
    private var prevCPUCount: mach_msg_type_number_t = 0
    
    // For Network diff calculation
    private var prevNetworkIn: UInt64 = 0
    private var prevNetworkOut: UInt64 = 0
    
    private let updateInterval: TimeInterval = 2.0
    
    init() {
        guard !ProcessInfo.processInfo.environment.keys.contains("XCODE_RUNNING_FOR_PLAYGROUNDS") else { return }
        // Initialize network diffs without rendering stats
        let net = getNetworkStats()
        self.prevNetworkIn = net.inBytes
        self.prevNetworkOut = net.outBytes

        startMonitoring()
    }
    
    func startMonitoring() {
        timer = Timer.publish(every: updateInterval, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.updateStats()
            }
    }
    
    private func updateStats() {
        let mem = self.getSystemMemory()
        let cpu = self.getSystemCPU()
        
        let net = self.getNetworkStats()
        let upDiff = Double(net.outBytes - self.prevNetworkOut) / 1024.0 / 1024.0 / self.updateInterval // MB/s
        let downDiff = Double(net.inBytes - self.prevNetworkIn) / 1024.0 / 1024.0 / self.updateInterval // MB/s
        self.prevNetworkIn = net.inBytes
        self.prevNetworkOut = net.outBytes
        
        withAnimation {
            self.memoryStatus = String(format: "%.2f / %.2f GB (%.2f%%)", mem.used, mem.total, (mem.used / mem.total) * 100.0)
            self.cpuUsage = cpu
            self.networkStatus = String(format: "%.1f MB/s ↓  %.1f MB/s ↑", downDiff, upDiff)
        }
    }
    
    private func getSystemMemory() -> (used: Double, total: Double) {
        let total = Double(ProcessInfo.processInfo.physicalMemory) / (1024.0 * 1024.0 * 1024.0)
        var used: Double = 0.0
        
        var vmStats = vm_statistics64_data_t()
        var size = mach_msg_type_number_t(MemoryLayout<vm_statistics64_data_t>.size / MemoryLayout<integer_t>.size)
        
        let hostPort = mach_host_self()
        let result = withUnsafeMutablePointer(to: &vmStats) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(size)) {
                host_statistics64(hostPort, HOST_VM_INFO64, $0, &size)
            }
        }
        
        if result == KERN_SUCCESS {
            var pageSize: vm_size_t = 0
            host_page_size(hostPort, &pageSize)
            
            // Approximation for total used exactly as Activity Monitor counts it (Active + Wired + Compressed)
            let usedBytes = UInt64(vmStats.active_count + vmStats.wire_count + vmStats.compressor_page_count) * UInt64(pageSize)
            used = Double(usedBytes) / (1024.0 * 1024.0 * 1024.0)
        }
        
        return (used, total)
    }
    
    private func getSystemCPU() -> Double {
        var cpuInfo: processor_info_array_t!
        //var prevCpuInfo: processor_info_array_t?
        var numCpuInfo: mach_msg_type_number_t = 0
        //var numPrevCpuInfo: mach_msg_type_number_t = 0
        var numCPUs: natural_t = 0
        
        let err = host_processor_info(mach_host_self(), PROCESSOR_CPU_LOAD_INFO, &numCPUs, &cpuInfo, &numCpuInfo)
        
        var sysCpu: Double = 0.0
        if err == KERN_SUCCESS {
            if let prevInfo = self.prevCPUInfo {
                var inUse: Double = 0
                var total: Double = 0
                
                for i in 0..<Int(numCPUs) {
                    let inUseTicks = Double(cpuInfo[Int(CPU_STATE_MAX) * i + Int(CPU_STATE_USER)]   - prevInfo[Int(CPU_STATE_MAX) * i + Int(CPU_STATE_USER)])
                                   + Double(cpuInfo[Int(CPU_STATE_MAX) * i + Int(CPU_STATE_SYSTEM)] - prevInfo[Int(CPU_STATE_MAX) * i + Int(CPU_STATE_SYSTEM)])
                                   + Double(cpuInfo[Int(CPU_STATE_MAX) * i + Int(CPU_STATE_NICE)]   - prevInfo[Int(CPU_STATE_MAX) * i + Int(CPU_STATE_NICE)])
                    let idleTicks = Double(cpuInfo[Int(CPU_STATE_MAX) * i + Int(CPU_STATE_IDLE)]    - prevInfo[Int(CPU_STATE_MAX) * i + Int(CPU_STATE_IDLE)])
                    
                    total += inUseTicks + idleTicks
                    inUse += inUseTicks
                }
                sysCpu = total > 0 ? (inUse / total) * 100.0 : 0.0
            }
            
            // Clean up old memory
            if let prev = self.prevCPUInfo {
                let prevSize = vm_size_t(self.prevCPUCount * UInt32(MemoryLayout<integer_t>.stride))
                vm_deallocate(mach_task_self_, vm_address_t(bitPattern: prev), prevSize)
            }
            
            self.prevCPUInfo = cpuInfo
            self.prevCPUCount = numCpuInfo
        } else {
            cpuInfo = nil
        }
        return sysCpu
    }
    
    private func getNetworkStats() -> (inBytes: UInt64, outBytes: UInt64) {
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0 else { return (0, 0) }
        
        var bytesIn: UInt64 = 0
        var bytesOut: UInt64 = 0
        var ptr = ifaddr
        
        while ptr != nil {
            defer { ptr = ptr?.pointee.ifa_next }
            let interface = ptr!.pointee
            let addrFamily = interface.ifa_addr.pointee.sa_family
            
            if addrFamily == UInt8(AF_LINK) { // Link layer
                let name = String(cString: interface.ifa_name)
                // Filter specifically for "en" representing physical internet connections instead of local loops
                if name.hasPrefix("en") {
                    let networkData = unsafeBitCast(interface.ifa_data, to: UnsafeMutablePointer<if_data>.self)
                    bytesIn += UInt64(networkData.pointee.ifi_ibytes)
                    bytesOut += UInt64(networkData.pointee.ifi_obytes)
                }
            }
        }
        freeifaddrs(ifaddr)
        return (bytesIn, bytesOut)
    }
    
    deinit {
        timer?.cancel()
        if let prev = self.prevCPUInfo {
            let prevSize = vm_size_t(self.prevCPUCount * UInt32(MemoryLayout<integer_t>.stride))
            vm_deallocate(mach_task_self_, vm_address_t(bitPattern: prev), prevSize)
        }
    }
}
