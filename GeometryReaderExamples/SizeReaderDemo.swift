import SwiftUI

// MARK: - Production-Ready Size Reader Component
struct SizeReader<Content: View>: View {
    let content: Content
    @Binding var size: CGSize
    
    init(size: Binding<CGSize>, @ViewBuilder content: () -> Content) {
        self._size = size
        self.content = content()
    }
    
    var body: some View {
        content
            .background(
                GeometryReader { geometry in
                    Color.clear
                        .onAppear { size = geometry.size }
                        .onChange(of: geometry.size) { _, newSize in
                            size = newSize
                        }
                }
            )
    }
}

// MARK: - Demo View
struct SizeReaderDemo: View {
    @State private var cardSize: CGSize = .zero
    @State private var imageSize: CGSize = .zero
    @State private var textSize: CGSize = .zero
    @State private var padding: CGFloat = 20
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Interactive Demo
                GroupBox("📏 Live Size Measurement") {
                    VStack(spacing: 16) {
                        // Padding slider
                        VStack(alignment: .leading) {
                            Text("Adjust padding: \(Int(padding))pt")
                                .font(.caption)
                            Slider(value: $padding, in: 0...60)
                        }
                        
                        // Measured card
                        SizeReader(size: $cardSize) {
                            VStack(spacing: 12) {
                                SizeReader(size: $imageSize) {
                                    Image(systemName: "photo.fill")
                                        .font(.system(size: 60))
                                        .foregroundColor(.blue)
                                        .frame(width: 100, height: 100)
                                        .background(Color.blue.opacity(0.1))
                                        .cornerRadius(12)
                                }
                                
                                SizeReader(size: $textSize) {
                                    VStack(spacing: 4) {
                                        Text("Profile Card")
                                            .font(.headline)
                                        Text("Resize to see measurements update")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                }
                            }
                            .padding(padding)
                            .background(Color(.systemBackground))
                            .cornerRadius(16)
                            .shadow(color: .black.opacity(0.1), radius: 10, y: 5)
                        }
                        .padding(.horizontal, padding)
                    }
                }
                .padding(.horizontal)
                
                // Size Display
                GroupBox("📊 Measured Sizes") {
                    VStack(alignment: .leading, spacing: 12) {
                        SizeRow(label: "Card", size: cardSize, color: .purple)
                        SizeRow(label: "Image", size: imageSize, color: .blue)
                        SizeRow(label: "Text Stack", size: textSize, color: .green)
                    }
                }
                .padding(.horizontal)
                
                // Code Example
                GroupBox("💻 Usage") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("SizeReader(size: $mySize) {")
                            .font(.system(.caption, design: .monospaced))
                        Text("    MyView()")
                            .font(.system(.caption, design: .monospaced))
                        Text("}")
                            .font(.system(.caption, design: .monospaced))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .navigationTitle("Size Reader")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct SizeRow: View {
    let label: String
    let size: CGSize
    let color: Color
    
    var body: some View {
        HStack {
            Circle()
                .fill(color)
                .frame(width: 12, height: 12)
            
            Text(label)
                .font(.subheadline)
            
            Spacer()
            
            Text("\(Int(size.width)) × \(Int(size.height))")
                .font(.system(.subheadline, design: .monospaced))
                .foregroundColor(.secondary)
        }
    }
}

#Preview {
    NavigationStack {
        SizeReaderDemo()
    }
}
