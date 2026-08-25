import SwiftUI

struct AboutClarityView: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 32) {
                    
                    // Header Graphic
                    VStack(spacing: 20) {
                        ZStack {
                            Circle()
                                .fill(Color.cyan.opacity(0.1))
                                .frame(width: 100, height: 100)
                                .blur(radius: 20)
                            
                            Image(systemName: "brain.head.profile")
                                .font(.system(size: 48, weight: .light))
                                .foregroundColor(.cyan)
                                .shadow(color: .cyan.opacity(0.4), radius: 10, x: 0, y: 5)
                        }
                        
                        Text("Welcome to Clarity")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("Clarity is not just another flashcard app. It's designed to train two specific skills: Active Recall and Calibration.")
                            .font(.body)
                            .foregroundColor(.white.opacity(0.6))
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                            .padding(.horizontal, 24)
                    }
                    .padding(.top, 40)
                    
                    // Feature List
                    VStack(spacing: 24) {
                        featureCard(
                            icon: "lightbulb.fill",
                            iconColor: .yellow,
                            title: "Active Recall",
                            description: "Testing yourself is far more effective than re-reading notes. Clarity forces you to actively retrieve information from your brain, strengthening your memory neural pathways."
                        )
                        
                        featureCard(
                            icon: "scale.3d",
                            iconColor: .cyan,
                            title: "The Calibration Gap",
                            description: "The difference between how well you *think* you know something and how well you *actually* know it. Clarity grades both your confidence and your actual performance, teaching you to trust your own assessments."
                        )
                        
                        featureCard(
                            icon: "flame.fill",
                            iconColor: .orange,
                            title: "Meaningful Streaks",
                            description: "Your daily streak isn't about getting everything right. It's about being well-calibrated. Knowing when you *don't* know an answer is just as valuable as getting it right. Missed a day? No problem, the streak only breaks on consecutive poorly-calibrated days."
                        )
                    }
                    .padding(.horizontal)
                    
                    Spacer(minLength: 40)
                }
            }
        }
        .navigationTitle("About Clarity")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func featureCard(icon: String, iconColor: Color, title: String, description: String) -> some View {
        HStack(alignment: .top, spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(iconColor.opacity(0.12))
                    .frame(width: 48, height: 48)
                
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(iconColor)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.6))
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 4)
            
            Spacer(minLength: 0)
        }
        .padding(20)
        .background(Color.white.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }
}
