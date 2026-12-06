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
        IconGroup(name: String(localized: "Shopping"), icons: [
            "cart", "bag", "basket", "handbag", "storefront", "tag", "giftcard", "gift",
            "creditcard", "shippingbox", "percent", "barcode", "tshirt", "shoe", "eyeglasses",
            "laptopcomputer", "iphone", "headphones", "tv", "gamecontroller", "printer", "camera"
        ]),
        IconGroup(name: String(localized: "Food & drink"), icons: [
            "cup.and.saucer", "mug", "cup.and.heat.waves", "waterbottle", "wineglass",
            "takeoutbag.and.cup.and.straw", "fork.knife", "birthday.cake", "carrot", "fish",
            "frying.pan", "popcorn", "oven", "cooktop", "microwave", "refrigerator",
            "flame", "leaf", "snowflake", "drop"
        ]),
        IconGroup(name: String(localized: "Health & beauty"), icons: [
            "cross.case", "cross", "staroflife", "pills", "syringe", "bandage", "stethoscope",
            "medical.thermometer", "facemask", "allergens", "heart", "brain.head.profile", "lungs",
            "ear", "eye", "comb", "scissors", "sparkles", "drop", "leaf", "bathtub", "shower",
            "eyeglasses", "sun.max", "moon.zzz"
        ]),
        IconGroup(name: String(localized: "Sport"), icons: [
            "dumbbell", "figure.strengthtraining.traditional", "figure.run", "figure.walk",
            "figure.hiking", "figure.yoga", "figure.pilates", "figure.pool.swim", "figure.outdoor.cycle",
            "figure.climbing", "figure.boxing", "figure.martial.arts", "figure.dance", "figure.golf",
            "figure.skiing.downhill", "bicycle", "skateboard", "skis", "snowboard", "sailboat",
            "tennis.racket", "tennisball", "soccerball", "basketball", "football", "baseball",
            "volleyball", "sportscourt", "stopwatch", "trophy", "medal", "flag.checkered"
        ]),
        IconGroup(name: String(localized: "Travel"), icons: [
            "airplane", "airplane.departure", "train.side.front.car", "tram", "tram.fill.tunnel",
            "cablecar", "bus", "bus.doubledecker", "ferry", "car", "car.side", "scooter",
            "steeringwheel", "fuelpump", "bolt.car", "ev.charger", "parkingsign", "road.lanes",
            "suitcase", "suitcase.rolling", "bed.double", "key", "map", "mappin.and.ellipse",
            "globe.europe.africa", "building.columns", "tent", "mountain.2", "beach.umbrella", "sunset"
        ]),
        IconGroup(name: String(localized: "Entertainment"), icons: [
            "ticket", "film", "film.stack", "video", "popcorn", "theatermasks", "theatermask.and.paintbrush",
            "music.note", "music.mic", "guitars", "pianokeys", "headphones", "gamecontroller", "dice",
            "puzzlepiece", "book", "books.vertical", "magazine", "newspaper", "paintpalette",
            "camera", "camera.aperture", "party.popper", "balloon", "crown", "sparkles"
        ]),
        IconGroup(name: String(localized: "Kids & family"), icons: [
            "figure.2.and.child.holdinghands", "teddybear", "balloon", "balloon.2", "party.popper",
            "birthday.cake", "gift", "puzzlepiece", "gamecontroller", "book", "paintpalette",
            "graduationcap", "backpack", "pencil", "scissors", "star"
        ]),
        IconGroup(name: String(localized: "Pets & home"), icons: [
            "house", "sofa", "chair", "bed.double", "lamp.desk", "lamp.floor", "lightbulb",
            "fanblades", "air.conditioner.horizontal", "washer", "dryer", "dishwasher", "bathtub",
            "hammer", "wrench.and.screwdriver", "screwdriver", "paintbrush", "paintbrush.pointed", "ruler",
            "key", "lock", "trash", "arrow.3.trianglepath",
            "pawprint", "dog", "cat", "bird", "fish", "hare", "tortoise", "lizard", "ladybug", "ant"
        ]),
        IconGroup(name: String(localized: "Nature"), icons: [
            "leaf", "tree", "mountain.2", "sun.max", "moon", "cloud", "cloud.rain", "snowflake",
            "drop", "flame", "bolt", "wind", "tent", "beach.umbrella", "sparkles", "globe.europe.africa"
        ]),
        IconGroup(name: String(localized: "Work & money"), icons: [
            "briefcase", "building", "building.2", "building.columns", "banknote", "creditcard",
            "eurosign.circle", "dollarsign.circle", "percent", "chart.bar", "doc.text", "folder",
            "paperclip", "printer", "laptopcomputer", "phone", "envelope", "calendar", "clock",
            "bell", "wifi", "person", "person.2", "graduationcap", "globe", "star", "flag", "heart"
        ])
    ]
}
