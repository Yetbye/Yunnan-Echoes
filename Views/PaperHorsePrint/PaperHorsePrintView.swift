import SwiftUI

struct PaperHorsePrintView: View {
    @Binding var isPresented: Bool
    @EnvironmentObject var audioService: AudioService
    @StateObject private var viewModel = PaperHorseViewModel()
    
    @State private var showIntro = true
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.themeBackground
                    .ignoresSafeArea()
                
                if showIntro {
                    introView
                        .transition(.opacity)
                } else {
                    mainContentView
                }
            }
        }
        .onAppear {
            audioService.playAudio(named: "ambience_jianshui", loop: true)
        }
        .onDisappear {
            audioService.stopAudio()
        }
    }
    
    private var introView: some View {
        VStack(spacing: 24) {
            Spacer()
            
            VStack(spacing: 16) {
                Text("建水纸马印梦")
                    .font(.titleLarge)
                    .foregroundColor(.themePrimary)
                
                Text("彝族祈福版画创作")
                    .font(.titleSmall)
                    .foregroundColor(.themeTextLight)
            }
            
            Spacer()
            
            VStack(spacing: 12) {
                Text("\"在虚拟雕版上刻出你的祈福纸马\"")
                    .font(.bodyLarge)
                    .foregroundColor(.themeText)
                    .italic()
                
                Text("—— 建水非遗传承人")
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
            
            Button("开始创作") {
                withAnimation(.easeInOut(duration: 0.5)) {
                    showIntro = false
                }
            }
            .primaryButtonStyle()
            .padding(.bottom, 40)
        }
        .padding()
    }
    
    private var mainContentView: some View {
        VStack(spacing: 0) {
            headerView
            
            stepIndicatorView
            
            ZStack {
                switch viewModel.currentStep {
                case .selectTheme:
                    ThemeSelectionView(viewModel: viewModel)
                case .carving:
                    CarvingCanvasView(viewModel: viewModel)
                case .printing:
                    PrintingResultView(viewModel: viewModel)
                case .listening:
                    StoryListeningView(viewModel: viewModel, isPresented: $isPresented)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            bottomControls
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
            
            Text("建水纸马")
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
    }
    
    private var stepIndicatorView: some View {
        VStack(spacing: 8) {
            HStack(spacing: 0) {
                ForEach(PaperHorseStep.allCases, id: \.self) { step in
                    PaperHorseStepBubble(
                        step: step,
                        isActive: viewModel.currentStep == step,
                        isCompleted: viewModel.currentStep.rawValue > step.rawValue
                    )
                    
                    if step != PaperHorseStep.allCases.last {
                        Rectangle()
                            .fill(viewModel.currentStep.rawValue > step.rawValue ? Color.themePrimary : Color.themeBorder)
                            .frame(height: 2)
                            .frame(maxWidth: .infinity)
                    }
                }
            }
            .padding(.horizontal)
            
            Text(viewModel.currentStep.instruction)
                .font(.bodyMedium)
                .foregroundColor(.themeTextLight)
                .padding(.top, 4)
        }
        .padding(.vertical, 12)
        .background(Color.themeCard)
    }
    
    private var bottomControls: some View {
        HStack {
            if viewModel.currentStep != .selectTheme && viewModel.currentStep != .listening {
                Button("上一步") {
                    viewModel.previousStep()
                }
                .secondaryButtonStyle()
            }
            
            Spacer()
            
            if viewModel.currentStep != .listening {
                Button(viewModel.currentStep == .printing ? "聆听故事" : "下一步") {
                    viewModel.nextStep()
                }
                .primaryButtonStyle()
                .disabled(!viewModel.canProceed)
                .opacity(viewModel.canProceed ? 1 : 0.5)
            }
        }
        .padding()
        .background(Color.themeCard)
    }
}

struct PaperHorseStepBubble: View {
    let step: PaperHorseStep
    let isActive: Bool
    let isCompleted: Bool
    
    var body: some View {
        VStack(spacing: 4) {
            ZStack {
                Circle()
                    .fill(isCompleted ? Color.themePrimary : (isActive ? Color.themeSecondary : Color.themeBorder))
                    .frame(width: 32, height: 32)
                
                if isCompleted {
                    Image(systemName: "checkmark")
                        .font(.caption)
                        .foregroundColor(.white)
                } else {
                    Text("\(step.rawValue + 1)")
                        .font(.bodySmall)
                        .foregroundColor(isActive ? .white : .themeTextLight)
                }
            }
            
            Text(step.title)
                .font(.caption)
                .foregroundColor(isActive ? .themePrimary : .themeTextLight)
        }
    }
}

#Preview {
    PaperHorsePrintView(isPresented: .constant(true))
        .environmentObject(AudioService())
}
