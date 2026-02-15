import SwiftUI

struct StoryListeningView: View {
    @ObservedObject var viewModel: PaperHorseViewModel
    @Binding var isPresented: Bool
    @EnvironmentObject var audioService: AudioService
    
    @State private var showStory = false
    @State private var currentSubtitle: String = ""
    @State private var storyProgress: CGFloat = 0
    
    private let storyTexts = [
        "这张纸马，是我奶奶在饥荒年刻的...",
        "那时候，我们彝族人相信，",
        "只要心诚，纸马就能带走厄运，",
        "带来祖先的庇佑。",
        "如今，会这门手艺的人越来越少了，",
        "但只要还有人记得，",
        "这些故事就不会消失。"
    ]
    
    var body: some View {
        VStack(spacing: 24) {
            Text("聆听")
                .font(.titleMedium)
                .foregroundColor(.themePrimary)
            
            Text("点击纸马，聆听它的故事")
                .font(.bodyMedium)
                .foregroundColor(.themeTextLight)
            
            ZStack {
                paperBackground
                
                if let image = viewModel.printedImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 200, height: 280)
                        .opacity(showStory ? 0.7 : 1)
                        .onTapGesture {
                            if !showStory {
                                startStory()
                            }
                        }
                }
                
                if showStory {
                    storyOverlay
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 350)
            .cornerRadius(16)
            .padding(.horizontal)
            
            if showStory {
                storyControls
            } else {
                tapHint
            }
        }
        .onAppear {
            if let theme = viewModel.selectedTheme {
                audioService.preloadAudio(named: theme.audioFile)
            }
        }
    }
    
    private var paperBackground: some View {
        ZStack {
            Color.paperWhite
            
            Canvas { context, size in
                for _ in 0..<20 {
                    let x = CGFloat.random(in: 0...size.width)
                    let y = CGFloat.random(in: 0...size.height)
                    let circleSize = CGFloat.random(in: 1...2)
                    
                    let circle = Path { path in
                        path.addEllipse(in: CGRect(x: x, y: y, width: circleSize, height: circleSize))
                    }
                    context.fill(circle, with: .color(Color.gray.opacity(0.1)))
                }
            }
        }
    }
    
    private var storyOverlay: some View {
        VStack {
            Spacer()
            
            VStack(spacing: 12) {
                Text(currentSubtitle)
                    .font(.bodyLarge)
                    .foregroundColor(.themeText)
                    .multilineTextAlignment(.center)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.themeCard.opacity(0.95))
                    )
                    .transition(.opacity)
                
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.themeBorder)
                            .frame(height: 4)
                        
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.themePrimary)
                            .frame(width: geo.size.width * storyProgress, height: 4)
                    }
                }
                .frame(height: 4)
                .padding(.horizontal)
            }
            .padding()
        }
    }
    
    private var storyControls: some View {
        HStack(spacing: 20) {
            Button {
                audioService.stopAudio()
                showStory = false
                storyProgress = 0
                currentSubtitle = ""
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: "stop.fill")
                        .font(.bodyLarge)
                        .foregroundColor(.themeSecondary)
                    
                    Text("停止")
                        .font(.caption)
                        .foregroundColor(.themeTextLight)
                }
                .padding(12)
                .background(Color.themeCard)
                .cornerRadius(10)
            }
            
            Button {
                audioService.pauseAudio()
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: audioService.isPlaying ? "pause.fill" : "play.fill")
                        .font(.bodyLarge)
                        .foregroundColor(.themePrimary)
                    
                    Text(audioService.isPlaying ? "暂停" : "播放")
                        .font(.caption)
                        .foregroundColor(.themeTextLight)
                }
                .padding(12)
                .background(Color.themeCard)
                .cornerRadius(10)
            }
            
            Spacer()
            
            Button {
                viewModel.reset()
                isPresented = false
            } label: {
                Text("返回地图")
                    .font(.bodyMedium)
                    .foregroundColor(.themeTextLight)
            }
        }
        .padding(.horizontal)
    }
    
    private var tapHint: some View {
        HStack {
            Image(systemName: "hand.tap")
                .font(.bodyMedium)
                .foregroundColor(.themeTextLight)
            
            Text("点击纸马开始聆听")
                .font(.bodyMedium)
                .foregroundColor(.themeTextLight)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Color.themeCard)
        .cornerRadius(10)
    }
    
    private func startStory() {
        showStory = true
        
        if let theme = viewModel.selectedTheme {
            audioService.playAudio(named: theme.audioFile)
        }
        
        var currentIndex = 0
        let totalDuration: TimeInterval = 30
        let interval = totalDuration / Double(storyTexts.count)
        
        Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { timer in
            guard currentIndex < storyTexts.count else {
                timer.invalidate()
                return
            }
            
            withAnimation {
                currentSubtitle = storyTexts[currentIndex]
                storyProgress = CGFloat(currentIndex + 1) / CGFloat(storyTexts.count)
            }
            
            currentIndex += 1
        }
    }
}

#Preview {
    StoryListeningView(viewModel: PaperHorseViewModel(), isPresented: .constant(true))
        .environmentObject(AudioService())
}
