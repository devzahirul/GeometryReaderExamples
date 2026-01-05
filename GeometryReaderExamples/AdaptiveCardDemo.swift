import SwiftUI

// MARK: - Layout Mode
enum CardLayoutMode {
    case compact, regular, expanded
    
    var imageSize: CGFloat {
        switch self {
        case .compact: return 60
        case .regular: return 100
        case .expanded: return 150
        }
    }
}

// MARK: - Environment Key
struct CardLayoutModeKey: EnvironmentKey {
    static let defaultValue: CardLayoutMode = .regular
}

extension EnvironmentValues {
    var cardLayoutMode: CardLayoutMode {
        get { self[CardLayoutModeKey.self] }
        set { self[CardLayoutModeKey.self] = newValue }
    }
}

// MARK: - Adaptive Card Container
struct AdaptiveCard<Content: View>: View {
    let content: Content
    
    @State private var cardWidth: CGFloat = 0
    
    private var layoutMode: CardLayoutMode {
        if cardWidth < 300 { return .compact }
        if cardWidth < 500 { return .regular }
        return .expanded
    }
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        content
            .background(
                GeometryReader { geometry in
                    Color.clear
                        .onAppear { cardWidth = geometry.size.width }
                        .onChange(of: geometry.size.width) { _, newWidth in
                            cardWidth = newWidth
                        }
                }
            )
            .environment(\.cardLayoutMode, layoutMode)
    }
}

// MARK: - Product Model
struct Product: Identifiable {
    let id = UUID()
    let name: String
    let category: String
    let description: String
    let price: Double
    let imageName: String
    
    var formattedPrice: String {
        "$\(String(format: "%.2f", price))"
    }
}

// MARK: - Product Card
struct ProductCard: View {
    let product: Product
    @Environment(\.cardLayoutMode) var layoutMode
    
    var body: some View {
        AdaptiveCard {
            Group {
                switch layoutMode {
                case .compact:
                    compactLayout
                case .regular:
                    regularLayout
                case .expanded:
                    expandedLayout
                }
            }
            .animation(.easeInOut(duration: 0.3), value: layoutMode)
        }
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 10, y: 5)
    }
    
    private var compactLayout: some View {
        VStack(spacing: 12) {
            productImage
            
            VStack(spacing: 4) {
                Text(product.name)
                    .font(.headline)
                    .lineLimit(1)
                
                Text(product.formattedPrice)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
            }
        }
        .padding()
    }
    
    private var regularLayout: some View {
        HStack(spacing: 16) {
            productImage
            
            VStack(alignment: .leading, spacing: 4) {
                Text(product.name)
                    .font(.headline)
                    .lineLimit(1)
                
                Text(product.category)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text(product.formattedPrice)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.blue)
        }
        .padding()
    }
    
    private var expandedLayout: some View {
        HStack(spacing: 24) {
            productImage
            
            VStack(alignment: .leading, spacing: 8) {
                Text(product.name)
                    .font(.headline)
                    .lineLimit(2)
                
                Text(product.category)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text(product.description)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .lineLimit(3)
            }
            
            Spacer()
            
            VStack(spacing: 12) {
                Text(product.formattedPrice)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
                
                Button("Add to Cart") { }
                    .buttonStyle(.borderedProminent)
            }
        }
        .padding(20)
    }
    
    private var productImage: some View {
        Image(systemName: product.imageName)
            .font(.system(size: layoutMode.imageSize * 0.5))
            .foregroundColor(.white)
            .frame(width: layoutMode.imageSize, height: layoutMode.imageSize)
            .background(
                LinearGradient(
                    colors: [.blue, .purple],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Demo View
struct AdaptiveCardDemo: View {
    @State private var cardPadding: CGFloat = 20
    
    let products = [
        Product(name: "Wireless Headphones", category: "Electronics", description: "Premium noise-canceling wireless headphones with 30-hour battery life and crystal clear audio.", price: 299.99, imageName: "headphones"),
        Product(name: "Smart Watch", category: "Wearables", description: "Track your fitness, receive notifications, and more with this advanced smartwatch.", price: 399.99, imageName: "applewatch"),
        Product(name: "Laptop Stand", category: "Accessories", description: "Ergonomic aluminum laptop stand that improves posture and airflow.", price: 79.99, imageName: "laptopcomputer"),
    ]
    
    var body: some View {
        VStack(spacing: 0) {
            // Controls
            VStack(spacing: 12) {
                HStack {
                    Text("Padding: \(Int(cardPadding))pt")
                        .font(.caption)
                    Slider(value: $cardPadding, in: 0...100)
                }
                
                Text("Adjust padding to change card width and see layout adapt")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.systemBackground))
            
            // Cards
            ScrollView {
                VStack(spacing: 16) {
                    ForEach(products) { product in
                        ProductCard(product: product)
                            .padding(.horizontal, cardPadding)
                    }
                    
                    // Layout Mode Legend
                    GroupBox("📐 Layout Breakpoints") {
                        VStack(alignment: .leading, spacing: 8) {
                            LegendRow(mode: "Compact", condition: "< 300pt", color: .orange)
                            LegendRow(mode: "Regular", condition: "300-500pt", color: .blue)
                            LegendRow(mode: "Expanded", condition: "> 500pt", color: .green)
                        }
                    }
                    .padding(.horizontal, cardPadding)
                }
                .padding(.vertical)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Adaptive Cards")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct LegendRow: View {
    let mode: String
    let condition: String
    let color: Color
    
    var body: some View {
        HStack {
            Circle()
                .fill(color)
                .frame(width: 10, height: 10)
            
            Text(mode)
                .font(.subheadline)
                .fontWeight(.medium)
            
            Spacer()
            
            Text(condition)
                .font(.system(.caption, design: .monospaced))
                .foregroundColor(.secondary)
        }
    }
}

#Preview {
    NavigationStack {
        AdaptiveCardDemo()
    }
}
