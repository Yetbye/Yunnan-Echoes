import SwiftUI

struct PatternDrawingView: View {
    @ObservedObject var viewModel: UmbrellaViewModel
    @State private var selectedPattern: UmbrellaPattern?
    @State private var dragOffset: CGSize = .zero
    @State private var currentScale: CGFloat = 1.0
    @State private var currentRotation: Angle = .zero
    @State private var editingPattern: PlacedPattern?
    
    private let patterns = UmbrellaPattern.samplePatterns
    
    var body: some View {
        VStack(spacing: 16) {
            Text("手绘纹样")
                .font(.titleMedium)
                .foregroundColor(.themePrimary)
            
            Text("拖拽纹样到伞面，双指缩放旋转")
                .font(.bodyMedium)
                .foregroundColor(.themeTextLight)
            
            patternSelector
            
            ZStack {
                umbrellaCanvas
                
                ForEach(viewModel.placedPatterns) { placed in
                    PlacedPatternView(
                        placed: placed,
                        isEditing: editingPattern?.id == placed.id
                    ) {
                        editingPattern = placed
                    }
                    .onDelete {
                        viewModel.removePattern(placed)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 300)
            .background(Color(hex: "E8DFD0").opacity(0.3))
            .cornerRadius(20)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        if let pattern = selectedPattern {
                            dragOffset = value.translation
                        }
                    }
                    .onEnded { value in
                        if let pattern = selectedPattern {
                            let position = value.location
                            viewModel.placePattern(
                                pattern,
                                at: position,
                                scale: currentScale,
                                rotation: currentRotation
                            )
                            selectedPattern = nil
                            dragOffset = .zero
                        }
                    }
            )
            
            if !viewModel.placedPatterns.isEmpty {
                placedPatternsList
            }
        }
        .padding()
    }
    
    private var patternSelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(patterns) { pattern in
                    PatternCard(
                        pattern: pattern,
                        isSelected: selectedPattern?.id == pattern.id
                    ) {
                        selectedPattern = pattern
                    }
                }
            }
            .padding(.horizontal)
        }
        .frame(height: 100)
    }
    
    private var umbrellaCanvas: some View {
        GeometryReader { geometry in
            let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
            let radius = min(geometry.size.width, geometry.size.height) * 0.4
            
            ZStack {
                Circle()
                    .fill(Color.paperWhite)
                    .frame(width: radius * 2, height: radius * 2)
                
                Circle()
                    .stroke(Color.woodBrown, lineWidth: 2)
                    .frame(width: radius * 2, height: radius * 2)
            }
            .position(center)
        }
    }
    
    private var placedPatternsList: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(viewModel.placedPatterns) { placed in
                    HStack(spacing: 4) {
                        Text(placed.pattern.name)
                            .font(.bodySmall)
                            .foregroundColor(.themeText)
                        
                        Button {
                            viewModel.removePattern(placed)
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.caption)
                                .foregroundColor(.themeTextLight)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.themeCard)
                    .cornerRadius(8)
                }
            }
        }
        .frame(height: 36)
    }
}

struct PatternCard: View {
    let pattern: UmbrellaPattern
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(Color.themeCard)
                    .frame(width: 60, height: 60)
                    .shadow(color: isSelected ? Color.themePrimary.opacity(0.3) : Color.clear, radius: 4)
                
                PatternSymbol(name: pattern.symbolName, color: Color(hex: pattern.color))
                    .font(.titleMedium)
            }
            .overlay(
                Circle()
                    .stroke(isSelected ? Color.themePrimary : Color.clear, lineWidth: 2)
            )
            
            VStack(spacing: 2) {
                Text(pattern.name)
                    .font(.bodySmall)
                    .foregroundColor(.themeText)
                
                Text(pattern.meaning)
                    .font(.caption)
                    .foregroundColor(.themeTextLight)
                    .lineLimit(1)
            }
        }
        .onTapGesture {
            action()
        }
    }
}

struct PlacedPatternView: View {
    let placed: PlacedPattern
    let isEditing: Bool
    let onSelect: () -> Void
    
    @State private var scale: CGFloat = 1.0
    @State private var rotation: Angle = .zero
    
    var body: some View {
        ZStack {
            PatternSymbol(name: placed.pattern.symbolName, color: Color(hex: placed.pattern.color))
                .font(.system(size: 40 * placed.scale))
                .rotationEffect(placed.rotation)
                .position(placed.position)
                .onTapGesture {
                    onSelect()
                }
            
            if isEditing {
                Circle()
                    .stroke(Color.themePrimary, lineWidth: 2)
                    .frame(width: 60 * placed.scale, height: 60 * placed.scale)
                    .position(placed.position)
            }
        }
    }
    
    func onDelete(perform action: @escaping () -> Void) -> some View {
        self.contextMenu {
            Button(role: .destructive) {
                action()
            } label: {
                Label("删除", systemImage: "trash")
            }
        }
    }
}

struct PatternSymbol: View {
    let name: String
    let color: Color
    
    var body: some View {
        switch name {
        case "butterfly":
            Image(systemName: "butterfly.fill")
                .foregroundColor(color)
        case "camellia":
            Image(systemName: "camera.metering.matrix")
                .foregroundColor(color)
        case "dragon":
            Image(systemName: "flame.fill")
                .foregroundColor(color)
        case "plum":
            Image(systemName: "snowflake")
                .foregroundColor(color)
        case "fishLotus":
            Image(systemName: "drop.fill")
                .foregroundColor(color)
        default:
            Image(systemName: "star.fill")
                .foregroundColor(color)
        }
    }
}

#Preview {
    PatternDrawingView(viewModel: UmbrellaViewModel())
}
