//
//  IconGroup.swift
//  Passes
//
//  Created by Martin Ritz on 29.11.2026.
//

import Foundation

struct IconGroup {
    let name: String
    let icons: [String]
}

extension IconGroup {
    static let all: [IconGroup] = [
        IconGroup(name: "Shopping", icons: ["cart", "bag", "basket", "handbag", "storefront",
                                            "tag", "giftcard", "gift", "creditcard", "shippingbox"]),
        IconGroup(name: "Food & drink", icons: ["cup.and.saucer", "mug", "fork.knife", "takeoutbag.and.cup.and.straw",
                                                "wineglass", "birthday.cake", "carrot", "fish", "frying.pan", "popcorn"]),
        IconGroup(name: "Health & beauty", icons: ["cross.case", "pills", "bandage", "stethoscope", "heart",
                                                   "comb", "scissors", "drop", "leaf", "eyeglasses"]),
        IconGroup(name: "Sport", icons: ["dumbbell", "figure.run", "figure.yoga", "figure.pool.swim",
                                         "bicycle", "tennis.racket", "soccerball", "basketball"]),
        IconGroup(name: "Travel", icons: ["airplane", "train.side.front.car", "tram", "bus", "ferry", "car",
                                          "fuelpump", "bolt.car", "parkingsign", "suitcase", "bed.double", "map"]),
        IconGroup(name: "Entertainment", icons: ["ticket", "film", "theatermasks", "music.note", "gamecontroller",
                                                 "book", "books.vertical", "paintpalette", "camera"]),
        IconGroup(name: "Home & pets", icons: ["house", "sofa", "lightbulb", "hammer", "wrench.and.screwdriver",
                                               "washer", "tshirt", "shoe", "pawprint"]),
        IconGroup(name: "Other", icons: ["star", "building.2", "briefcase", "graduationcap",
                                         "banknote", "phone", "envelope", "globe"])
    ]
}
