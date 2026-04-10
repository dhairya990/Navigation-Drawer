import SwiftUI

struct MatchRow: View {
    let match: MatchSummary
    let isSaved: Bool
    let onToggleSaved: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(match.name)
                    .font(.headline)
                    .foregroundStyle(.primary)
                
                if let subtitle = subtitleText {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
            
            Spacer()
            
            Button(action: onToggleSaved) {
                Image(systemName: isSaved ? "star.fill" : "star")
                    .foregroundStyle(isSaved ? .yellow : .secondary)
                    .imageScale(.large)
                    .accessibilityLabel(isSaved ? "Remove from saved" : "Save match")
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 4)
    }
    
    private var subtitleText: String? {
        switch (match.category, match.location) {
        case (nil, nil):
            return nil
        case (let c?, nil):
            return c
        case (nil, let l?):
            return l
        case (let c?, let l?):
            return "\(c) • \(l)"
        }
    }
}

