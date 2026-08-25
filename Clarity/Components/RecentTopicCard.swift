import SwiftUI

struct RecentTopicCard: View {
    let topic: Topic
    let lastScore: Int

    private var scoreColor: Color {
        lastScore >= 80 ? .green : (lastScore >= 50 ? .orange : .red)
    }

    private var lightLeakColor: Color {
        lastScore % 2 == 0 ? .cyan : .purple
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            
            Text(topic.title)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
                .lineLimit(2)
            
            Spacer()
            
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Last Score")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.white.opacity(0.6))
                    Text("\(lastScore)%")
                        .font(.system(size: 20, weight: .heavy))
                        .foregroundColor(scoreColor)
                        .shadow(color: scoreColor.opacity(0.8), radius: 6, x: 0, y: 0)
                }
                
                Spacer()
                
                // Sleek circular Indigo button with white arrow
                ZStack {
                    Circle()
                        .fill(Color(red: 0.35, green: 0.40, blue: 0.82)) // Indigo
                        .frame(width: 40, height: 40)
                        .shadow(color: Color(red: 0.35, green: 0.40, blue: 0.82).opacity(0.6), radius: 6, x: 0, y: 3)
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                }
            }
        }
        .padding(20)
        .frame(width: 280, height: 160, alignment: .leading)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color(white: 0.1, opacity: 0.8)) // Dark frosted base
                
                // Ethereal cyan light leak
                Ellipse()
                    .fill(Color.cyan.opacity(0.4))
                    .blur(radius: 40)
                    .frame(width: 140, height: 140)
                    .offset(x: 100, y: -60)
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.15), lineWidth: 0.5)
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}
