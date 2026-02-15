import SwiftUI

struct TeaHorseNode: Identifiable, Codable {
    let id: UUID
    let name: String
    let englishName: String
    let year: Int
    let altitude: Int
    let description: String
    let proverb: String
    let proverbEnglish: String
    let audioFile: String
    let imageFile: String
    let isHidden: Bool
    
    init(
        id: UUID = UUID(),
        name: String,
        englishName: String,
        year: Int,
        altitude: Int,
        description: String,
        proverb: String,
        proverbEnglish: String,
        audioFile: String,
        imageFile: String,
        isHidden: Bool = false
    ) {
        self.id = id
        self.name = name
        self.englishName = englishName
        self.year = year
        self.altitude = altitude
        self.description = description
        self.proverb = proverb
        self.proverbEnglish = proverbEnglish
        self.audioFile = audioFile
        self.imageFile = imageFile
        self.isHidden = isHidden
    }
    
    static let sampleNodes: [TeaHorseNode] = [
        TeaHorseNode(
            name: "普洱",
            englishName: "Pu'er",
            year: 1700,
            altitude: 1300,
            description: "茶马古道的起点，普洱茶的故乡",
            proverb: "茶是山的血脉，马是路的灵魂",
            proverbEnglish: "Tea is the blood of mountains, horses are the soul of roads",
            audioFile: "puer_ambient.opus",
            imageFile: "puer_old_photo"
        ),
        TeaHorseNode(
            name: "沙溪寺登街",
            englishName: "Shaxi Sideng",
            year: 1750,
            altitude: 2100,
            description: "马帮集市，茶马古道上唯一幸存的古集市",
            proverb: "马锅头不怕路远，只怕心冷",
            proverbEnglish: "Caravan leaders fear not the long road, but a cold heart",
            audioFile: "shaxi_ambient.opus",
            imageFile: "shaxi_old_photo"
        ),
        TeaHorseNode(
            name: "奔子栏",
            englishName: "Benzilan",
            year: 1800,
            altitude: 2000,
            description: "金沙江渡口，茶马古道的重要驿站",
            proverb: "渡江如渡命，一绳系生死",
            proverbEnglish: "Crossing the river is like crossing fate, one rope binds life and death",
            audioFile: "benzilan_ambient.opus",
            imageFile: "benzilan_old_photo"
        ),
        TeaHorseNode(
            name: "德钦",
            englishName: "Deqin",
            year: 1850,
            altitude: 3400,
            description: "雪域驿站，梅里雪山脚下的藏区门户",
            proverb: "雪山不说话，但它记得每一个过客",
            proverbEnglish: "The snow mountain speaks not, but remembers every traveler",
            audioFile: "deqin_ambient.opus",
            imageFile: "deqin_old_photo"
        ),
        TeaHorseNode(
            name: "拉萨",
            englishName: "Lhasa",
            year: 1950,
            altitude: 3650,
            description: "茶马古道的终点，圣城拉萨",
            proverb: "茶到拉萨，心到彼岸",
            proverbEnglish: "When tea reaches Lhasa, the heart reaches the other shore",
            audioFile: "lhasa_ambient.opus",
            imageFile: "lhasa_old_photo"
        ),
        TeaHorseNode(
            name: "哀牢山",
            englishName: "Ailao Mountains",
            year: 1900,
            altitude: 2500,
            description: "隐藏的支线，哈尼族迁徙古歌的故乡",
            proverb: "梯田是山的眼泪，歌声是人的记忆",
            proverbEnglish: "Terraces are the mountain's tears, songs are the people's memory",
            audioFile: "ailao_ambient.opus",
            imageFile: "ailao_old_photo",
            isHidden: true
        )
    ]
}

struct TimelineMarker: Identifiable {
    let id: UUID
    let year: Int
    let position: CGFloat
    
    init(id: UUID = UUID(), year: Int, position: CGFloat) {
        self.id = id
        self.year = year
        self.position = position
    }
    
    static let markers: [TimelineMarker] = [
        TimelineMarker(year: 1700, position: 0),
        TimelineMarker(year: 1750, position: 0.17),
        TimelineMarker(year: 1800, position: 0.33),
        TimelineMarker(year: 1850, position: 0.5),
        TimelineMarker(year: 1900, position: 0.67),
        TimelineMarker(year: 1950, position: 0.83)
    ]
}
