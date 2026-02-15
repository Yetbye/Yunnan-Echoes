import SwiftUI

struct MainMapView: View {
    @Binding var selectedModule: AppModule?
    @Binding var showMainMap: Bool
    @EnvironmentObject var audioService: AudioService
    
    @State private var animationAmount: CGFloat = 1.0
    @State private var showTitle = false
    @State private var showSites = false
    @State private var selectedSite: CulturalSite?
    @State private var hoveredModule: AppModule?
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                backgroundView
                
                mapView(geometry: geometry)
                
                titleView
                
                siteButtons(geometry: geometry)
                
                if let site = selectedSite {
                    siteInfoOverlay(site: site)
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.8)) {
                showTitle = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                withAnimation(.easeInOut(duration: 0.6)) {
                    showSites = true
                }
            }
        }
    }
    
    private var backgroundView: some View {
        Color.themeBackground
            .ignoresSafeArea()
            .overlay(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.themeBackground,
                        Color.themeBackground.opacity(0.95),
                        Color(hex: "E8DFD0").opacity(0.3)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
    }
    
    private func mapView(geometry: GeometryProxy) -> some View {
        Canvas { context, size in
            drawMapBackground(context: context, size: size)
            drawMountains(context: context, size: size)
            drawRivers(context: context, size: size)
            drawRoads(context: context, size: size)
        }
        .frame(width: geometry.size.width, height: geometry.size.height)
    }
    
    private func drawMapBackground(context: GraphicsContext, size: CGSize) {
        let rect = CGRect(origin: .zero, size: size)
        context.fill(Path(rect), with: .color(Color.themeBackground))
        
        for i in 0..<20 {
            let x = CGFloat.random(in: 0...size.width)
            let y = CGFloat.random(in: 0...size.height)
            let circleSize = CGFloat.random(in: 2...6)
            let circle = Path { path in
                path.addEllipse(in: CGRect(x: x, y: y, width: circleSize, height: circleSize))
            }
            context.fill(circle, with: .color(Color.themeBorder.opacity(0.3)))
        }
    }
    
    private func drawMountains(context: GraphicsContext, size: CGSize) {
        let mountainPaths: [[CGPoint]] = [
            [CGPoint(x: 0, y: size.height * 0.7),
             CGPoint(x: size.width * 0.15, y: size.height * 0.35),
             CGPoint(x: size.width * 0.3, y: size.height * 0.6),
             CGPoint(x: size.width * 0.45, y: size.height * 0.25),
             CGPoint(x: size.width * 0.6, y: size.height * 0.5),
             CGPoint(x: size.width * 0.75, y: size.height * 0.3),
             CGPoint(x: size.width * 0.9, y: size.height * 0.55),
             CGPoint(x: size.width, y: size.height * 0.4),
             CGPoint(x: size.width, y: size.height),
             CGPoint(x: 0, y: size.height)]
        ]
        
        for (index, points) in mountainPaths.enumerated() {
            var path = Path()
            path.move(to: points[0])
            for point in points.dropFirst() {
                path.addLine(to: point)
            }
            path.closeSubpath()
            
            let opacity = 0.1 + Double(index) * 0.05
            context.fill(path, with: .color(Color.themePrimary.opacity(opacity)))
        }
    }
    
    private func drawRivers(context: GraphicsContext, size: CGSize) {
        var riverPath = Path()
        riverPath.move(to: CGPoint(x: size.width * 0.2, y: 0))
        riverPath.addCurve(
            to: CGPoint(x: size.width * 0.5, y: size.height * 0.5),
            control1: CGPoint(x: size.width * 0.3, y: size.height * 0.2),
            control2: CGPoint(x: size.width * 0.4, y: size.height * 0.4)
        )
        riverPath.addCurve(
            to: CGPoint(x: size.width * 0.8, y: size.height),
            control1: CGPoint(x: size.width * 0.6, y: size.height * 0.6),
            control2: CGPoint(x: size.width * 0.7, y: size.height * 0.8)
        )
        
        context.stroke(
            riverPath,
            with: .color(Color(hex: "4A90A4").opacity(0.4)),
            lineWidth: 3
        )
        
        var secondRiver = Path()
        secondRiver.move(to: CGPoint(x: size.width * 0.7, y: 0))
        secondRiver.addCurve(
            to: CGPoint(x: size.width * 0.3, y: size.height * 0.7),
            control1: CGPoint(x: size.width * 0.5, y: size.height * 0.3),
            control2: CGPoint(x: size.width * 0.35, y: size.height * 0.5)
        )
        
        context.stroke(
            secondRiver,
            with: .color(Color(hex: "4A90A4").opacity(0.3)),
            lineWidth: 2
        )
    }
    
    private func drawRoads(context: GraphicsContext, size: CGSize) {
        var roadPath = Path()
        roadPath.move(to: CGPoint(x: size.width * 0.1, y: size.height * 0.55))
        roadPath.addCurve(
            to: CGPoint(x: size.width * 0.9, y: size.height * 0.35),
            control1: CGPoint(x: size.width * 0.4, y: size.height * 0.5),
            control2: CGPoint(x: size.width * 0.6, y: size.height * 0.4)
        )
        
        context.stroke(
            roadPath,
            with: .color(Color.themeSecondary.opacity(0.3)),
            style: StrokeStyle(lineWidth: 2, dash: [8, 4])
        )
    }
    
    private var titleView: some View {
        VStack {
            Spacer()
                .frame(height: 60)
            
            if showTitle {
                VStack(spacing: 8) {
                    Text("云迹")
                        .font(.titleLarge)
                        .foregroundColor(.themePrimary)
                    
                    Text("Yunnan Echoes")
                        .font(.titleSmall)
                        .foregroundColor(.themeTextLight)
                    
                    Text("选择你的旅程")
                        .font(.bodyMedium)
                        .foregroundColor(.themeTextLight)
                        .padding(.top, 4)
                }
                .transition(.fadeAndScale)
            }
            
            Spacer()
        }
    }
    
    private func siteButtons(geometry: GeometryProxy) -> some View {
        ZStack {
            ForEach(AppModule.allCases) { module in
                SiteMarker(
                    module: module,
                    isHovered: hoveredModule == module,
                    geometry: geometry
                ) {
                    withAnimation(.springBounce) {
                        selectedModule = module
                        showMainMap = false
                    }
                }
                .onTapGesture {
                    withAnimation(.springBounce) {
                        selectedModule = module
                        showMainMap = false
                    }
                }
                .opacity(showSites ? 1 : 0)
                .offset(y: showSites ? 0 : 20)
            }
        }
    }
    
    private func siteInfoOverlay(site: CulturalSite) -> some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation {
                        selectedSite = nil
                    }
                }
            
            VStack(spacing: 16) {
                Text(site.name)
                    .font(.titleMedium)
                    .foregroundColor(.themePrimary)
                
                Text(site.englishName)
                    .font(.bodyMedium)
                    .foregroundColor(.themeTextLight)
                
                Text(site.description)
                    .font(.bodyMedium)
                    .foregroundColor(.themeText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                Divider()
                    .background(Color.themeBorder)
                
                ForEach(site.culturalElements) { element in
                    HStack {
                        Text(element.type.rawValue)
                            .font(.caption)
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.themeSecondary)
                            .cornerRadius(4)
                        
                        Text(element.name)
                            .font(.bodyMedium)
                            .foregroundColor(.themeText)
                        
                        Spacer()
                    }
                }
                
                Button("开始体验") {
                    withAnimation {
                        selectedSite = nil
                    }
                }
                .primaryButtonStyle()
                .padding(.top, 8)
            }
            .padding(24)
            .background(Color.themeCard)
            .cornerRadius(20)
            .shadow(radius: 20)
            .padding(40)
            .transition(.fadeAndScale)
        }
    }
}

struct SiteMarker: View {
    let module: AppModule
    let isHovered: Bool
    let geometry: GeometryProxy
    let action: () -> Void
    
    @State private var pulseAnimation = false
    
    var body: some View {
        let position = CGPoint(
            x: geometry.size.width * module.coordinate.x,
            y: geometry.size.height * module.coordinate.y
        )
        
        VStack(spacing: 4) {
            ZStack {
                Circle()
                    .fill(Color.themePrimary.opacity(0.2))
                    .frame(width: isHovered ? 60 : 50, height: isHovered ? 60 : 50)
                    .scaleEffect(pulseAnimation ? 1.2 : 1.0)
                    .animation(
                        Animation.easeInOut(duration: 1.5)
                            .repeatForever(autoreverses: true),
                        value: pulseAnimation
                    )
                
                Circle()
                    .fill(Color.themePrimary)
                    .frame(width: 20, height: 20)
                
                Circle()
                    .fill(Color.white)
                    .frame(width: 8, height: 8)
            }
            
            VStack(spacing: 2) {
                Text(module.displayName)
                    .font(.bodySmall)
                    .foregroundColor(.themeText)
                
                Text(module.subtitle)
                    .font(.caption)
                    .foregroundColor(.themeTextLight)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.themeCard)
                    .shadow(color: Color.black.opacity(0.1), radius: 4, y: 2)
            )
        }
        .position(position)
        .onAppear {
            pulseAnimation = true
        }
        .onTapGesture {
            action()
        }
    }
}

#Preview {
    MainMapView(
        selectedModule: .constant(nil),
        showMainMap: .constant(true)
    )
    .environmentObject(AudioService())
}
