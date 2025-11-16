//
//  Models.swift
//  ChatApp
//
//  Data models for the application
//

import Foundation

struct Conversation: Identifiable, Codable {
    let id: UUID
    let user_id: UUID
    var title: String
    let created_at: Date
    let updated_at: Date
    var messages_count: Int?
    
    enum CodingKeys: String, CodingKey {
        case id, user_id, title, created_at, updated_at, messages_count
    }
}

struct Message: Identifiable, Codable {
    let id: UUID
    let conversation_id: UUID
    let role: String // "user", "assistant", "system"
    let content: String
    let created_at: Date
    
    enum CodingKeys: String, CodingKey {
        case id, conversation_id, role, content, created_at
    }
    
    var isUser: Bool {
        return role == "user"
    }
    
    var isAssistant: Bool {
        return role == "assistant"
    }
}

struct UsageStats: Codable {
    let daily: UsagePeriod
    let weekly: UsagePeriod
    let monthly: UsagePeriod
    
    struct UsagePeriod: Codable {
        let used: Int
        let limit: Int
        let percentage: Int
        let data: [UsageRecord]
    }
    
    struct UsageRecord: Codable {
        let tokens_used: Int
        let model: String
        let created_at: Date
    }
}

struct User: Codable {
    let id: UUID
    let email: String?
    let created_at: Date
}