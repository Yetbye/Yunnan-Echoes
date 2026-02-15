import SwiftUI

struct UmbrellaPattern: Identifiable, Codable, Hashable {
    let id: UUID
    let name: String
    let englishName: String
    let meaning: String
    let symbolName: String
    let color: String
    
    init(
        id: UUID = UUID(),
        name: String,
        englishName: String,
        meaning: String,
        symbolName: String,
        color: String
    ) {
        self.id = id
        self.name = name
        self.englishName = englishName
        self.meaning = meaning
        self.symbolName = symbolName
        self.color = color
    }
    
    static let samplePatterns: [UmbrellaPattern] = [
        UmbrellaPattern(
            name: "蝴蝶",
            englishName: "Butterfly",
            meaning: "爱情与自由",
            symbolName: "butterfly",
            color: "patternPink"
        ),
        UmbrellaPattern(
            name: "山茶花",
            englishName: "Camellia",
            meaning: "坚韧与高洁",
            symbolName: "camellia",
            color: "patternRed"
        ),
        UmbrellaPattern(
            name: "云龙",
            englishName: "Cloud Dragon",
            meaning: "护佑与祥瑞",
            symbolName: "dragon",
            color: "patternGold"
        ),
        UmbrellaPattern(
            name: "梅花",
            englishName: "Plum Blossom",
            meaning: "傲骨与希望",
            symbolName: "plum",
            color: "patternPink"
        ),
        UmbrellaPattern(
            name: "鱼戏莲",
            englishName: "Fish & Lotus",
            meaning: "富足与和谐",
            symbolName: "fishLotus",
            color: "patternBlue"
        )
    ]
}

struct BambooStick: Identifiable {
    let id: UUID
    let curvature: Double
    let length: Double
    let thickness: Double
    let isSelected: Bool
    
    init(
        id: UUID = UUID(),
        curvature: Double,
        length: Double = 80,
        thickness: Double = 3,
        isSelected: Bool = false
    ) {
        self.id = id
        self.curvature = curvature
        self.length = length
        self.thickness = thickness
        self.isSelected = isSelected
    }
    
    static let sampleSticks: [BambooStick] = [
        BambooStick(curvature: 0.2),
        BambooStick(curvature: 0.35),
        BambooStick(curvature: 0.5),
        BambooStick(curvature: 0.65),
        BambooStick(curvature: 0.8)
    ]
}

enum UmbrellaStep: Int, CaseIterable {
    case selectBamboo = 0
    case pastePaper = 1
    case drawPattern = 2
    case applyOil = 3
    case complete = 4
    
    var title: String {
        switch self {
        case .selectBamboo: return "选竹制骨"
        case .pastePaper: return "糊宣纸"
        case .drawPattern: return "手绘纹样"
        case .applyOil: return "上桐油"
        case .complete: return "完成"
        }
    }
    
    var instruction: String {
        switch self {
        case .selectBamboo:
            return "滑动选择竹条，找到适合的弧度"
        case .pastePaper:
            return "用手指在伞骨上刷胶，覆盖宣纸"
        case .drawPattern:
            return "拖拽纹样到伞面，双指缩放旋转"
        case .applyOil:
            return "倾斜设备，让桐油从顶部流淌"
        case .complete:
            return "你的油纸伞已完成"
        }
    }
    
    var duration: TimeInterval {
        switch self {
        case .selectBamboo: return 20
        case .pastePaper: return 20
        case .drawPattern: return 20
        case .applyOil: return 10
        case .complete: return 5
        }
    }
}
