//
//  Achievement.swift
//  WordTAjikPuzzle
//
//  Static catalog of badges plus the persistent unlock state. Badge milestones
//  are spaced across the 1000-level catalog so there is always a next goal.
//

import Foundation

struct Achievement: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let detail: String
    let iconName: String        // SF Symbol
    let goal: Int
    let metric: Metric

    enum Metric: String, Codable {
        case levelsCompleted
        case score
    }
}

extension Achievement {
    /// Built-in achievements, ordered for display.
    static let catalog: [Achievement] = [
        Achievement(id: "first_word",
                    title: "Қадами Аввал",
                    detail: "Калимаи аввалинро ҳал кунед",
                    iconName: "star.fill",
                    goal: 1,
                    metric: .levelsCompleted),
        Achievement(id: "ten_levels",
                    title: "Калимаҷӯ",
                    detail: "10 сатҳро ба анҷом расонед",
                    iconName: "flame.fill",
                    goal: 10,
                    metric: .levelsCompleted),
        Achievement(id: "century",
                    title: "Сад Сатҳ",
                    detail: "100 сатҳро ба анҷом расонед",
                    iconName: "100.square.fill",
                    goal: 100,
                    metric: .levelsCompleted),
        Achievement(id: "two_fifty",
                    title: "Усто",
                    detail: "250 сатҳро ба анҷом расонед",
                    iconName: "bolt.fill",
                    goal: 250,
                    metric: .levelsCompleted),
        Achievement(id: "five_hundred",
                    title: "Соҳибҳунар",
                    detail: "500 сатҳро ба анҷом расонед",
                    iconName: "medal.fill",
                    goal: 500,
                    metric: .levelsCompleted),
        Achievement(id: "seven_fifty",
                    title: "Аллома",
                    detail: "750 сатҳро ба анҷом расонед",
                    iconName: "crown.fill",
                    goal: 750,
                    metric: .levelsCompleted),
        Achievement(id: "thousand",
                    title: "Қаҳрамони Калима",
                    detail: "Ҳамаи 1000 сатҳро ба итмом расонед",
                    iconName: "trophy.fill",
                    goal: 1000,
                    metric: .levelsCompleted),
        Achievement(id: "score_500",
                    title: "Холҷамъкунанда",
                    detail: "Ба 500 хол расед",
                    iconName: "rosette",
                    goal: 500,
                    metric: .score),
        Achievement(id: "score_2500",
                    title: "Холдор",
                    detail: "Ба 2500 хол расед",
                    iconName: "sparkles",
                    goal: 2500,
                    metric: .score)
    ]
}
