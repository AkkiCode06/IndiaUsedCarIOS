//
//  Item.swift
//  IndiaUsedCarIOS
//
//  Created by Akshat Barjatya on 20/06/2026.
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
