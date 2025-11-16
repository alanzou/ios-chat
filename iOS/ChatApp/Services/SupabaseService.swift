//
//  SupabaseService.swift
//  ChatApp
//
//  Service for handling Supabase API interactions
//

import Foundation
import Supabase

class SupabaseService {
    static let shared = SupabaseService()
    
    private let client: SupabaseClient
    
    private init() {
        let supabaseURL = URL(string: ProcessInfo.processInfo.environment["SUPABASE_URL"] ?? "")!
        let supabaseKey = ProcessInfo.processInfo.environment["SUPABASE_ANON_KEY"] ?? ""
        
        self.client = SupabaseClient(
            supabaseURL: supabaseURL,
            supabaseKey: supabaseKey
        )
    }
    
    // MARK: - Authentication
    
    func signIn(email: String, password: String) async throws {
        try await client.auth.signIn(email: email, password: password)
    }
    
    func signUp(email: String, password: String) async throws {
        try await client.auth.signUp(email: email, password: password)
    }
    
    func signOut() async throws {
        try await client.auth.signOut()
    }
    
    func getCurrentUser() async throws -> User? {
        let session = try await client.auth.session
        guard let user = session?.user else { return nil }
        
        return User(
            id: UUID(uuidString: user.id.uuidString) ?? UUID(),
            email: user.email,
            created_at: user.createdAt ?? Date()
        )
    }
    
    // MARK: - Conversations
    
    func getConversations() async throws -> [Conversation] {
        let response: [Conversation] = try await client
            .from("conversations")
            .select("*, messages(count)")
            .order("updated_at", ascending: false)
            .execute()
            .value
        
        return response
    }
    
    func createConversation(title: String) async throws -> Conversation {
        let response: Conversation = try await client
            .from("conversations")
            .insert(["title": title])
            .select()
            .single()
            .execute()
            .value
        
        return response
    }
    
    func deleteConversation(id: UUID) async throws {
        try await client
            .from("conversations")
            .delete()
            .eq("id", id)
            .execute()
    }
    
    // MARK: - Messages
    
    func getMessages(conversationId: UUID) async throws -> [Message] {
        let response: [Message] = try await client
            .from("messages")
            .select()
            .eq("conversation_id", conversationId)
            .order("created_at", ascending: true)
            .execute()
            .value
        
        return response
    }
    
    func sendMessage(conversationId: UUID, content: String) async throws -> Message {
        let response: Message = try await client
            .from("messages")
            .insert([
                "conversation_id": conversationId,
                "role": "user",
                "content": content
            ])
            .select()
            .single()
            .execute()
            .value
        
        return response
    }
    
    // MARK: - Usage Stats
    
    func getUsageStats() async throws -> UsageStats {
        let response: UsageStats = try await client
            .functions
            .invoke("usage-stats")
            .execute()
            .value
        
        return response
    }
    
    // MARK: - Chat Completion with Streaming
    
    func streamChatCompletion(conversationId: UUID, message: String, model: String = "gpt-3.5-turbo") -> AsyncThrowingStream<String, Error> {
        return AsyncThrowingStream { continuation in
            Task {
                do {
                    let functionResponse = try await client
                        .functions
                        .invoke("chat-completion", 
                               body: [
                                "conversation_id": conversationId,
                                "message": message,
                                "model": model
                               ])
                        .execute()
                    
                    // Handle streaming response
                    if let data = functionResponse.data {
                        let decoder = JSONDecoder()
                        decoder.dateDecodingStrategy = .iso8601
                        
                        // Parse streaming response
                        let content = String(decoding: data, as: UTF8.self)
                        continuation.yield(content)
                    }
                    
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
        }
    }
}