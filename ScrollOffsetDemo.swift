import SwiftUI

// MARK: - Scroll Offset Preference Key
struct ScrollOffsetPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

// MARK: - Scroll Offset Modifier
struct ScrollOffsetModifier: ViewModifier {
    let coordinateSpace: CoordinateSpace
    @Binding var offset: CGFloat
    
    func body(content: Content) -> some View {
        content
            .background(
                GeometryReader { geometry in
                    Color.clear
                        .preference(
                            key: ScrollOffsetPreferenceKey.self,
                            value: geometry.frame(in: coordinateSpace).minY
                        )
                }
            )
            .onPreferenceChange(ScrollOffsetPreferenceKey.self) { value in
                offset = value
            }
    }
}

extension View {
    func trackScrollOffset(
        in coordinateSpace: CoordinateSpace,
        offset: Binding<CGFloat>
    ) -> some View {
        modifier(ScrollOffsetModifier(coordinateSpace: coordinateSpace, offset: offset))
    }
}

// MARK: - Demo View
struct ScrollOffsetDemo: View {
    @State private var scrollOffset: CGFloat = 0
    
    private var headerOpacity: Double {
        let threshold: CGFloat = 100
        return max(0, min(1, Double(-scrollOffset) / Double(threshold)))
    }
    
    private var headerScale: CGFloat {
        let scale = 1 + (scrollOffset / 500)
        return max(0.8, min(1.2, scale))
    }
    
    var body: some View {
        ZStack(alignment: .top) {
            // Main ScrollView
            ScrollView {
                VStack(spacing: 0) {
                    // Tracking anchor (invisible)
                    Color.clear
                        .frame(height: 1)
                        .trackScrollOffset(in: .named("scroll"), offset: $scrollOffset)
                    
                    // Header space
                    Color.clear.frame(height: 200)
                    
                    // Content
                    VStack(spacing: 16) {
                        ForEach(0..<20, id: \.self) { index in
                            CardRow(index: index)
                        }
                    }
                    .padding()
                    .background(Color(.systemBackground))
                }
            }
            .coordinateSpace(name: "scroll")
            
            // Animated Header
            VStack(spacing: 8) {
                Image(systemName: "arrow.up.arrow.down.circle.fill")
                    .font(.system(size: 50))
                    .foregroundStyle(.blue, .blue.opacity(0.3))
                    .scaleEffect(headerScale)
                
                Text("Scroll Offset Tracking")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Offset: \(Int(scrollOffset))")
                    .font(.system(.body, design: .monospaced))
                    .foregroundColor(.secondary)
            }
            .frame(height: 200)
            .frame(maxWidth: .infinity)
            .background(
                Color(.systemBackground)
                    .opacity(headerOpacity)
                    .shadow(color: .black.opacity(0.1 * headerOpacity), radius: 10, y: 5)
            )
            
            // Offset Indicator
            VStack {
                Spacer()
                
                HStack {
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Scroll Offset")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text("\(Int(scrollOffset))")
                            .font(.system(.title, design: .monospaced))
                            .fontWeight(.bold)
                            .foregroundColor(scrollOffset < 0 ? .red : .green)
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    .cornerRadius(12)
                    .padding()
                }
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct CardRow: View {
    let index: Int
    
    var body: some View {
        HStack(spacing: 16) {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.blue.opacity(0.2))
                .frame(width: 60, height: 60)
                .overlay(
                    Text("\(index + 1)")
                        .font(.headline)
                        .foregroundColor(.blue)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Item \(index + 1)")
                    .font(.headline)
                
                Text("Scroll to see offset changes")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

#Preview {
    NavigationStack {
        ScrollOffsetDemo()
    }
}
