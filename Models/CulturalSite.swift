import SwiftUI

struct CulturalSite: Identifiable, Codable {
    let id: UUID
    let name: String
    let englishName: String
    let region: String
    let description: String
    let latitude: Double
    let longitude: Double
    let culturalElements: [CulturalElement]
    
    init(
        id: UUID = UUID(),
        name: String,
        englishName: String,
        region: String,
        description: String,
        latitude: Double,
        longitude: Double,
        culturalElements: [CulturalElement]
    ) {
        self.id = id
        self.name = name
        self.englishName = englishName
        self.region = region
        self.description = description
        self.latitude = latitude
        self.longitude = longitude
        self.culturalElements = culturalElements
    }
}

struct CulturalElement: Identifiable, Codable {
    let id: UUID
    let name: String
    let type: ElementType
    let description: String
    
    init(id: UUID = UUID(), name: String, type: ElementType, description: String) {
        self.id = id
        self.name = name
        self.type = type
        self.description = description
    }
}

enum ElementType: String, Codable {
    case craft = "工艺"
    case festival = "节庆"
    case history = "历史"
    case music = "音乐"
    case architecture = "建筑"
}

extension CulturalSite {
    static let sampleSites: [CulturalSite] = [
        CulturalSite(
            name: "大理",
            englishName: "Dali",
            region: "滇西",
            description: "白族文化的摇篮，扎染与三道茶的故乡",
            latitude: 25.6870,
            longitude: 100.2250,
            culturalElements: [
                CulturalElement(name: "扎染", type: .craft, description: "白族传统印染工艺"),
                CulturalElement(name: "三道茶", type: .craft, description: "一苦二甜三回味"),
                CulturalElement(name: "南诏史", type: .history, description: "南诏古国的历史遗迹")
            ]
        ),
        CulturalSite(
            name: "哀牢山",
            englishName: "Ailao Mountains",
            region: "滇中",
            description: "哈尼梯田的故乡，彝族火把节的发源地",
            latitude: 24.0833,
            longitude: 101.0000,
            culturalElements: [
                CulturalElement(name: "哈尼梯田", type: .architecture, description: "千年农耕智慧"),
                CulturalElement(name: "火把节", type: .festival, description: "彝族最盛大的节日"),
                CulturalElement(name: "迁徙古歌", type: .music, description: "民族迁徙史诗")
            ]
        ),
        CulturalSite(
            name: "建水",
            englishName: "Jianshui",
            region: "滇南",
            description: "纸马版画的传承地，古建筑博物馆",
            latitude: 23.6333,
            longitude: 102.7833,
            culturalElements: [
                CulturalElement(name: "纸马版画", type: .craft, description: "彝族祈福木刻艺术"),
                CulturalElement(name: "文庙", type: .architecture, description: "云南最大的孔庙"),
                CulturalElement(name: "紫陶", type: .craft, description: "中国四大名陶之一")
            ]
        ),
        CulturalSite(
            name: "鹤庆",
            englishName: "Heqing",
            region: "滇西",
            description: "白族油纸伞的故乡，银器工艺之乡",
            latitude: 26.5597,
            longitude: 100.1761,
            culturalElements: [
                CulturalElement(name: "油纸伞", type: .craft, description: "72道工序的匠心传承"),
                CulturalElement(name: "银器", type: .craft, description: "千年银饰锻造技艺")
            ]
        )
    ]
}
