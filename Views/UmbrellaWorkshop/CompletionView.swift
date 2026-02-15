import SwiftUI

struct CompletionView: View {
    @ObservedObject var viewModel: UmbrellaViewModel
    @Binding var isPresented: Bool
    @State private var showShareSheet = false
    
    var body: some View {
        VStack(spacing: 24) {
            Text("恭喜完成！")
                .font(.titleLarge)
                .foregroundColor(.themePrimary)
            
            Text("你的油纸伞已制作完成")
                .font(.bodyMedium)
                .foregroundColor(.themeTextLight)
            
            ZStack {
                completedUmbrellaView
                
                VStack {
                    Spacer()
                    Text("这把伞，能为你遮雨，也能为记忆遮尘。")
                        .font(.bodyMedium)
                        .foregroundColor(.themeText)
                        .italic()
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.themeCard.opacity(0.9))
                        )
                        .padding()
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 400)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(hex: "E8DFD0"),
                        Color.themeBackground
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .cornerRadius(20)
            
            HStack(spacing: 16) {
                Button {
                    viewModel.reset()
                } label: {
                    Label("重新制作", systemImage: "arrow.counterclockwise")
                        .font(.bodyMedium)
                        .foregroundColor(.themePrimary)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(Color.themeCard)
                        .cornerRadius(12)
                }
                
                Button {
                    showShareSheet = true
                } label: {
                    Label("分享", systemImage: "square.and.arrow.up")
                        .font(.bodyMedium)
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(Color.themePrimary)
                        .cornerRadius(12)
                }
            }
            
            Button {
                isPresented = false
            } label: {
                Text("返回地图")
                    .font(.bodyMedium)
                    .foregroundColor(.themeTextLight)
            }
            .padding(.top, 8)
        }
        .padding()
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(
                items: ["我刚刚在「云迹」App中制作了一把油纸伞！"],
                umbrellaImage: generateUmbrellaImage()
            )
        }
    }
    
    private var completedUmbrellaView: some View {
        GeometryReader { geometry in
            let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
            let radius = min(geometry.size.width, geometry.size.height) * 0.35
            
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            gradient: Gradient(colors: [
                                Color.paperWhite,
                                Color(hex: "F5E6D3")
                            ]),
                            center: .center,
                            startRadius: 0,
                            endRadius: radius
                        )
                    )
                    .frame(width: radius * 2, height: radius * 2)
                
                Circle()
                    .fill(
                        RadialGradient(
                            gradient: Gradient(colors: [
                                Color(hex: "D4A574").opacity(0.4),
                                Color(hex: "C49A6C").opacity(0.3)
                            ]),
                            center: .top,
                            startRadius: 0,
                            endRadius: radius
                        )
                    )
                    .frame(width: radius * 2, height: radius * 2)
                
                Circle()
                    .stroke(Color.woodBrown, lineWidth: 3)
                    .frame(width: radius * 2, height: radius * 2)
                
                ForEach(0..<8) { index in
                    let angle = Angle.degrees(Double(index) * 45)
                    let endX = center.x + radius * cos(angle.radians)
                    let endY = center.y + radius * sin(angle.radians)
                    
                    Path { path in
                        path.move(to: center)
                        path.addLine(to: CGPoint(x: endX, y: endY))
                    }
                    .stroke(Color.woodBrown.opacity(0.5), lineWidth: 2)
                }
                
                ForEach(viewModel.placedPatterns) { placed in
                    let adjustedPosition = CGPoint(
                        x: placed.position.x * (geometry.size.width / 350),
                        y: placed.position.y * (geometry.size.height / 300)
                    )
                    
                    PatternSymbol(name: placed.pattern.symbolName, color: Color(hex: placed.pattern.color))
                        .font(.system(size: 35 * placed.scale))
                        .rotationEffect(placed.rotation)
                        .position(adjustedPosition)
                        .shadow(color: Color.black.opacity(0.1), radius: 2)
                }
                
                Circle()
                    .fill(Color.woodBrown)
                    .frame(width: 16, height: 16)
                    .position(center)
                
                Rectangle()
                    .fill(Color.woodBrown)
                    .frame(width: 4, height: radius * 0.8)
                    .position(CGPoint(x: center.x, y: center.y + radius + radius * 0.4))
            }
        }
    }
    
    private func generateUmbrellaImage() -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 300, height: 300))
        
        return renderer.image { context in
            let center = CGPoint(x: 150, y: 150)
            let radius: CGFloat = 120
            
            UIColor.paperWhite.setFill()
            context.fill(CGRect(origin: .zero, size: CGSize(width: 300, height: 300)))
            
            let path = UIBezierPath(ovalIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
            UIColor(hex: "F5E6D3").setFill()
            path.fill()
            
            UIColor.woodBrown.setStroke()
            path.lineWidth = 3
            path.stroke()
            
            UIColor.woodBrown.setFill()
            UIBezierPath(ovalIn: CGRect(x: center.x - 8, y: center.y - 8, width: 16, height: 16)).fill()
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    let umbrellaImage: UIImage
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let activityItems: [Any] = items + [umbrellaImage]
        let controller = UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    CompletionView(
        viewModel: UmbrellaViewModel(),
        isPresented: .constant(true)
    )
}
