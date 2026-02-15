import SwiftUI

struct PaperHorseTheme: Identifiable, Codable {
    let id: UUID
    let name: String
    let englishName: String
    let yiPhrase: String
    let yiPronunciation: String
    let meaning: String
    let description: String
    let defaultPattern: String
    let audioFile: String
    
    init(
        id: UUID = UUID(),
        name: String,
        englishName: String,
        yiPhrase: String,
        yiPronunciation: String,
        meaning: String,
        description: String,
        defaultPattern: String,
        audioFile: String
    ) {
        self.id = id
        self.name = name
        self.englishName = englishName
        self.yiPhrase = yiPhrase
        self.yiPronunciation = yiPronunciation
        self.meaning = meaning
        self.description = description
        self.defaultPattern = defaultPattern
        self.audioFile = audioFile
    }
    
    static let sampleThemes: [PaperHorseTheme] = [
        PaperHorseTheme(
            name: "祈福",
            englishName: "Blessing",
            yiPhrase: "阿普保佑",
            yiPronunciation: "A-pu bao-you",
            meaning: "祈求祖先庇佑，风调雨顺",
            description: "用于祈求家人平安、五谷丰登",
            defaultPattern: "blessing",
            audioFile: "blessing_story.opus"
        ),
        PaperHorseTheme(
            name: "驱邪",
            englishName: "Warding Evil",
            yiPhrase: "尼木苏",
            yiPronunciation: "Ni-mu-su",
            meaning: "驱除邪祟，保佑平安",
            description: "用于驱除病痛和厄运",
            defaultPattern: "warding",
            audioFile: "warding_story.opus"
        ),
        PaperHorseTheme(
            name: "庆丰",
            englishName: "Harvest",
            yiPhrase: "兹莫格尼",
            yiPronunciation: "Zi-mo-ge-ni",
            meaning: "庆祝丰收，感恩大地",
            description: "用于庆祝丰收和感谢自然",
            defaultPattern: "harvest",
            audioFile: "harvest_story.opus"
        )
    ]
}

enum PaperHorseStep: Int, CaseIterable {
    case selectTheme = 0
    case carving = 1
    case printing = 2
    case listening = 3
    
    var title: String {
        switch self {
        case .selectTheme: return "选择主题"
        case .carving: return "雕刻"
        case .printing: return "印刷"
        case .listening: return "聆听"
        }
    }
    
    var instruction: String {
        switch self {
        case .selectTheme:
            return "选择你想创作的纸马主题"
        case .carving:
            return "用手指在木板上刻出你的图案"
        case .printing:
            return "点击刷墨，生成你的纸马"
        case .listening:
            return "点击纸马，聆听它的故事"
        }
    }
}

struct CarvingPath: Identifiable {
    let id: UUID
    var points: [CGPoint]
    var lineWidth: CGFloat
    
    init(id: UUID = UUID(), points: [CGPoint] = [], lineWidth: CGFloat = 3) {
        self.id = id
        self.points = points
        self.lineWidth = lineWidth
    }
}
