import SwiftUI

// MARK: - Preference Key for Size Measurement
struct SizePreferenceKey: PreferenceKey {
    static var defaultValue: CGSize = .zero
    
    static func reduce(value: inout CGSize, nextValue: () -> CGSize) {
        value = nextValue()
    }
}

// MARK: - Reusable Size Measurement Modifier
extension View {
    func measureSize(_ onChange: @escaping (CGSize) -> Void) -> some View {
        self.background(
            GeometryReader { geometry in
                Color.clear
                    .preference(key: SizePreferenceKey.self, value: geometry.size)
            }
        )
        .onPreferenceChange(SizePreferenceKey.self, perform: onChange)
    }
}

// MARK: - Demo: Anti-pattern vs Correct Pattern
struct SizeMeasurementDemo: View {
    @State private var showAntiPattern = false
    @State private var measuredSize: CGSize = .zero
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Explanation
                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("The Problem", systemImage: "xmark.circle.fill")
                            .font(.headline)
                            .foregroundColor(.red)
                        
                        Text("Using GeometryReader inline breaks layout because it's greedy - it expands to fill all available space.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal)
                
                // Anti-pattern Demo
                GroupBox("❌ Anti-Pattern: Inline GeometryReader") {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("This HStack should show two texts side by side:")
                            .font(.caption)
                        
                        HStack {
                            GeometryReader { geo in
                                Text("Hello")
                                    .background(Color.red.opacity(0.3))
                            }
                            .background(Color.red.opacity(0.1))
                            
                            Text("World")
                                .background(Color.blue.opacity(0.3))
                        }
                        .frame(height: 50)
                        .background(Color.gray.opacity(0.1))
                        
                        Text("Notice: GeometryReader (red) expands and pushes 'World' to the edge!")
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
                .padding(.horizontal)
                
                // Correct Pattern Demo
                GroupBox("✅ Correct: Preference Key Pattern") {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Same layout using background + preference key:")
                            .font(.caption)
                        
                        HStack {
                            Text("Hello")
                                .measureSize { size in
                                    measuredSize = size
                                }
                                .background(Color.green.opacity(0.3))
                            
                            Text("World")
                                .background(Color.blue.opacity(0.3))
                        }
                        .frame(height: 50)
                        .background(Color.gray.opacity(0.1))
                        
                        Text("Measured 'Hello' size: \(Int(measuredSize.width))×\(Int(measuredSize.height))")
                            .font(.caption)
                            .foregroundColor(.green)
                        
                        Text("Layout preserved! We got the size without breaking the HStack.")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
                .padding(.horizontal)
                
                // Code explanation
                GroupBox("💡 How It Works") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("1. GeometryReader is placed in .background()")
                        Text("2. Background adopts parent's size (doesn't affect layout)")
                        Text("3. Size is sent via PreferenceKey")
                        Text("4. onPreferenceChange receives the size after layout")
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .navigationTitle("Size Measurement")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        SizeMeasurementDemo()
    }
}
