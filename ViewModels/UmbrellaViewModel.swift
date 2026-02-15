import SwiftUI

class UmbrellaViewModel: ObservableObject {
    @Published var currentStep: UmbrellaStep = .selectBamboo
    @Published var selectedBamboo: BambooStick?
    @Published var paperCoverage: CGFloat = 0
    @Published var paperPasted: Bool = false
    @Published var placedPatterns: [PlacedPattern] = []
    @Published var oilCoverage: CGFloat = 0
    @Published var isComplete: Bool = false
    
    var canProceed: Bool {
        switch currentStep {
        case .selectBamboo:
            return selectedBamboo != nil
        case .pastePaper:
            return paperCoverage >= 0.8
        case .drawPattern:
            return !placedPatterns.isEmpty
        case .applyOil:
            return oilCoverage >= 0.9
        case .complete:
            return true
        }
    }
    
    func nextStep() {
        if let nextStep = UmbrellaStep(rawValue: currentStep.rawValue + 1) {
            withAnimation(.springGentle) {
                currentStep = nextStep
            }
        }
    }
    
    func previousStep() {
        if let prevStep = UmbrellaStep(rawValue: currentStep.rawValue - 1) {
            withAnimation(.springGentle) {
                currentStep = prevStep
            }
        }
    }
    
    func selectBamboo(_ bamboo: BambooStick) {
        selectedBamboo = bamboo
    }
    
    func addPaperCoverage(_ amount: CGFloat) {
        paperCoverage = min(paperCoverage + amount, 1.0)
        if paperCoverage >= 0.8 {
            paperPasted = true
        }
    }
    
    func placePattern(_ pattern: UmbrellaPattern, at position: CGPoint, scale: CGFloat = 1.0, rotation: Angle = .zero) {
        let placed = PlacedPattern(
            id: UUID(),
            pattern: pattern,
            position: position,
            scale: scale,
            rotation: rotation
        )
        placedPatterns.append(placed)
    }
    
    func removePattern(_ placed: PlacedPattern) {
        placedPatterns.removeAll { $0.id == placed.id }
    }
    
    func setOilCoverage(_ coverage: CGFloat) {
        oilCoverage = min(max(coverage, 0), 1.0)
        if oilCoverage >= 0.9 {
            isComplete = true
        }
    }
    
    func reset() {
        currentStep = .selectBamboo
        selectedBamboo = nil
        paperCoverage = 0
        paperPasted = false
        placedPatterns = []
        oilCoverage = 0
        isComplete = false
    }
}

struct PlacedPattern: Identifiable {
    let id: UUID
    let pattern: UmbrellaPattern
    var position: CGPoint
    var scale: CGFloat
    var rotation: Angle
}
