import SwiftUI

struct BambooSelectionView: View {
    @ObservedObject var viewModel: UmbrellaViewModel
    @State private var selectedIndex: Int?
    @State private var dragOffset: CGFloat = 0
    
    private let bambooSticks = BambooStick.sampleSticks
    
    var body: some View {
        VStack(spacing: 24) {
            Text("选择竹条")
                .font(.titleMedium)
                .foregroundColor(.themePrimary)
            
            Text("滑动查看不同弧度的竹条，点击选择")
                .font(.bodyMedium)
                .foregroundColor(.themeTextLight)
            
            Spacer()
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 20) {
                    ForEach(Array(bambooSticks.enumerated()), id: \.element.id) { index, stick in
                        BambooStickView(
                            stick: stick,
                            isSelected: selectedIndex == index
                        )
                        .onTapGesture {
                            withAnimation(.springBounce) {
                                selectedIndex = index
                                viewModel.selectBamboo(stick)
                            }
                        }
                    }
                }
                .padding(.horizontal, 40)
            }
            .frame(height: 200)
            
            Spacer()
            
            if let selected = viewModel.selectedBamboo {
                VStack(spacing: 8) {
                    Text("已选择")
                        .font(.bodySmall)
                        .foregroundColor(.themeTextLight)
                    
                    Text("弧度: \(Int(selected.curvature * 100))%")
                        .font(.bodyLarge)
                        .foregroundColor(.themePrimary)
                    
                    Text("适合制作\(selected.curvature > 0.5 ? "大号" : "小号")油纸伞")
                        .font(.bodySmall)
                        .foregroundColor(.themeTextLight)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.themeCard)
                        .shadow(radius: 4)
                )
                .transition(.fadeAndScale)
            }
        }
        .padding()
    }
}

struct BambooStickView: View {
    let stick: BambooStick
    let isSelected: Bool
    
    @State private var animateBend = false
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(isSelected ? Color.themePrimary.opacity(0.1) : Color.clear)
                    .frame(width: 100, height: 100)
                
                BambooShape(curvature: stick.curvature, animateBend: animateBend)
                    .stroke(
                        isSelected ? Color.themePrimary : Color.woodBrown,
                        style: StrokeStyle(lineWidth: stick.thickness, lineCap: .round)
                    )
                    .frame(width: 80, height: 80)
                    .onAppear {
                        withAnimation(
                            Animation.easeInOut(duration: 1.5)
                                .repeatForever(autoreverses: true)
                        ) {
                            animateBend = true
                        }
                    }
            }
            
            VStack(spacing: 4) {
                Text("\(Int(stick.curvature * 100))%")
                    .font(.bodyMedium)
                    .foregroundColor(isSelected ? .themePrimary : .themeText)
                
                Text("弧度")
                    .font(.caption)
                    .foregroundColor(.themeTextLight)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(isSelected ? Color.themeCard : Color.clear)
                .shadow(color: isSelected ? Color.black.opacity(0.1) : Color.clear, radius: 8)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isSelected ? Color.themePrimary : Color.clear, lineWidth: 2)
        )
    }
}

struct BambooShape: Shape {
    let curvature: Double
    let animateBend: Bool
    
    var animatableData: Double {
        get { curvature }
        set { }
    }
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        let startX = rect.midX
        let startY = rect.maxY
        let endY = rect.minY
        
        let bendAmount = curvature * (animateBend ? 30 : 0)
        
        path.move(to: CGPoint(x: startX, y: startY))
        
        path.addQuadCurve(
            to: CGPoint(x: startX, y: endY),
            control: CGPoint(x: startX + bendAmount, y: rect.midY)
        )
        
        return path
    }
}

#Preview {
    BambooSelectionView(viewModel: UmbrellaViewModel())
}
