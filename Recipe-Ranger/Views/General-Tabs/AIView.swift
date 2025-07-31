//
//  RecipesView.swift
//  Recipe-Ranger
//
//  Created by Matthew Woodruff on 6/10/25.
//

import SwiftUI
import FoundationModels
import Combine

/// A chat interface that uses Apple’s on‑device language model to discuss and
/// edit cooking recipes. If the model isn’t available on the current device,
/// a friendly error message is shown.
@available(iOS 26.0, *)
struct AIView: View {
    // Represents a single chat message.
    private struct ChatMessage: Identifiable {
        enum Role { case user, assistant, system }
        let id = UUID()
        let role: Role
        let content: String
    }

    // MARK: State
    @State private var messages: [ChatMessage] = []
    @State private var inputText: String = ""
    @State private var session: LanguageModelSession?
    @State private var modelAvailability: SystemLanguageModel.Availability = .unavailable(.deviceNotEligible)
    @State private var currentStreamingContent: String = ""
    @State private var errorMessage: String?
    @State private var keyboardHeight: CGFloat = 0
    @State private var showResetConfirmation: Bool = false
    @FocusState private var isTextFieldFocused: Bool

    var body: some View {
        ZStack {
            // Background image
            Image("LandingBackground")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            VStack(spacing: 8) {
                Text("Recipe Ranger Chat")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Color(UIColor.label))
                    .padding(.top, 65)
                    .padding(.bottom, 4)


                if let error = errorMessage {
                    // Show why the model isn’t available
                    Text(error)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding()
                } else {
                    // Conversation
                    ZStack(alignment: .bottomTrailing) {
                        ScrollViewReader { proxy in
                            ScrollView {
                            LazyVStack(alignment: .leading, spacing: 12) {
                                ForEach(messages) { message in
                                    messageBubble(for: message)
                                        .id(message.id)
                                }
                                if !currentStreamingContent.isEmpty {
                                    messageBubble(for: ChatMessage(role: .assistant,
                                                                   content: currentStreamingContent))
                                        .id("streaming")
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 60)
                            .padding(.bottom, 20)
                        }
                        .background(
                            Color.black.opacity(0.1)
                                .cornerRadius(16)
                                .padding(.horizontal, 8)
                        )
                        .simultaneousGesture(
                            TapGesture().onEnded {
                                if isTextFieldFocused {
                                    isTextFieldFocused = false
                                }
                            }
                        )
                        .onChange(of: messages.count) { _ in
                            // Scroll to bottom on new messages
                            if let lastID = messages.last?.id {
                                withAnimation {
                                    proxy.scrollTo(lastID, anchor: .bottom)
                                }
                            }
                        }
                        .onChange(of: currentStreamingContent) { _ in
                            // Scroll to bottom during streaming to keep new content visible
                            if !currentStreamingContent.isEmpty {
                                withAnimation(.easeOut(duration: 0.3)) {
                                    proxy.scrollTo("streaming", anchor: .bottom)
                                }
                            }
                        }
                        }
                        
                        // Floating reset button
                        if !messages.isEmpty || !currentStreamingContent.isEmpty {
                            Button(action: { showResetConfirmation = true }) {
                                Image(systemName: "arrow.counterclockwise")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.primary)
                                    .padding(12)
                                    .background(.ultraThinMaterial, in: Circle())
                                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                            }
                            .padding(.trailing, 20)
                            .padding(.bottom, 20)
                        }
                    }
                    .frame(maxHeight: .infinity)

                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(.systemBackground))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color(.systemGray4), lineWidth: 1)
                                )
                                .frame(minHeight: 44)
                            
                            TextField("Ask about recipes or editing…", text: $inputText, axis: .vertical)
                                .padding(8)
                                .lineLimit(1...4)
                                .focused($isTextFieldFocused)
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            isTextFieldFocused = true
                        }
                        .frame(minHeight: 44, maxHeight: 75)
                        
                        Button(action: sendMessage) {
                            Image(systemName: "paperplane.fill")
                                .foregroundColor(.white)
                                .font(.system(size: 16, weight: .medium))
                                .padding(16)
                                .background(Color.blue)
                                .clipShape(Circle())
                        }
                        .disabled(inputText.isEmpty || session == nil)
                        .frame(minWidth: 44, minHeight: 44)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, keyboardHeight > 0 ? keyboardHeight - 135 : 100)
                    .animation(.easeInOut(duration: 0.3), value: keyboardHeight)
                }
            }
        }
        .onAppear {
            setupModel()
            setupKeyboardObservers()
        }
        .onDisappear {
            removeKeyboardObservers()
        }
        .alert("Reset Chat", isPresented: $showResetConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                resetChat()
            }
        } message: {
            Text("This will clear your entire chat conversation. This action cannot be undone.")
        }
    }

    /// Configure the system model and session when the view appears.
    private func setupModel() {
        let model = SystemLanguageModel.default
        modelAvailability = model.availability
        switch modelAvailability {
        case .available:
            // Create a session with cooking‑assistant instructions
            session = LanguageModelSession(instructions: """
                You are a helpful cooking assistant. Answer questions about
                recipes, ingredients and cooking techniques. When the user
                asks to edit a recipe, suggest clear and concise modifications.
                Keep responses friendly and relevant.
                """)
        case .unavailable(let reason):
            errorMessage = unavailableMessage(reason)
        }
    }

    /// Send the user's prompt to the model using streaming.
    private func sendMessage() {
        let trimmed = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let session = session, !trimmed.isEmpty else { return }
        messages.append(ChatMessage(role: .user, content: trimmed))
        inputText = ""
        isTextFieldFocused = false
        currentStreamingContent = ""

        Task {
            do {
                for try await chunk in session.streamResponse(to: trimmed) {
                    currentStreamingContent = chunk
                }
                messages.append(ChatMessage(role: .assistant,
                                            content: currentStreamingContent))
                currentStreamingContent = ""
            } catch {
                messages.append(ChatMessage(role: .system,
                                            content: "Error: \(error.localizedDescription)"))
            }
        }
    }
    
    /// Reset the chat conversation by clearing all messages and streaming content.
    private func resetChat() {
        withAnimation(.easeInOut(duration: 0.3)) {
            messages.removeAll()
            currentStreamingContent = ""
        }
    }

    /// Render a bubble for a given message.
    @ViewBuilder
    private func messageBubble(for message: ChatMessage) -> some View {
        HStack {
            if message.role == .assistant || message.role == .system { Spacer() }
            
            Group {
                if message.role == .assistant {
                    // Render markdown for AI assistant messages
                    Text(LocalizedStringKey(message.content))
                } else {
                    // Plain text for user and system messages
                    Text(message.content)
                }
            }
            .padding(12)
            .background(
                message.role == .user 
                    ? Color.blue.opacity(0.9)
                    : Color.white.opacity(0.95)
            )
            .foregroundColor(message.role == .user ? .white : .black)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
            
            if message.role == .user { Spacer() }
        }
    }

    /// Convert an unavailable reason into a user‑friendly message.
    private func unavailableMessage(_ reason: SystemLanguageModel.Availability.UnavailableReason) -> String {
        switch reason {
        case .deviceNotEligible:
            return "This device doesn’t support Apple Intelligence and cannot run the cooking assistant."
        case .appleIntelligenceNotEnabled:
            return "Please enable Apple Intelligence in Settings to use the cooking assistant."
        case .modelNotReady:
            return "The language model is still downloading or preparing. Try again in a few minutes."
        @unknown default:
            return "The cooking assistant is currently unavailable."
        }
    }
    
    /// Set up keyboard observers to track keyboard height
    private func setupKeyboardObservers() {
        NotificationCenter.default.addObserver(
            forName: UIResponder.keyboardWillShowNotification,
            object: nil,
            queue: .main
        ) { notification in
            if let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect {
                keyboardHeight = keyboardFrame.height
            }
        }
        
        NotificationCenter.default.addObserver(
            forName: UIResponder.keyboardWillHideNotification,
            object: nil,
            queue: .main
        ) { _ in
            keyboardHeight = 0
        }
    }
    
    /// Remove keyboard observers
    private func removeKeyboardObservers() {
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillHideNotification, object: nil)
    }
}
