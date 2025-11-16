//
//  ChatViewModel.swift
//  ChatApp
//
//  ViewModel for chat functionality
//

import Foundation
import SwiftUI

class ChatViewModel: ObservableObject {
    @Published var messages: [Message] = []
    @Published var isLoading = false
    @Published var error: String?
    @Published var currentMessage = ""
    
    let conversation: Conversation
    private let supabaseService = SupabaseService.shared
    
    init(conversation: Conversation) {
        self.conversation = conversation
        loadMessages()
    }
    
    func loadMessages() {
        isLoading = true
        
        Task {
            do {
                let loadedMessages = try await supabaseService.getMessages(conversationId: conversation.id)
                await MainActor.run {
                    self.messages = loadedMessages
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
    
    func sendMessage() {
        guard !currentMessage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        let messageContent = currentMessage
        currentMessage = ""
        isLoading = true
        
        Task {
            do {
                // Send user message
                let userMessage = try await supabaseService.sendMessage(
                    conversationId: conversation.id,
                    content: messageContent
                )
                
                await MainActor.run {
                    self.messages.append(userMessage)
                }
                
                // Get AI response with streaming
                let stream = supabaseService.streamChatCompletion(
                    conversationId: conversation.id,
                    message: messageContent
                )
                
                var assistantContent = ""
                
                for try await chunk in stream {
                    assistantContent += chunk
                    // Update UI with streaming content
                    await MainActor.run {
                        if let lastMessage = self.messages.last, lastMessage.isAssistant {
                            // Update existing assistant message
                            self.messages[self.messages.count - 1] = Message(
                                id: lastMessage.id,
                                conversation_id: lastMessage.conversation_id,
                                role: lastMessage.role,
                                content: assistantContent,
                                created_at: lastMessage.created_at
                            )
                        } else {
                            // Create new assistant message
                            let assistantMessage = Message(
                                id: UUID(),
                                conversation_id: conversation.id,
                                role: "assistant",
                                content: assistantContent,
                                created_at: Date()
                            )
                            self.messages.append(assistantMessage)
                        }
                    }
                }
                
                await MainActor.run {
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
    
    func regenerateLastMessage() {
        guard let lastMessage = messages.last, lastMessage.isUser else { return }
        
        // Remove assistant response and regenerate
        messages.removeLast()
        currentMessage = lastMessage.content
        sendMessage()
    }
}