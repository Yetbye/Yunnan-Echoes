import SwiftUI

struct PrintingResultView: View {
    @ObservedObject var viewModel: PaperHorseViewModel
    @EnvironmentObject var audioService: AudioService
    
    @State private var showPrintAnimation = false
    @State private var printProgress: CGFloat = 0
    @State private var showResult = false
    
    var body: some View {
        VStack(spacing: 24) {
            Text("印刷")
                .font(.titleMedium)
                .foregroundColor(.themePrimary)
            
            Text("点击刷墨，生成你的纸马")
                .font(.bodyMedium)
                .foregroundColor(.themeTextLight)
            
            ZStack {
                paperBackground
                
                if showResult, let image = viewModel.printedImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 250, height: 350)
                        .transition(.opacity)
                        .onTapGesture {
                            viewModel.nextStep()
                        }
                }
                
                if showPrintAnimation {
                    printAnimationOverlay
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 400)
            .cornerRadius(16)
            .padding(.horizontal)
            
            if !showResult {
                Button {
                    startPrinting()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "drop.fill")
                            .font(.bodyLarge)
                        
                        Text("刷墨印刷")
                            .font(.bodyLarge)
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 16)
                    .background(Color.inkBlack)
                    .cornerRadius(12)
                }
            } else {
                VStack(spacing: 8) {
                    Text("纸马已完成")
                        .font(.bodyLarge)
                        .foregroundColor(.themePrimary)
                    
                    Text("点击纸马聆听故事")
                        .font(.bodySmall)
                        .foregroundColor(.themeTextLight)
                }
            }
        }
        .onAppear {
            viewModel.printedImage = nil
        }
    }
    
    private var paperBackground: some View {
        ZStack {
            Color.paperWhite
            
            Canvas { context, size in
                for _ in 0..<30 {
                    let x = CGFloat.random(in: 0...size.width)
                    let y = CGFloat.random(in: 0...size.height)
                    let circleSize = CGFloat.random(in: 1...3)
                    
                    let circle = Path { path in
                        path.addEllipse(in: CGRect(x: x, y: y, width: circleSize, height: circleSize))
                    }
                    context.fill(circle, with: .color(Color.gray.opacity(0.1)))
                }
            }
        }
    }
    
    private var printAnimationOverlay: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black.opacity(0.3)
                
                VStack(spacing: 16) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(1.5)
                    
                    Text("印刷中...")
                        .font(.bodyLarge)
                        .foregroundColor(.white)
                    
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.white.opacity(0.3))
                                .frame(height: 8)
                            
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.white)
                                .frame(width: geo.size.width * printProgress, height: 8)
                        }
                    }
                    .frame(width: 200, height: 8)
                }
                .padding(32)
                .background(Color.black.opacity(0.6))
                .cornerRadius(16)
            }
        }
    }
    
    private func startPrinting() {
        withAnimation {
            showPrintAnimation = true
        }
        
        audioService.playAudio(named: "sound_print_rub")
        
        Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { timer in
            printProgress += 0.05
            
            if printProgress >= 1.0 {
                timer.invalidate()
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    withAnimation {
                        showPrintAnimation = false
                        showResult = true
                    }
                }
            }
        }
    }
}

#Preview {
    PrintingResultView(viewModel: PaperHorseViewModel())
        .environmentObject(AudioService())
}
