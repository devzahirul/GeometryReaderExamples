import SwiftUI

// MARK: - Sticky Header ScrollView
struct StickyHeaderScrollView<Header: View, Content: View>: View {
    let header: Header
    let content: Content
    let headerHeight: CGFloat
    
    @State private var headerOffset: CGFloat = 0
    
    init(
        headerHeight: CGFloat = 60,
        @ViewBuilder header: () -> Header,
        @ViewBuilder content: () -> Content
    ) {
        self.headerHeight = headerHeight
        self.header = header()
        self.content = content()
    }
    
    var body: some View {
        ZStack(alignment: .top) {
            ScrollView {
                VStack(spacing: 0) {
                    // Invisible spacer for header
                    Color.clear.frame(height: headerHeight)
                    
                    // Track position
                    GeometryReader { geometry in
                        Color.clear
                            .preference(
                                key: ScrollOffsetPreferenceKey.self,
                                value: geometry.frame(in: .named("stickyScroll")).minY
                            )
                    }
                    .frame(height: 0)
                    
                    content
                }
            }
            .coordinateSpace(name: "stickyScroll")
            .onPreferenceChange(ScrollOffsetPreferenceKey.self) { value in
                headerOffset = value - headerHeight
            }
            
            // Sticky header
            header
                .frame(height: headerHeight)
                .frame(maxWidth: .infinity)
                .background(.ultraThinMaterial)
                .offset(y: max(0, -headerOffset))
        }
    }
}

// MARK: - Section Data
struct SectionData: Identifiable {
    let id = UUID()
    let title: String
    let color: Color
    let items: [String]
}

// MARK: - Demo View
struct StickyHeaderDemo: View {
    let sections: [SectionData] = [
        SectionData(title: "🍎 Fruits", color: .red, items: ["Apple", "Banana", "Cherry", "Date", "Elderberry"]),
        SectionData(title: "🥕 Vegetables", color: .green, items: ["Artichoke", "Broccoli", "Carrot", "Daikon", "Eggplant", "Fennel"]),
        SectionData(title: "🥛 Dairy", color: .blue, items: ["Butter", "Cheese", "Cream", "Milk", "Yogurt"]),
        SectionData(title: "🍞 Bakery", color: .orange, items: ["Bagel", "Bread", "Croissant", "Danish", "English Muffin"]),
        SectionData(title: "🥩 Meat", color: .brown, items: ["Beef", "Chicken", "Duck", "Lamb", "Pork", "Turkey"]),
    ]
    
    var body: some View {
        StickyHeaderScrollView(headerHeight: 50) {
            // Header
            HStack {
                Image(systemName: "cart.fill")
                    .foregroundColor(.blue)
                
                Text("Grocery List")
                    .font(.headline)
                
                Spacer()
                
                Text("\(sections.flatMap { $0.items }.count) items")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal)
        } content: {
            // Content
            LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {
                ForEach(sections) { section in
                    Section {
                        ForEach(section.items, id: \.self) { item in
                            ItemRow(item: item, color: section.color)
                        }
                    } header: {
                        SectionHeader(title: section.title, color: section.color)
                    }
                }
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct SectionHeader: View {
    let title: String
    let color: Color
    
    var body: some View {
        HStack {
            Text(title)
                .font(.headline)
                .foregroundColor(color)
            
            Spacer()
        }
        .padding()
        .background(Color(.systemBackground))
    }
}

struct ItemRow: View {
    let item: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(color.opacity(0.2))
                .frame(width: 40, height: 40)
                .overlay(
                    Image(systemName: "checkmark")
                        .font(.caption)
                        .foregroundColor(color)
                )
            
            Text(item)
                .font(.body)
            
            Spacer()
            
            Image(systemName: "plus.circle")
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemBackground))
    }
}

#Preview {
    NavigationStack {
        StickyHeaderDemo()
    }
}
