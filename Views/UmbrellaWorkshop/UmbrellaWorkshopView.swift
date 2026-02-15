import SwiftUI

struct UmbrellaWorkshopView: View {
    @Binding var isPresented: Bool
    @EnvironmentObject var audioService: AudioService
    @StateObject private var viewModel = UmbrellaViewModel()
    @StateObject private var motionService = MotionService()
    
    @State private var showIntro = true
    @State private var introOpacity = 1.0
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.themeBackground
                    .ignoresSafeArea()
                
                if showIntro {
                    introView
                        .transition(.opacity)
                } else {
                    mainContentView(geometry: geometry)
                }
            }
        }
        .onAppear {
            audioService.playAudio(named: "ambience_heqing", loop: true)
        }
        .onDisappear {
            audioService.stopAudio()
        }
    }
    
    private var introView: some View {
        VStack(spacing: 24) {
            Spacer()
            
            VStack(spacing: 16) {
                Text("鹤庆油纸伞工坊")
                    .font(.titleLarge)
                    .foregroundColor(.themePrimary)
                
                Text("白族匠心模拟器")
                    .font(.titleSmall)
                    .foregroundColor(.themeTextLight)
            }
            
            Spacer()
            
            VStack(spacing: 12) {
                Text("\"孩子，来试试做一把伞吧。\"")
                    .font(.bodyLarge)
                    .foregroundColor(.themeText)
                    .italic()
                
                Text("—— 白族老匠人")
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
            
            Button("开始制作") {
                withAnimation(.easeInOut(duration: 0.5)) {
                    showIntro = false
                }
            }
            .primaryButtonStyle()
            .padding(.bottom, 40)
        }
        .padding()
    }
    
    private func mainContentView(geometry: GeometryProxy) -> some View {
        VStack(spacing: 0) {
            headerView
            
            stepIndicatorView
            
            ZStack {
                switch viewModel.currentStep {
                case .selectBamboo:
                    BambooSelectionView(viewModel: viewModel)
                case .pastePaper:
                    PaperPastingView(viewModel: viewModel)
                case .drawPattern:
                    PatternDrawingView(viewModel: viewModel)
                case .applyOil:
                    OilCoatingView(viewModel: viewModel, motionService: motionService)
                case .complete:
                    CompletionView(viewModel: viewModel, isPresented: $isPresented)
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
            
            Text("鹤庆油纸伞")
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
                ForEach(UmbrellaStep.allCases, id: \.self) { step in
                    StepBubble(
                        step: step,
                        isActive: viewModel.currentStep == step,
                        isCompleted: viewModel.currentStep.rawValue > step.rawValue
                    )
                    
                    if step != UmbrellaStep.allCases.last {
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
            if viewModel.currentStep != .selectBamboo && viewModel.currentStep != .complete {
                Button("上一步") {
                    viewModel.previousStep()
                }
                .secondaryButtonStyle()
            }
            
            Spacer()
            
            if viewModel.currentStep != .complete {
                Button(viewModel.currentStep == .applyOil ? "完成" : "下一步") {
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

struct StepBubble: View {
    let step: UmbrellaStep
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
    UmbrellaWorkshopView(isPresented: .constant(true))
        .environmentObject(AudioService())
}
