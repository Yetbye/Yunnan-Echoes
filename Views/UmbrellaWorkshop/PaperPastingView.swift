import SwiftUI

struct PaperPastingView: View {
    @ObservedObject var viewModel: UmbrellaViewModel
    @State private var paths: [PaperPath] = []
    @State private var currentPath: PaperPath?
    
    var body: some View {
        VStack(spacing: 24) {
            Text("糊宣纸")
                .font(.titleMedium)
                .foregroundColor(.themePrimary)
            
            Text("用手指在伞骨上刷胶，覆盖宣纸")
                .font(.bodyMedium)
                .foregroundColor(.themeTextLight)
            
            ZStack {
                umbrellaFrameView
                
                paperOverlayView
                
                Canvas { context, size in
                    for path in paths {
                        var pathBuilder = Path()
                        if let firstPoint = path.points.first {
                            pathBuilder.move(to: firstPoint)
                            for point in path.points.dropFirst() {
                                pathBuilder.addLine(to: point)
                            }
                        }
                        context.stroke(
                            pathBuilder,
                            with: .color(Color.white.opacity(0.3)),
                            lineWidth: 20
                        )
                    }
                }
                .gesture(dragGesture)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 350)
            .background(Color(hex: "E8DFD0").opacity(0.3))
            .cornerRadius(20)
            
            progressView
        }
        .padding()
    }
    
    private var umbrellaFrameView: some View {
        GeometryReader { geometry in
            let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
            let radius = min(geometry.size.width, geometry.size.height) * 0.4
            
            ZStack {
                ForEach(0..<8) { index in
                    let angle = Angle.degrees(Double(index) * 45)
                    let endX = center.x + radius * cos(angle.radians)
                    let endY = center.y + radius * sin(angle.radians)
                    
                    Path { path in
                        path.move(to: center)
                        path.addLine(to: CGPoint(x: endX, y: endY))
                    }
                    .stroke(Color.woodBrown, lineWidth: 3)
                }
                
                Circle()
                    .stroke(Color.woodBrown, lineWidth: 4)
                    .frame(width: radius * 2, height: radius * 2)
                
                Circle()
                    .fill(Color.woodBrown)
                    .frame(width: 20, height: 20)
                    .position(center)
            }
        }
    }
    
    private var paperOverlayView: some View {
        GeometryReader { geometry in
            let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
            let radius = min(geometry.size.width, geometry.size.height) * 0.4
            
            Circle()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            Color.paperWhite.opacity(viewModel.paperCoverage),
                            Color.paperWhite.opacity(viewModel.paperCoverage * 0.8)
                        ]),
                        center: .center,
                        startRadius: 0,
                        endRadius: radius
                    )
                )
                .frame(width: radius * 2, height: radius * 2)
                .position(center)
                .overlay(
                    wrinkleOverlay(radius: radius, center: center)
                )
        }
        .allowsHitTesting(false)
    }
    
    private func wrinkleOverlay(radius: CGFloat, center: CGPoint) -> some View {
        ZStack {
            ForEach(0..<5) { _ in
                let offsetX = CGFloat.random(in: -radius...radius)
                let offsetY = CGFloat.random(in: -radius...radius)
                
                Circle()
                    .stroke(Color.gray.opacity(0.1), lineWidth: 1)
                    .frame(width: CGFloat.random(in: 20...50), height: CGFloat.random(in: 20...50))
                    .position(CGPoint(x: center.x + offsetX, y: center.y + offsetY))
            }
        }
        .opacity(viewModel.paperCoverage > 0.5 ? 1 : 0)
    }
    
    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                let newPoint = value.location
                
                if currentPath == nil {
                    currentPath = PaperPath(points: [newPoint])
                } else {
                    currentPath?.points.append(newPoint)
                }
                
                viewModel.addPaperCoverage(0.02)
            }
            .onEnded { _ in
                if let path = currentPath {
                    paths.append(path)
                }
                currentPath = nil
            }
    }
    
    private var progressView: some View {
        VStack(spacing: 8) {
            HStack {
                Text("覆盖进度")
                    .font(.bodyMedium)
                    .foregroundColor(.themeTextLight)
                
                Spacer()
                
                Text("\(Int(viewModel.paperCoverage * 100))%")
                    .font(.bodyLarge)
                    .foregroundColor(.themePrimary)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.themeBorder)
                        .frame(height: 8)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.themePrimary)
                        .frame(width: geometry.size.width * viewModel.paperCoverage, height: 8)
                }
            }
            .frame(height: 8)
        }
        .padding()
        .background(Color.themeCard)
        .cornerRadius(12)
    }
}

struct PaperPath: Identifiable {
    let id = UUID()
    var points: [CGPoint]
}

#Preview {
    PaperPastingView(viewModel: UmbrellaViewModel())
}
