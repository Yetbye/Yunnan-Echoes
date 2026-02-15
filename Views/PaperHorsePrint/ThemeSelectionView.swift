import SwiftUI

struct ThemeSelectionView: View {
    @ObservedObject var viewModel: PaperHorseViewModel
    @EnvironmentObject var audioService: AudioService
    
    private let themes = PaperHorseTheme.sampleThemes
    
    var body: some View {
        VStack(spacing: 24) {
            Text("选择主题")
                .font(.titleMedium)
                .foregroundColor(.themePrimary)
            
            Text("选择你想创作的纸马主题")
                .font(.bodyMedium)
                .foregroundColor(.themeTextLight)
            
            Spacer()
            
            VStack(spacing: 16) {
                ForEach(themes) { theme in
                    ThemeCard(
                        theme: theme,
                        isSelected: viewModel.selectedTheme?.id == theme.id
                    ) {
                        withAnimation(.springBounce) {
                            viewModel.selectTheme(theme)
                        }
                        audioService.playAudio(named: theme.audioFile)
                    }
                }
            }
            .padding(.horizontal)
            
            Spacer()
        }
    }
}

struct ThemeCard: View {
    let theme: PaperHorseTheme
    let isSelected: Bool
    let action: () -> Void
    
    @State private var showYiPhrase = false
    
    var body: some View {
        Button {
            action()
        } label: {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(isSelected ? Color.themePrimary : Color.themeBorder)
                        .frame(width: 60, height: 60)
                    
                    themeIcon
                        .font(.titleMedium)
                        .foregroundColor(isSelected ? .white : .themeText)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(theme.name)
                            .font(.bodyLarge)
                            .foregroundColor(.themeText)
                        
                        Text(theme.englishName)
                            .font(.bodySmall)
                            .foregroundColor(.themeTextLight)
                    }
                    
                    Text(theme.meaning)
                        .font(.bodyMedium)
                        .foregroundColor(.themeTextLight)
                    
                    if isSelected {
                        HStack(spacing: 4) {
                            Text(theme.yiPhrase)
                                .font(.bodySmall)
                                .foregroundColor(.themePrimary)
                            
                            Text("(\(theme.yiPronunciation))")
                                .font(.caption)
                                .foregroundColor(.themeTextLight)
                        }
                        .transition(.opacity)
                    }
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.titleMedium)
                        .foregroundColor(.themePrimary)
                        .transition(.scale)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.themeCard)
                    .shadow(color: isSelected ? Color.themePrimary.opacity(0.2) : Color.clear, radius: 8)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color.themePrimary : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    @ViewBuilder
    private var themeIcon: some View {
        switch theme.name {
        case "祈福":
            Image(systemName: "hands.sparkles.fill")
        case "驱邪":
            Image(systemName: "shield.fill")
        case "庆丰":
            Image(systemName: "leaf.fill")
        default:
            Image(systemName: "star.fill")
        }
    }
}

#Preview {
    ThemeSelectionView(viewModel: PaperHorseViewModel())
        .environmentObject(AudioService())
}
