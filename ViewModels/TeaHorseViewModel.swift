import SwiftUI

class TeaHorseViewModel: ObservableObject {
    @Published var selectedNode: TeaHorseNode?
    @Published var visitedNodes: Set<UUID> = []
    @Published var showEasterEgg: Bool = false
    @Published var easterEggTapCount: Int = 0
    
    private let easterEggNodeID = TeaHorseNode.sampleNodes.first { $0.isHidden }?.id
    
    func selectNode(_ node: TeaHorseNode) {
        selectedNode = node
    }
    
    func markAsVisited(_ node: TeaHorseNode) {
        visitedNodes.insert(node.id)
    }
    
    func handleAilaoTap() {
        easterEggTapCount += 1
        
        if easterEggTapCount >= 3 {
            showEasterEgg = true
            easterEggTapCount = 0
        }
    }
    
    func resetEasterEgg() {
        showEasterEgg = false
    }
    
    var hasVisitedAll: Bool {
        TeaHorseNode.sampleNodes.filter { !$0.isHidden }.allSatisfy { visitedNodes.contains($0.id) }
    }
    
    var visitedCount: Int {
        visitedNodes.count
    }
    
    var totalNodes: Int {
        TeaHorseNode.sampleNodes.filter { !$0.isHidden }.count
    }
}
