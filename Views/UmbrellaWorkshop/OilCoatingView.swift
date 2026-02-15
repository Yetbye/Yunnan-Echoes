import SwiftUI

struct OilCoatingView: View {
    @ObservedObject var viewModel: UmbrellaViewModel
    @ObservedObject var motionService: MotionService
    @EnvironmentObject var audioService: AudioService
    
    @State private var oilDrops: [OilDrop] = []
    @State private var showCompletionHint = false
    
    var body: some View {
        VStack(spacing: 24) {
            Text("上桐油")
                .font(.titleMedium)
                .foregroundColor(.themePrimary)
            
            Text("倾斜设备，让桐油从顶部流淌")
                .font(.bodyMedium)
                .foregroundColor(.themeTextLight)
            
            ZStack {
                umbrellaWithOil
                
                oilDropsView
                
                tiltIndicator
            }
            .frame(maxWidth: .infinity)
            .frame(height: 350)
            .background(Color(hex: "E8DFD0").opacity(0.3))
            .cornerRadius(20)
            
            progressSection
            
            if motionService.hasCompletedTilt {
                completionMessage
            }
        }
        .padding()
        .onAppear {
            motionService.startMonitoring()
        }
        .onDisappear {
            motionService.stopMonitoring()
        }
        .onChange(of: motionService.tiltAngle) { _, newValue in
            updateOilFlow(tiltAngle: newValue)
        }
    }
    
    private var umbrellaWithOil: some View {
        GeometryReader { geometry in
            let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
            let radius = min(geometry.size.width, geometry.size.height) * 0.4
            
            ZStack {
                Circle()
                    .fill(Color.paperWhite)
                    .frame(width: radius * 2, height: radius * 2)
                
                Circle()
                    .fill(
                        RadialGradient(
                            gradient: Gradient(colors: [
                                Color(hex: "D4A574").opacity(viewModel.oilCoverage),
                                Color(hex: "C49A6C").opacity(viewModel.oilCoverage * 0.7)
                            ]),
                            center: .top,
                            startRadius: 0,
                            endRadius: radius
                        )
                    )
                    .frame(width: radius * 2, height: radius * 2)
                    .mask(
                        Rectangle()
                            .frame(height: radius * 2 * viewModel.oilCoverage)
                            .position(x: center.x, y: center.y - radius + radius * viewModel.oilCoverage)
                    )
                
                Circle()
                    .stroke(Color.woodBrown, lineWidth: 2)
                    .frame(width: radius * 2, height: radius * 2)
                
                ForEach(viewModel.placedPatterns) { placed in
                    PatternSymbol(name: placed.pattern.symbolName, color: Color(hex: placed.pattern.color))
                        .font(.system(size: 30 * placed.scale))
                        .rotationEffect(placed.rotation)
                        .position(placed.position)
                        .opacity(0.8)
                }
            }
            .position(center)
        }
    }
    
    private var oilDropsView: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(oilDrops) { drop in
                    Circle()
                        .fill(Color(hex: "D4A574").opacity(0.6))
                        .frame(width: drop.size, height: drop.size)
                        .position(drop.position)
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + drop.duration) {
                                oilDrops.removeAll { $0.id == drop.id }
                            }
                        }
                }
            }
        }
        .allowsHitTesting(false)
    }
    
    private var tiltIndicator: some View {
        VStack {
            HStack {
                Spacer()
                
                VStack(spacing: 4) {
                    Image(systemName: "iphone.gen3.radiowaves.left.and.right")
                        .font(.titleMedium)
                        .foregroundColor(motionService.isTiltedEnough ? Color.themePrimary : Color.themeTextLight)
                        .rotationEffect(.degrees(motionService.pitch))
                    
                    Text("\(Int(motionService.tiltAngle))°")
                        .font(.bodySmall)
                        .foregroundColor(.themeTextLight)
                }
                .padding(12)
                .background(Color.themeCard)
                .cornerRadius(10)
            }
            
            Spacer()
        }
        .padding()
    }
    
    private var progressSection: some View {
        VStack(spacing: 12) {
            HStack {
                Text("油膜覆盖")
                    .font(.bodyMedium)
                    .foregroundColor(.themeTextLight)
                
                Spacer()
                
                Text("\(Int(viewModel.oilCoverage * 100))%")
                    .font(.bodyLarge)
                    .foregroundColor(.themePrimary)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.themeBorder)
                        .frame(height: 8)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [Color(hex: "D4A574"), Color(hex: "C49A6C")]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * viewModel.oilCoverage, height: 8)
                }
            }
            .frame(height: 8)
            
            HStack {
                Text("倾斜进度")
                    .font(.bodySmall)
                    .foregroundColor(.themeTextLight)
                
                Spacer()
                
                Text("\(Int(motionService.tiltProgress * 100))%")
                    .font(.bodyMedium)
                    .foregroundColor(motionService.isTiltedEnough ? Color.themePrimary : Color.themeTextLight)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.themeBorder)
                        .frame(height: 4)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.themeSecondary)
                        .frame(width: geometry.size.width * motionService.tiltProgress, height: 4)
                }
            }
            .frame(height: 4)
        }
        .padding()
        .background(Color.themeCard)
        .cornerRadius(12)
    }
    
    private var completionMessage: some View {
        Text("完成！油纸伞已上好桐油")
            .font(.bodyLarge)
            .foregroundColor(.themePrimary)
            .padding()
            .background(Color.themeCard)
            .cornerRadius(12)
            .transition(.fadeAndScale)
    }
    
    private func updateOilFlow(tiltAngle: Double) {
        guard motionService.isTiltedEnough else { return }
        
        viewModel.setOilCoverage(viewModel.oilCoverage + 0.005)
        
        if Double.random(in: 0...1) < 0.3 {
            let drop = OilDrop(
                position: CGPoint(
                    x: CGFloat.random(in: 50...300),
                    y: CGFloat.random(in: 0...50)
                ),
                size: CGFloat.random(in: 4...10),
                duration: Double.random(in: 1...3)
            )
            oilDrops.append(drop)
        }
    }
}

struct OilDrop: Identifiable {
    let id = UUID()
    var position: CGPoint
    let size: CGFloat
    let duration: Double
}

#Preview {
    OilCoatingView(
        viewModel: UmbrellaViewModel(),
        motionService: MotionService()
    )
    .environmentObject(AudioService())
}
