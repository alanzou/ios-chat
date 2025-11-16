//
//  ConversationListViewModel.swift
//  ChatApp
//
//  ViewModel for conversation list
//

import Foundation
import SwiftUI

class ConversationListViewModel: ObservableObject {
    @Published var conversations: [Conversation] = []
    @Published var isLoading = false
    @Published var error: String?
    
    private let supabaseService = SupabaseService.shared
    
    init() {
        loadConversations()
    }
    
    func loadConversations() {
        isLoading = true
        
        Task {
            do {
                let loadedConversations = try await supabaseService.getConversations()
                await MainActor.run {
                    self.conversations = loadedConversations
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.error = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
    
    func createConversation(title: String = "New Conversation") {
        isLoading = true
        
        Task {
            do {
                let newConversation = try await supabaseService.createConversation(title: title)
                await MainActor.run {
                    self.conversations.insert(newConversation, at: 0)
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.error = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
    
    func deleteConversation(_ conversation: Conversation) {
        Task {
            do {
                try await supabaseService.deleteConversation(id: conversation.id)
                await MainActor.run {
                    self.conversations.removeAll { $0.id == conversation.id }
                }
            } catch {
                await MainActor.run {
                    self.error = error.localizedDescription
                }
            }
        }
    }
}