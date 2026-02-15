import CoreMotion
import Combine
import SwiftUI

class MotionService: ObservableObject {
    private let motionManager = CMMotionManager()
    private var timer: Timer?
    
    @Published var pitch: Double = 0
    @Published var roll: Double = 0
    @Published var yaw: Double = 0
    @Published var tiltAngle: Double = 0
    @Published var isTiltedEnough: Bool = false
    @Published var tiltDuration: TimeInterval = 0
    
    private var tiltStartTime: Date?
    private let tiltThreshold: Double = 30
    private let requiredTiltDuration: TimeInterval = 2.0
    
    init() {
        startMonitoring()
    }
    
    deinit {
        stopMonitoring()
    }
    
    func startMonitoring() {
        guard motionManager.isDeviceMotionAvailable else {
            print("Device motion not available")
            return
        }
        
        motionManager.deviceMotionUpdateInterval = 1.0 / 60.0
        
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, error in
            guard let self = self, let motion = motion else { return }
            
            DispatchQueue.main.async {
                self.pitch = motion.attitude.pitch * 180 / .pi
                self.roll = motion.attitude.roll * 180 / .pi
                self.yaw = motion.attitude.yaw * 180 / .pi
                
                self.tiltAngle = abs(self.pitch)
                
                let wasTiltedEnough = self.isTiltedEnough
                self.isTiltedEnough = self.tiltAngle > self.tiltThreshold
                
                if self.isTiltedEnough {
                    if self.tiltStartTime == nil {
                        self.tiltStartTime = Date()
                    }
                    if let startTime = self.tiltStartTime {
                        self.tiltDuration = Date().timeIntervalSince(startTime)
                    }
                } else {
                    self.tiltStartTime = nil
                    self.tiltDuration = 0
                }
            }
        }
    }
    
    func stopMonitoring() {
        motionManager.stopDeviceMotionUpdates()
        timer?.invalidate()
        timer = nil
    }
    
    func resetTiltDuration() {
        tiltStartTime = nil
        tiltDuration = 0
    }
    
    var tiltProgress: Double {
        guard isTiltedEnough else { return 0 }
        return min(tiltDuration / requiredTiltDuration, 1.0)
    }
    
    var hasCompletedTilt: Bool {
        return tiltDuration >= requiredTiltDuration
    }
}
