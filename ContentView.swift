import SwiftUI

struct ContentView: View {
    @State private var selectedModule: AppModule? = nil
    @State private var showMainMap = true
    
    var body: some View {
        ZStack {
            Color.themeBackground
                .ignoresSafeArea()
            
            if showMainMap {
                MainMapView(selectedModule: $selectedModule, showMainMap: $showMainMap)
            } else {
                moduleView
            }
        }
        .animation(.easeInOut(duration: 0.5), value: showMainMap)
        .animation(.easeInOut(duration: 0.5), value: selectedModule)
    }
    
    @ViewBuilder
    private var moduleView: some View {
        switch selectedModule {
        case .umbrellaWorkshop:
            UmbrellaWorkshopView(isPresented: $showMainMap)
        case .paperHorsePrint:
            PaperHorsePrintView(isPresented: $showMainMap)
        case .teaHorseScroll:
            TeaHorseScrollView(isPresented: $showMainMap)
        case .none:
            EmptyView()
        }
    }
}

enum AppModule: String, CaseIterable, Identifiable {
    case umbrellaWorkshop = "丽江/鹤庆"
    case paperHorsePrint = "建水"
    case teaHorseScroll = "茶马古道"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .umbrellaWorkshop:
            return "鹤庆油纸伞工坊"
        case .paperHorsePrint:
            return "建水纸马印梦"
        case .teaHorseScroll:
            return "茶马古道时光卷轴"
        }
    }
    
    var subtitle: String {
        switch self {
        case .umbrellaWorkshop:
            return "白族匠心模拟器"
        case .paperHorsePrint:
            return "彝族祈福版画创作"
        case .teaHorseScroll:
            return "马帮记忆地图"
        }
    }
    
    var coordinate: (x: CGFloat, y: CGFloat) {
        switch self {
        case .umbrellaWorkshop:
            return (0.35, 0.45)
        case .paperHorsePrint:
            return (0.25, 0.55)
        case .teaHorseScroll:
            return (0.6, 0.35)
        }
    }
}
