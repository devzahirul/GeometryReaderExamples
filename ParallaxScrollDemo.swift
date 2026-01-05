import SwiftUI

// MARK: - Parallax Scroll View Component
struct ParallaxScrollView<Header: View, Content: View>: View {
    let header: Header
    let content: Content
    let headerHeight: CGFloat
    let parallaxMultiplier: CGFloat
    
    init(
        headerHeight: CGFloat = 300,
        parallaxMultiplier: CGFloat = 0.5,
        @ViewBuilder header: () -> Header,
        @ViewBuilder content: () -> Content
    ) {
        self.headerHeight = headerHeight
        self.parallaxMultiplier = parallaxMultiplier
        self.header = header()
        self.content = content()
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Parallax Header
                GeometryReader { geometry in
                    let minY = geometry.frame(in: .named("scroll")).minY
                    let isScrollingDown = minY > 0
                    
                    header
                        .frame(
                            width: geometry.size.width,
                            height: headerHeight + (isScrollingDown ? minY : 0)
                        )
                        .offset(y: isScrollingDown ? -minY * parallaxMultiplier : 0)
                        .clipped()
                }
                .frame(height: headerHeight)
                
                // Main Content
                content
            }
        }
        .coordinateSpace(name: "scroll")
    }
}

// MARK: - Demo View
struct ParallaxScrollDemo: View {
    @State private var parallaxAmount: CGFloat = 0.5
    @State private var headerHeight: CGFloat = 300
    
    var body: some View {
        VStack(spacing: 0) {
            // Controls
            VStack(spacing: 12) {
                HStack {
                    Text("Parallax: \(String(format: "%.1f", parallaxAmount))")
                        .font(.caption)
                    Slider(value: $parallaxAmount, in: 0...1)
                }
                
                HStack {
                    Text("Height: \(Int(headerHeight))")
                        .font(.caption)
                    Slider(value: $headerHeight, in: 150...400)
                }
            }
            .padding()
            .background(Color(.systemBackground))
            
            // Parallax Demo
            ParallaxScrollView(
                headerHeight: headerHeight,
                parallaxMultiplier: parallaxAmount
            ) {
                // Header content
                ZStack {
                    LinearGradient(
                        colors: [.blue, .purple, .pink],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    
                    VStack(spacing: 8) {
                        Image(systemName: "mountain.2.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.white)
                        
                        Text("Parallax Header")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Text("Pull down to see the effect")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
            } content: {
                // Main content
                VStack(spacing: 0) {
                    // Content header
                    HStack {
                        Text("Article Content")
                            .font(.title2)
                            .fontWeight(.bold)
                        Spacer()
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    
                    // Article body
                    VStack(alignment: .leading, spacing: 16) {
                        ForEach(0..<10, id: \.self) { index in
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Section \(index + 1)")
                                    .font(.headline)
                                
                                Text("Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris.")
                                    .font(.body)
                                    .foregroundColor(.secondary)
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                        }
                    }
                    .padding()
                }
                .background(Color(.systemBackground))
            }
        }
        .navigationTitle("Parallax Scroll")
        .navigationBarTitleDisplayMode(.inline)
        .ignoresSafeArea(edges: .bottom)
    }
}

#Preview {
    NavigationStack {
        ParallaxScrollDemo()
    }
}
