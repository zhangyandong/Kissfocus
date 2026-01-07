//
//  Item.swift
//  Kissfocus
//
//  Created by TigerSecurity on 2026/1/7.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
