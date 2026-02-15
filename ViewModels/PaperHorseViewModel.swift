import SwiftUI

class PaperHorseViewModel: ObservableObject {
    @Published var currentStep: PaperHorseStep = .selectTheme
    @Published var selectedTheme: PaperHorseTheme?
    @Published var carvingPaths: [CarvingPath] = []
    @Published var currentPath: CarvingPath?
    @Published var canUndo: Bool = false
    @Published var printedImage: UIImage?
    @Published var isPlaying: Bool = false
    
    private var pathHistory: [[CarvingPath]] = []
    
    var canProceed: Bool {
        switch currentStep {
        case .selectTheme:
            return selectedTheme != nil
        case .carving:
            return !carvingPaths.isEmpty
        case .printing:
            return printedImage != nil
        case .listening:
            return true
        }
    }
    
    func nextStep() {
        if let nextStep = PaperHorseStep(rawValue: currentStep.rawValue + 1) {
            withAnimation(.springGentle) {
                currentStep = nextStep
            }
            
            if currentStep == .printing {
                generatePrintedImage()
            }
        }
    }
    
    func previousStep() {
        if let prevStep = PaperHorseStep(rawValue: currentStep.rawValue - 1) {
            withAnimation(.springGentle) {
                currentStep = prevStep
            }
        }
    }
    
    func selectTheme(_ theme: PaperHorseTheme) {
        selectedTheme = theme
    }
    
    func startNewPath(at point: CGPoint) {
        currentPath = CarvingPath(points: [point])
    }
    
    func addPointToCurrentPath(_ point: CGPoint) {
        currentPath?.points.append(point)
    }
    
    func endCurrentPath() {
        guard let path = currentPath, !path.points.isEmpty else { return }
        
        let simplifiedPath = simplifyPath(path)
        
        pathHistory.append(carvingPaths)
        carvingPaths.append(simplifiedPath)
        currentPath = nil
        canUndo = true
    }
    
    func undo() {
        guard !pathHistory.isEmpty else { return }
        carvingPaths = pathHistory.removeLast()
        canUndo = !pathHistory.isEmpty
    }
    
    func clearCanvas() {
        pathHistory.append(carvingPaths)
        carvingPaths = []
        currentPath = nil
        canUndo = !pathHistory.isEmpty
    }
    
    private func simplifyPath(_ path: CarvingPath) -> CarvingPath {
        let points = path.points
        guard points.count > 2 else { return path }
        
        var simplifiedPoints: [CGPoint] = [points[0]]
        var lastAddedPoint = points[0]
        
        for point in points.dropFirst() {
            let distance = hypot(point.x - lastAddedPoint.x, point.y - lastAddedPoint.y)
            if distance > 5 {
                simplifiedPoints.append(point)
                lastAddedPoint = point
            }
        }
        
        if let lastPoint = points.last, lastPoint != simplifiedPoints.last {
            simplifiedPoints.append(lastPoint)
        }
        
        return CarvingPath(id: path.id, points: simplifiedPoints, lineWidth: path.lineWidth)
    }
    
    private func generatePrintedImage() {
        let size = CGSize(width: 300, height: 400)
        
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { context in
            UIColor.paperWhite.setFill()
            context.fill(CGRect(origin: .zero, size: size))
            
            UIColor.inkBlack.setStroke()
            
            for path in carvingPaths {
                guard path.points.count > 1 else { continue }
                
                let bezierPath = UIBezierPath()
                bezierPath.lineWidth = path.lineWidth
                bezierPath.lineCapStyle = .round
                bezierPath.lineJoinStyle = .round
                
                bezierPath.move(to: path.points[0])
                for i in 1..<path.points.count {
                    bezierPath.addLine(to: path.points[i])
                }
                
                bezierPath.stroke()
            }
        }
        
        if let processedImage = ImageProcessingService.shared.applyWoodcutEffect(to: image) {
            printedImage = processedImage
        } else {
            printedImage = image
        }
    }
    
    func reset() {
        currentStep = .selectTheme
        selectedTheme = nil
        carvingPaths = []
        currentPath = nil
        pathHistory = []
        canUndo = false
        printedImage = nil
        isPlaying = false
    }
}
