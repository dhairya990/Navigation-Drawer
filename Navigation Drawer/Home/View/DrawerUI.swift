import SwiftUI

enum DrawerDestination: Hashable {
    case allMatches
    case savedMatches
    
    var title: String {
        switch self {
        case .allMatches: return "All Matches"
        case .savedMatches: return "Saved Matches"
        }
    }
    
    var systemImage: String {
        switch self {
        case .allMatches: return "list.bullet"
        case .savedMatches: return "star.fill"
        }
    }
}

struct DrawerContainerView: View {
    @State private var selection: DrawerDestination = .allMatches
    @State private var isDrawerOpen: Bool = false
    
    var body: some View {
        ZStack(alignment: .leading) {
            NavigationStack {
                content
                    .navigationTitle(selection.title)
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            Button {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
                                    isDrawerOpen.toggle()
                                }
                            } label: {
                                Image(systemName: "line.3.horizontal")
                            }
                            .accessibilityLabel("Menu")
                        }
                    }
            }
            .disabled(isDrawerOpen)
            
            if isDrawerOpen {
                Color.black.opacity(0.35)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
                            isDrawerOpen = false
                        }
                    }
            }
            
            DrawerView(selection: $selection, isOpen: $isDrawerOpen)
                .frame(width: 280)
                .offset(x: isDrawerOpen ? 0 : -300)
        }
    }
    
    @ViewBuilder
    private var content: some View {
        switch selection {
        case .allMatches:
            AllMatchesView()
        case .savedMatches:
            SavedMatchesView()
        }
    }
}

private struct DrawerView: View {
    @Binding var selection: DrawerDestination
    @Binding var isOpen: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Matches")
                .font(.title2.weight(.semibold))
                .padding(.top, 18)
                .padding(.horizontal, 16)
            
            VStack(spacing: 4) {
                DrawerRow(
                    title: DrawerDestination.allMatches.title,
                    systemImage: DrawerDestination.allMatches.systemImage,
                    isSelected: selection == .allMatches
                ) {
                    select(.allMatches)
                }
                
                DrawerRow(
                    title: DrawerDestination.savedMatches.title,
                    systemImage: DrawerDestination.savedMatches.systemImage,
                    isSelected: selection == .savedMatches
                ) {
                    select(.savedMatches)
                }
            }
            .padding(.horizontal, 8)
            
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.background)
        .overlay(alignment: .trailing) {
            Rectangle()
                .fill(.separator)
                .frame(width: 1)
        }
        .ignoresSafeArea()
        .accessibilityElement(children: .contain)
    }
    
    private func select(_ destination: DrawerDestination) {
        selection = destination
        withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
            isOpen = false
        }
    }
}

private struct DrawerRow: View {
    let title: String
    let systemImage: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: systemImage)
                    .frame(width: 22)
                Text(title)
                    .font(.headline)
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(isSelected ? Color.accentColor.opacity(0.14) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

