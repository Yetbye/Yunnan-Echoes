import SwiftUI

struct TeaHorseScrollView: View {
    @Binding var isPresented: Bool
    @EnvironmentObject var audioService: AudioService
    @StateObject private var viewModel = TeaHorseViewModel()
    
    @State private var showIntro = true
    @State private var scrollOffset: CGFloat = 0
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.themeBackground
                    .ignoresSafeArea()
                
                if showIntro {
                    introView
                        .transition(.opacity)
                } else {
                    mainContentView(geometry: geometry)
                }
            }
        }
        .onAppear {
            audioService.playAudio(named: "ambience_teahorse", loop: true)
        }
        .onDisappear {
            audioService.stopAudio()
        }
    }
    
    private var introView: some View {
        VStack(spacing: 24) {
            Spacer()
            
            VStack(spacing: 16) {
                Text("茶马古道时光卷轴")
                    .font(.titleLarge)
                    .foregroundColor(.themePrimary)
                
                Text("马帮记忆地图")
                    .font(.titleSmall)
                    .foregroundColor(.themeTextLight)
            }
            
            Spacer()
            
            VStack(spacing: 12) {
                Text("\"沿着马帮足迹，从普洱走到拉萨\"")
                    .font(.bodyLarge)
                    .foregroundColor(.themeText)
                    .italic()
                
                Text("—— 收集沿途的声音与故事")
                    .font(.bodySmall)
                    .foregroundColor(.themeTextLight)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.themeCard)
                    .shadow(radius: 4)
            )
            
            Spacer()
            
            Button("展开卷轴") {
                withAnimation(.easeInOut(duration: 0.5)) {
                    showIntro = false
                }
            }
            .primaryButtonStyle()
            .padding(.bottom, 40)
        }
        .padding()
    }
    
    private func mainContentView(geometry: GeometryProxy) -> some View {
        VStack(spacing: 0) {
            headerView
            
            ZStack {
                scrollBackground
                
                timelineScrollView(geometry: geometry)
                
                if viewModel.selectedNode != nil {
                    memoryCapsuleOverlay
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    
    private var headerView: some View {
        HStack {
            Button {
                withAnimation {
                    isPresented = false
                }
            } label: {
                Image(systemName: "xmark")
                    .font(.bodyLarge)
                    .foregroundColor(.themeText)
                    .padding(12)
                    .background(Color.themeCard)
                    .cornerRadius(10)
            }
            
            Spacer()
            
            Text("茶马古道")
                .font(.titleSmall)
                .foregroundColor(.themePrimary)
            
            Spacer()
            
            Button {
                audioService.isPlaying ? audioService.pauseAudio() : audioService.resumeAudio()
            } label: {
                Image(systemName: audioService.isPlaying ? "speaker.wave.2" : "speaker.slash")
                    .font(.bodyLarge)
                    .foregroundColor(.themeText)
                    .padding(12)
                    .background(Color.themeCard)
                    .cornerRadius(10)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
        .background(Color.themeCard)
    }
    
    private var scrollBackground: some View {
        ZStack {
            Color.scrollYellow
            
            Canvas { context, size in
                for i in 0..<Int(size.height / 30) {
                    let y = CGFloat(i) * 30
                    let path = Path { p in
                        p.move(to: CGPoint(x: 0, y: y))
                        p.addLine(to: CGPoint(x: size.width, y: y))
                    }
                    context.stroke(path, with: .color(Color.scrollBrown.opacity(0.1)), lineWidth: 1)
                }
            }
        }
    }
    
    private func timelineScrollView(geometry: GeometryProxy) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            ZStack(alignment: .leading) {
                timelinePath(geometry: geometry)
                
                timelineMarkers(geometry: geometry)
                
                nodeMarkers(geometry: geometry)
            }
            .frame(width: geometry.size.width * 2, height: geometry.size.height - 100)
            .padding(.horizontal, 40)
        }
    }
    
    private func timelinePath(geometry: GeometryProxy) -> some View {
        let height = geometry.size.height - 100
        let width = geometry.size.width * 2
        
        return Canvas { context, size in
            var path = Path()
            path.move(to: CGPoint(x: 40, y: height * 0.5))
            
            for i in 0..<100 {
                let x = 40 + CGFloat(i) * (width - 80) / 100
                let y = height * 0.5 + sin(Double(i) * 0.1) * 50
                path.addLine(to: CGPoint(x: x, y: y))
            }
            
            context.stroke(
                path,
                with: .color(Color.scrollBrown.opacity(0.5)),
                style: StrokeStyle(lineWidth: 3, dash: [10, 5])
            )
        }
    }
    
    private func timelineMarkers(geometry: GeometryProxy) -> some View {
        let height = geometry.size.height - 100
        let width = geometry.size.width * 2
        
        return ZStack {
            ForEach(TimelineMarker.markers) { marker in
                VStack(spacing: 4) {
                    Text("\(marker.year)")
                        .font(.bodySmall)
                        .foregroundColor(.scrollBrown)
                    
                    Rectangle()
                        .fill(Color.scrollBrown)
                        .frame(width: 2, height: 20)
                }
                .position(CGPoint(
                    x: 40 + marker.position * (width - 80),
                    y: height * 0.5 + 40
                ))
            }
        }
    }
    
    private func nodeMarkers(geometry: GeometryProxy) -> some View {
        let height = geometry.size.height - 100
        let width = geometry.size.width * 2
        
        return ZStack {
            ForEach(TeaHorseNode.sampleNodes) { node in
                NodeMarker(
                    node: node,
                    isVisited: viewModel.visitedNodes.contains(node.id),
                    isSelected: viewModel.selectedNode?.id == node.id
                ) {
                    selectNode(node)
                }
                .position(nodePosition(for: node, width: width, height: height))
            }
        }
    }
    
    private func nodePosition(for node: TeaHorseNode, width: CGFloat, height: CGFloat) -> CGPoint {
        let yearRange: ClosedRange<Int> = 1700...1950
        let yearProgress = CGFloat(node.year - yearRange.lowerBound) / CGFloat(yearRange.upperBound - yearRange.lowerBound)
        
        let altitudeRange: ClosedRange<Int> = 1300...3650
        let altitudeProgress = CGFloat(node.altitude - altitudeRange.lowerBound) / CGFloat(altitudeRange.upperBound - altitudeRange.lowerBound)
        
        let x = 40 + yearProgress * (width - 80)
        let y = height * 0.8 - altitudeProgress * height * 0.5
        
        return CGPoint(x: x, y: y)
    }
    
    private func selectNode(_ node: TeaHorseNode) {
        withAnimation(.springBounce) {
            viewModel.selectNode(node)
        }
        
        audioService.playAudio(named: node.audioFile)
    }
    
    private var memoryCapsuleOverlay: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation {
                        viewModel.selectedNode = nil
                    }
                }
            
            if let node = viewModel.selectedNode {
                MemoryCapsuleView(
                    node: node,
                    isVisited: viewModel.visitedNodes.contains(node.id)
                ) {
                    viewModel.markAsVisited(node)
                    withAnimation {
                        viewModel.selectedNode = nil
                    }
                }
                .transition(.fadeAndScale)
            }
        }
    }
}

struct NodeMarker: View {
    let node: TeaHorseNode
    let isVisited: Bool
    let isSelected: Bool
    let action: () -> Void
    
    @State private var pulseAnimation = false
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                if !isVisited {
                    Circle()
                        .fill(Color.themePrimary.opacity(0.3))
                        .frame(width: 50, height: 50)
                        .scaleEffect(pulseAnimation ? 1.3 : 1.0)
                        .animation(
                            Animation.easeInOut(duration: 2)
                                .repeatForever(autoreverses: true),
                            value: pulseAnimation
                        )
                }
                
                Circle()
                    .fill(isVisited ? Color.themeSecondary : Color.themePrimary)
                    .frame(width: 30, height: 30)
                    .overlay(
                        Circle()
                            .stroke(Color.white, lineWidth: 2)
                    )
                
                if isVisited {
                    Image(systemName: "checkmark")
                        .font(.caption)
                        .foregroundColor(.white)
                }
            }
            
            VStack(spacing: 2) {
                Text(node.name)
                    .font(.bodySmall)
                    .foregroundColor(isSelected ? .themePrimary : .themeText)
                
                Text("\(node.altitude)m")
                    .font(.caption)
                    .foregroundColor(.themeTextLight)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.themeCard)
                    .shadow(radius: 2)
            )
        }
        .onAppear {
            if !isVisited {
                pulseAnimation = true
            }
        }
        .onTapGesture {
            action()
        }
    }
}

#Preview {
    TeaHorseScrollView(isPresented: .constant(true))
        .environmentObject(AudioService())
}
