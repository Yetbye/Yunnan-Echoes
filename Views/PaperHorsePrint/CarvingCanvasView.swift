import SwiftUI

struct CarvingCanvasView: View {
    @ObservedObject var viewModel: PaperHorseViewModel
    @EnvironmentObject var audioService: AudioService
    
    @State private var currentDrawingPath: Path = Path()
    
    var body: some View {
        VStack(spacing: 16) {
            Text("雕刻")
                .font(.titleMedium)
                .foregroundColor(.themePrimary)
            
            Text("用手指在木板上刻出你的图案")
                .font(.bodyMedium)
                .foregroundColor(.themeTextLight)
            
            ZStack {
                woodTextureBackground
                
                Canvas { context, size in
                    for carvingPath in viewModel.carvingPaths {
                        var path = Path()
                        if let firstPoint = carvingPath.points.first {
                            path.move(to: firstPoint)
                            for point in carvingPath.points.dropFirst() {
                                path.addLine(to: point)
                            }
                        }
                        context.stroke(
                            path,
                            with: .color(Color.paperWhite),
                            lineWidth: carvingPath.lineWidth
                        )
                    }
                    
                    if let currentPath = viewModel.currentPath {
                        var path = Path()
                        if let firstPoint = currentPath.points.first {
                            path.move(to: firstPoint)
                            for point in currentPath.points.dropFirst() {
                                path.addLine(to: point)
                            }
                        }
                        context.stroke(
                            path,
                            with: .color(Color.paperWhite.opacity(0.7)),
                            lineWidth: currentPath.lineWidth
                        )
                    }
                }
                .gesture(dragGesture)
                
                if let theme = viewModel.selectedTheme {
                    themeHintOverlay(theme: theme)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 350)
            .cornerRadius(16)
            .padding(.horizontal)
            
            toolBar
            
            pathCountIndicator
        }
    }
    
    private var woodTextureBackground: some View {
        ZStack {
            Color.woodBrown
            
            Canvas { context, size in
                for _ in 0..<50 {
                    let x = CGFloat.random(in: 0...size.width)
                    let y = CGFloat.random(in: 0...size.height)
                    let width = CGFloat.random(in: 50...200)
                    let height = CGFloat.random(in: 1...3)
                    
                    let rect = CGRect(x: x, y: y, width: width, height: height)
                    context.fill(
                        Path(rect),
                        with: .color(Color.woodLight.opacity(0.3))
                    )
                }
            }
        }
    }
    
    private func themeHintOverlay(theme: PaperHorseTheme) -> some View {
        VStack {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(theme.name)
                        .font(.bodySmall)
                        .foregroundColor(.paperWhite.opacity(0.6))
                    
                    Text(theme.meaning)
                        .font(.caption)
                        .foregroundColor(.paperWhite.opacity(0.4))
                }
                .padding(12)
                .background(Color.black.opacity(0.3))
                .cornerRadius(8)
                
                Spacer()
            }
            
            Spacer()
        }
        .padding()
        .allowsHitTesting(false)
    }
    
    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                let point = value.location
                
                if viewModel.currentPath == nil {
                    viewModel.startNewPath(at: point)
                    audioService.playAudio(named: "sound_carve")
                } else {
                    viewModel.addPointToCurrentPath(point)
                }
            }
            .onEnded { _ in
                viewModel.endCurrentPath()
            }
    }
    
    private var toolBar: some View {
        HStack(spacing: 20) {
            Button {
                viewModel.undo()
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.bodyLarge)
                        .foregroundColor(viewModel.canUndo ? .themePrimary : .themeTextLight)
                    
                    Text("撤销")
                        .font(.caption)
                        .foregroundColor(.themeTextLight)
                }
                .padding(12)
                .background(Color.themeCard)
                .cornerRadius(10)
            }
            .disabled(!viewModel.canUndo)
            
            Button {
                viewModel.clearCanvas()
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: "trash")
                        .font(.bodyLarge)
                        .foregroundColor(.themeSecondary)
                    
                    Text("清空")
                        .font(.caption)
                        .foregroundColor(.themeTextLight)
                }
                .padding(12)
                .background(Color.themeCard)
                .cornerRadius(10)
            }
            .disabled(viewModel.carvingPaths.isEmpty)
            
            Spacer()
            
            VStack(spacing: 4) {
                Image(systemName: "pencil.tip")
                    .font(.bodyLarge)
                    .foregroundColor(.themePrimary)
                
                Text("刻刀")
                    .font(.caption)
                    .foregroundColor(.themeTextLight)
            }
            .padding(12)
            .background(Color.themeCard)
            .cornerRadius(10)
        }
        .padding(.horizontal)
    }
    
    private var pathCountIndicator: some View {
        HStack {
            Image(systemName: "scribble")
                .font(.bodySmall)
                .foregroundColor(.themeTextLight)
            
            Text("\(viewModel.carvingPaths.count) 条刻痕")
                .font(.bodySmall)
                .foregroundColor(.themeTextLight)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.themeCard)
        .cornerRadius(8)
    }
}

#Preview {
    CarvingCanvasView(viewModel: PaperHorseViewModel())
        .environmentObject(AudioService())
}
