//
//  WelcomeView.swift
//  Clarity
//
//  Created by Abhinav Yadav on 20/02/26.
//


import SwiftUI

import SwiftUI

struct WelcomeView: View {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @State private var currentPage = 0
    @State private var showNameInput = false
    
    var body: some View {
        Group {
            if showNameInput {
                NameInputView()
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            } else {
                ZStack {
                    Color.black.ignoresSafeArea()
                    
                    // Subdued background gradient based on current page
                    RadialGradient(
                        colors: [glowColor.opacity(0.15), .clear],
                        center: .center,
                        startRadius: 50,
                        endRadius: 400
                    )
                    .ignoresSafeArea()
                    .animation(.easeInOut(duration: 0.8), value: currentPage)
                    
                    VStack(spacing: 0) {
                        TabView(selection: $currentPage) {
                            OnboardingPage(
                                imageName: "ob_brain",
                                glowColor: Color(red: 0.5, green: 0.8, blue: 0.9), // Cyan/Ice blue
                                title: "The Illusion of\nCompetence",
                                subtitle: "Recognizing an answer is not the same as recalling it. Stop re-reading your notes and start testing your actual memory.",
                                isActive: currentPage == 0
                            )
                            .tag(0)
                            
                            OnboardingPage(
                                imageName: "ob_ring",
                                glowColor: Color(red: 0.7, green: 0.5, blue: 0.9), // Purple
                                title: "Ultimate\nCalibration",
                                subtitle: "Predict your score before the AI grades you. Discover if you are dangerously overconfident or suffering from imposter syndrome.",
                                isActive: currentPage == 1
                            )
                            .tag(1)
                            
                            OnboardingPage(
                                imageName: "ob_ribion",
                                glowColor: Color(red: 0.3, green: 0.8, blue: 0.5), // Green
                                title: "The Zone\nof Clarity",
                                subtitle: "Track your metacognition over time. Flatten the curve, align your confidence with reality, and master your subjects.",
                                isActive: currentPage == 2
                            )
                            .tag(2)
                        }
                        .tabViewStyle(.page(indexDisplayMode: .never))
                        
                        VStack(spacing: 24) {
                            // Custom Page Control
                            HStack(spacing: 8) {
                                ForEach(0..<3) { index in
                                    Circle()
                                        .fill(currentPage == index ? Color.white : Color.white.opacity(0.3))
                                        .frame(width: 6, height: 6)
                                        .animation(.easeInOut(duration: 0.3), value: currentPage)
                                }
                            }
                            .padding(.bottom, 8)
                            
                            // Button
                            Button {
                                if currentPage < 2 {
                                    withAnimation {
                                        currentPage += 1
                                        HapticManager.shared.selection()
                                    }
                                } else {
                                    HapticManager.shared.impact(style: .rigid)
                                    withAnimation(.easeOut(duration: 0.4)) {
                                        showNameInput = true
                                    }
                                }
                            } label: {
                                Text(currentPage == 2 ? "Get Started" : "Continue")
                                    .font(.system(size: 17, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(Color(red: 0.35, green: 0.40, blue: 0.82))
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                            .padding(.horizontal, 24)
                        }
                        .padding(.bottom, 40)
                    }
                }
            }
        }
    }
    
    private var glowColor: Color {
        switch currentPage {
        case 0: return Color(red: 0.5, green: 0.8, blue: 0.9)
        case 1: return Color(red: 0.7, green: 0.5, blue: 0.9)
        case 2: return Color(red: 0.3, green: 0.8, blue: 0.5)
        default: return .clear
        }
    }
}

struct OnboardingPage: View {
    let imageName: String
    let glowColor: Color
    let title: String
    let subtitle: String
    let isActive: Bool
    
    @State private var isAnimating = false
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            
            // 3D Asset Image with Smokey/Glowing effects
            ZStack {
                // Smokey ambient glow (Base)
                Ellipse()
                    .fill(glowColor.opacity(0.12))
                    .frame(width: 300, height: 200)
                    .blur(radius: 60)
                    .scaleEffect(isAnimating ? 1.05 : 0.95)
                    .rotationEffect(.degrees(isAnimating ? 5 : -5))
                    .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: isAnimating)
                
                // Secondary smokey layer
                Ellipse()
                    .fill(Color.white.opacity(0.08))
                    .frame(width: 250, height: 150)
                    .blur(radius: 40)
                    .offset(x: isAnimating ? 20 : -20, y: isAnimating ? -10 : 10)
                    .rotationEffect(.degrees(isAnimating ? -10 : 10))
                    .animation(.easeInOut(duration: 3).repeatForever(autoreverses: true).delay(0.5), value: isAnimating)
                
                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .clipShape(Circle()) // Masks out the corner watermark
                    .frame(maxWidth: .infinity)
                    .frame(height: 380) // Much larger to fill the space
                    .blendMode(.screen) // Drops the black background seamlessly
                    .rotationEffect(.degrees(imageName == "ob_ribion" ? -40 : 0)) // Tilt the ribbon
                    // Floating effect
                    .offset(y: isAnimating ? -8 : 8)
                    .animation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true), value: isAnimating)
            }
            .frame(height: 380)
            .padding(.bottom, 40)
            
            // Text Content
            VStack(spacing: 12) {
                Text(title)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                
                Text(subtitle)
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(Color.white.opacity(0.5))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 36)
                    .lineSpacing(4)
            }
            
            Spacer()
            Spacer()
        }
        .onAppear {
            isAnimating = true
        }
    }
}

#Preview {
    WelcomeView()
}
