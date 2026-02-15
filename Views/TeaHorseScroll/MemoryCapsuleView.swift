import SwiftUI

struct MemoryCapsuleView: View {
    let node: TeaHorseNode
    let isVisited: Bool
    let onClose: () -> Void
    
    @EnvironmentObject var audioService: AudioService
    @State private var imageOpacity: Double = 0
    @State private var showProverb: Bool = false
    
    var body: some View {
        VStack(spacing: 20) {
            headerSection
            
            imageSection
            
            descriptionSection
            
            proverbSection
            
            closeButton
        }
        .padding(24)
        .background(Color.themeCard)
        .cornerRadius(20)
        .shadow(radius: 20)
        .padding(32)
        .onAppear {
            animateContent()
        }
    }
    
    private var headerSection: some View {
        VStack(spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(node.name)
                        .font(.titleMedium)
                        .foregroundColor(.themePrimary)
                    
                    Text(node.englishName)
                        .font(.bodyMedium)
                        .foregroundColor(.themeTextLight)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(node.year)年")
                        .font(.bodyMedium)
                        .foregroundColor(.themeText)
                    
                    Text("海拔 \(node.altitude)m")
                        .font(.bodySmall)
                        .foregroundColor(.themeTextLight)
                }
            }
            
            if isVisited {
                HStack(spacing: 4) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundColor(.themeSecondary)
                    
                    Text("已探索")
                        .font(.caption)
                        .foregroundColor(.themeSecondary)
                }
            }
        }
    }
    
    private var imageSection: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(hex: "E8DFD0"))
                .frame(height: 150)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.themeBorder, lineWidth: 1)
                )
            
            ZStack {
                Image(systemName: "photo")
                    .font(.system(size: 50))
                    .foregroundColor(.themeTextLight.opacity(0.3))
                
                if imageOpacity > 0 {
                    Rectangle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color.themePrimary.opacity(0.3),
                                    Color.themeSecondary.opacity(0.2)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .cornerRadius(12)
                        .opacity(imageOpacity)
                }
            }
            .frame(height: 150)
        }
    }
    
    private var descriptionSection: some View {
        Text(node.description)
            .font(.bodyMedium)
            .foregroundColor(.themeText)
            .multilineTextAlignment(.center)
            .padding(.horizontal)
    }
    
    private var proverbSection: some View {
        VStack(spacing: 8) {
            Text("\"\(node.proverb)\"")
                .font(.bodyMedium)
                .foregroundColor(.themePrimary)
                .italic()
                .multilineTextAlignment(.center)
                .opacity(showProverb ? 1 : 0)
            
            Text(node.proverbEnglish)
                .font(.bodySmall)
                .foregroundColor(.themeTextLight)
                .italic()
                .multilineTextAlignment(.center)
                .opacity(showProverb ? 1 : 0)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.themeBackground)
        )
    }
    
    private var closeButton: some View {
        Button {
            onClose()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "checkmark")
                    .font(.bodyMedium)
                
                Text("继续旅程")
                    .font(.bodyMedium)
            }
            .foregroundColor(.white)
            .padding(.horizontal, 32)
            .padding(.vertical, 12)
            .background(Color.themePrimary)
            .cornerRadius(12)
        }
    }
    
    private func animateContent() {
        withAnimation(.easeInOut(duration: 1.5)) {
            imageOpacity = 1.0
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            withAnimation(.easeInOut(duration: 0.5)) {
                showProverb = true
            }
        }
    }
}

#Preview {
    MemoryCapsuleView(
        node: TeaHorseNode.sampleNodes[0],
        isVisited: false,
        onClose: {}
    )
    .environmentObject(AudioService())
}
