import SwiftUI

struct TimelineView: View {
    @ObservedObject var viewModel: TeaHorseViewModel
    @Binding var scrollOffset: CGFloat
    
    private let markers = TimelineMarker.markers
    private let nodes = TeaHorseNode.sampleNodes
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                timelineTrack(geometry: geometry)
                
                yearMarkers(geometry: geometry)
                
                altitudeIndicator(geometry: geometry)
            }
        }
    }
    
    private func timelineTrack(geometry: GeometryProxy) -> some View {
        let width = geometry.size.width * 2
        
        return Canvas { context, size in
            var path = Path()
            path.move(to: CGPoint(x: 0, y: size.height / 2))
            
            for i in 0..<200 {
                let x = CGFloat(i) * width / 200
                let y = size.height / 2 + sin(Double(i) * 0.05) * 30
                path.addLine(to: CGPoint(x: x, y: y))
            }
            
            context.stroke(
                path,
                with: .color(Color.scrollBrown.opacity(0.4)),
                style: StrokeStyle(lineWidth: 2, dash: [8, 4])
            )
        }
    }
    
    private func yearMarkers(geometry: GeometryProxy) -> some View {
        let width = geometry.size.width * 2
        
        return ZStack {
            ForEach(markers) { marker in
                VStack(spacing: 4) {
                    Text("\(marker.year)")
                        .font(.bodySmall)
                        .foregroundColor(.scrollBrown)
                    
                    Rectangle()
                        .fill(Color.scrollBrown)
                        .frame(width: 2, height: 15)
                }
                .position(CGPoint(
                    x: marker.position * width,
                    y: geometry.size.height / 2 + 50
                ))
            }
        }
    }
    
    private func altitudeIndicator(geometry: GeometryProxy) -> some View {
        VStack {
            Text("高海拔")
                .font(.caption)
                .foregroundColor(.themeTextLight)
            
            Spacer()
            
            Text("低海拔")
                .font(.caption)
                .foregroundColor(.themeTextLight)
        }
        .frame(width: 40)
        .position(x: 20, y: geometry.size.height / 2)
    }
}

struct EasterEggView: View {
    @EnvironmentObject var audioService: AudioService
    @Binding var isPresented: Bool
    
    @State private var showStars = false
    @State private var starPositions: [CGPoint] = []
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.9)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Text("哀牢山彩蛋")
                    .font(.titleLarge)
                    .foregroundColor(.white)
                
                Text("哈尼族《迁徙古歌》")
                    .font(.titleSmall)
                    .foregroundColor(.white.opacity(0.8))
                
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(hex: "1a1a2e"),
                                    Color(hex: "16213e")
                                ]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(height: 200)
                        .overlay(
                            ZStack {
                                ForEach(0..<starPositions.count, id: \.self) { index in
                                    Circle()
                                        .fill(Color.white)
                                        .frame(width: CGFloat.random(in: 2...4), height: CGFloat.random(in: 2...4))
                                        .position(starPositions[index])
                                        .opacity(showStars ? 1 : 0)
                                        .animation(
                                            Animation.easeInOut(duration: Double.random(in: 0.5...2))
                                                .repeatForever(autoreverses: true),
                                            value: showStars
                                        )
                                }
                                
                                VStack(spacing: 12) {
                                    Image(systemName: "mountain.2.fill")
                                        .font(.system(size: 60))
                                        .foregroundColor(.white.opacity(0.3))
                                    
                                    Text("梯田星空")
                                        .font(.bodyMedium)
                                        .foregroundColor(.white.opacity(0.6))
                                }
                            }
                        )
                }
                .padding(.horizontal)
                
                VStack(spacing: 8) {
                    Text("\"梯田是山的眼泪，歌声是人的记忆\"")
                        .font(.bodyMedium)
                        .foregroundColor(.white)
                        .italic()
                    
                    Text("—— 哈尼族古歌")
                        .font(.bodySmall)
                        .foregroundColor(.white.opacity(0.6))
                }
                .padding()
                
                Button {
                    isPresented = false
                } label: {
                    Text("关闭")
                        .font(.bodyMedium)
                        .foregroundColor(.white)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 12)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(12)
                }
            }
        }
        .onAppear {
            generateStars()
            audioService.playAudio(named: "ailao_ancient_song")
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                showStars = true
            }
        }
        .onDisappear {
            audioService.stopAudio()
        }
    }
    
    private func generateStars() {
        for _ in 0..<50 {
            starPositions.append(CGPoint(
                x: CGFloat.random(in: 20...300),
                y: CGFloat.random(in: 20...180)
            ))
        }
    }
}

#Preview {
    TimelineView(viewModel: TeaHorseViewModel(), scrollOffset: .constant(0))
}
