import SwiftUI

struct NameInputView: View {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @AppStorage("userName") private var userName = ""
    
    @State private var nameText = ""
    @State private var isAnimating = false
    @FocusState private var isInputFocused: Bool
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            // Subdued ambient background
            RadialGradient(
                colors: [Color(red: 0.3, green: 0.1, blue: 0.5).opacity(0.15), .clear],
                center: .top,
                startRadius: 100,
                endRadius: 500
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                
                Spacer()
                
                // Floating Identity Sphere
                ZStack {
                    // Outer glow cyan
                    Circle()
                        .fill(Color(red: 0.5, green: 0.8, blue: 0.9).opacity(0.15))
                        .frame(width: 140, height: 140)
                        .blur(radius: 30)
                        .offset(x: isAnimating ? -10 : 10, y: isAnimating ? -5 : 5)
                        .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: isAnimating)
                    
                    // Outer glow purple
                    Circle()
                        .fill(Color(red: 0.6, green: 0.3, blue: 0.9).opacity(0.15))
                        .frame(width: 120, height: 120)
                        .blur(radius: 25)
                        .offset(x: isAnimating ? 10 : -10, y: isAnimating ? 5 : -5)
                        .animation(.easeInOut(duration: 3).repeatForever(autoreverses: true).delay(0.5), value: isAnimating)
                    
                    // Core Sphere
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.white, Color(white: 0.8)],
                                center: .topLeading,
                                startRadius: 0,
                                endRadius: 80
                            )
                        )
                        .frame(width: 90, height: 90)
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.5), lineWidth: 1)
                        )
                        // Inner glow/shadow for 3D effect
                        .overlay(
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [.clear, Color(red: 0.3, green: 0.8, blue: 0.9).opacity(0.4)],
                                        center: .bottomTrailing,
                                        startRadius: 20,
                                        endRadius: 90
                                    )
                                )
                        )
                        .shadow(color: Color(red: 0.5, green: 0.8, blue: 0.9).opacity(0.3), radius: 20, x: 0, y: 10)
                        .offset(y: isAnimating ? -5 : 5)
                        .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: isAnimating)
                }
                .padding(.bottom, 32)
                
                // Typography
                VStack(spacing: 8) {
                    Text("What should we\ncall you?")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineSpacing(2)
                    
                    Text("Let's personalize your Clarity experience.")
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(Color.white.opacity(0.5))
                        .multilineTextAlignment(.center)
                }
                .padding(.bottom, 48)
                
                // Input Area
                TextField("", text: $nameText, prompt: Text("Your Name").foregroundColor(.white.opacity(0.2)))
                    .focused($isInputFocused)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .autocorrectionDisabled()
                    .padding(.vertical, 20)
                    .padding(.horizontal, 24)
                    .background(Color.white.opacity(0.05))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(isInputFocused ? Color.accentCyan : Color.white.opacity(0.2), lineWidth: isInputFocused ? 1.5 : 0.5)
                    )
                    .padding(.horizontal, 32)
                    .animation(.easeInOut(duration: 0.2), value: isInputFocused)
                
                Spacer()
                
                // Bottom Button
                Button {
                    let trimmedName = nameText.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !trimmedName.isEmpty {
                        userName = trimmedName
                    }
                    HapticManager.shared.impact(style: .heavy)
                    withAnimation(.easeOut(duration: 0.3)) {
                        hasSeenOnboarding = true
                    }
                } label: {
                    Text("Continue")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color(red: 0.35, green: 0.40, blue: 0.82))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .opacity(nameText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.5 : 1.0)
                }
                .disabled(nameText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .padding(.horizontal, 24)
                .padding(.bottom, 16) // Padding above keyboard
            }
        }
        .onAppear {
            isAnimating = true
            // Small delay so the view transitions in smoothly before keyboard summons
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                isInputFocused = true
            }
        }
    }
}

#Preview {
    NameInputView()
}
