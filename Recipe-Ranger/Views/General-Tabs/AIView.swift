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
    @State private var sampleQuestions: [String] = []
    @State private var displayedQuestions: [String] = []
    @FocusState private var isTextFieldFocused: Bool

    var body: some View {
        ZStack {
            // Background image
            Image("LandingBackground")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            VStack(spacing: 8) {
                if let error = errorMessage {
                    // Show why the model isn’t available
                    Text(error)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding()
                } else {
                    // Conversation
                    ZStack(alignment: .bottomTrailing) {
                        Group {
                            if messages.isEmpty && currentStreamingContent.isEmpty {
                                // Empty state with sample questions - vertically centered
                                VStack {
                                    Spacer()
                                    
                                    VStack(spacing: 20) {
                                        VStack(spacing: 8) {
                                            Text("👋 Welcome to Recipe Ranger Chat!")
                                                .font(.title2)
                                                .fontWeight(.semibold)
                                                .foregroundColor(.primary)
                                                .multilineTextAlignment(.center)
                                            
                                            Text("Ask me anything about cooking, recipes, or culinary techniques. Here are some ideas to get started:")
                                                .font(.body)
                                                .foregroundColor(.secondary)
                                                .multilineTextAlignment(.center)
                                        }
                                        
                                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                                            ForEach(displayedQuestions, id: \.self) { question in
                                                Button(action: {
                                                    sendSampleQuestion(question)
                                                }) {
                                                    Text(question)
                                                        .font(.caption)
                                                        .fontWeight(.medium)
                                                        .foregroundColor(.primary)
                                                        .multilineTextAlignment(.center)
                                                        .lineLimit(3)
                                                        .padding(12)
                                                }
                                                .frame(minHeight: 60)
                                                .glassEffect()
                                            }
                                        }
                                        .padding(.horizontal, 10)
                                    }
                                    .frame(maxWidth: .infinity)
                                    
                                    Spacer()
                                }
                                .padding(.horizontal, 20)
                            } else {
                                // Messages state with scrollable content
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
                                        .padding(.top, 20)
                                        .padding(.horizontal, 20)
                                        .padding(.bottom, 20)
                                    }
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
                            }
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(.ultraThinMaterial)
                                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                        )
                        .padding(.top, 45)
                        .padding(.horizontal, 8)
                        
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
                    .padding(.top, 20)

                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(.clear)
                                .glassEffect()
                            
                            TextField("Ask about recipes or editing…", text: $inputText, axis: .vertical)
                                .padding(8)
                                .lineLimit(1...4)
                                .focused($isTextFieldFocused)
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            isTextFieldFocused = true
                        }
                        .frame(maxHeight: 60)
                        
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
                    .padding(.horizontal, 7)
                    .padding(.bottom, keyboardHeight > 0 ? keyboardHeight - 135 : 80)
                    .animation(.easeInOut(duration: 0.3), value: keyboardHeight)
                }
            }
        }
        .onAppear {
            setupModel()
            setupKeyboardObservers()
            setupSampleQuestions()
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
        selectRandomQuestions()
    }
    
    /// Initialize sample cooking questions
    private func setupSampleQuestions() {
        sampleQuestions = [
            "How do I make perfect homemade pasta?",
            "What's the best way to sear a steak?",
            "How can I make fluffy pancakes from scratch?",
            "What are some egg substitutes for baking?", 
            "How do I prevent my cake from sinking?",
            "What's the secret to crispy roasted vegetables?",
            "How do I make a rich chicken stock?",
            "What's the best way to cook rice perfectly?",
            "How can I make bread without a bread machine?",
            "What are some ways to tenderize meat?",
            "How do I make smooth homemade mayonnaise?",
            "What's the trick to perfect scrambled eggs?",
            "How can I make my cookies chewy vs crispy?",
            "What are some dairy-free milk alternatives for cooking?",
            "How do I properly season cast iron cookware?",
            "What's the best way to store fresh herbs?",
            "How can I make gluten-free pizza dough?",
            "What are some tips for grilling fish?",
            "How do I make caramelized onions?",
            "What's the secret to fluffy mashed potatoes?",
            "How can I reduce sodium in my recipes?",
            "What are some healthy oil alternatives for cooking?"
        ]
        selectRandomQuestions()
    }
    
    /// Select 4 random questions to display
    private func selectRandomQuestions() {
        displayedQuestions = Array(sampleQuestions.shuffled().prefix(4))
    }
    
    /// Auto-send a sample question
    private func sendSampleQuestion(_ question: String) {
        inputText = question
        sendMessage()
    }

    /// Render a bubble for a given message.
    @ViewBuilder
    private func messageBubble(for message: ChatMessage) -> some View {
        HStack {
            if message.role == .user { Spacer() }
            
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
            
            if message.role == .assistant || message.role == .system { Spacer() }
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
