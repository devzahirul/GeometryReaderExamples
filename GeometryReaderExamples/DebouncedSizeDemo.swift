import SwiftUI
import Combine

// MARK: - Debounced Size Reader
struct DebouncedSizeReader<Content: View>: View {
    let content: Content
    @Binding var size: CGSize
    let debounceInterval: TimeInterval
    
    @State private var pendingSize: CGSize = .zero
    @State private var debounceTask: Task<Void, Never>?
    
    init(
        size: Binding<CGSize>,
        debounceInterval: TimeInterval = 0.1,
        @ViewBuilder content: () -> Content
    ) {
        self._size = size
        self.debounceInterval = debounceInterval
        self.content = content()
    }
    
    var body: some View {
        content
            .background(
                GeometryReader { geometry in
                    Color.clear
                        .onChange(of: geometry.size) { _, newSize in
                            pendingSize = newSize
                            
                            // Cancel previous debounce task
                            debounceTask?.cancel()
                            
                            // Create new debounce task
                            debounceTask = Task {
                                try? await Task.sleep(nanoseconds: UInt64(debounceInterval * 1_000_000_000))
                                
                                if !Task.isCancelled {
                                    await MainActor.run {
                                        size = pendingSize
                                    }
                                }
                            }
                        }
                        .onAppear {
                            size = geometry.size
                        }
                }
            )
    }
}

// MARK: - Update Counter for Demo
class UpdateCounter: ObservableObject {
    @Published var rawUpdates: Int = 0
    @Published var debouncedUpdates: Int = 0
    
    func reset() {
        rawUpdates = 0
        debouncedUpdates = 0
    }
}

// MARK: - Demo View
struct DebouncedSizeDemo: View {
    @StateObject private var counter = UpdateCounter()
    @State private var rawSize: CGSize = .zero
    @State private var debouncedSize: CGSize = .zero
    @State private var boxWidth: CGFloat = 200
    @State private var debounceInterval: Double = 0.2
    @State private var isAnimating = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Explanation
                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Performance Optimization", systemImage: "bolt.circle.fill")
                            .font(.headline)
                            .foregroundColor(.yellow)
                        
                        Text("Frequent size updates can cause performance issues. Debouncing limits how often updates propagate, reducing re-renders.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal)
                
                // Controls
                GroupBox("Controls") {
                    VStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Box Width: \(Int(boxWidth))pt")
                                .font(.caption)
                            Slider(value: $boxWidth, in: 100...350)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Debounce Interval: \(String(format: "%.2f", debounceInterval))s")
                                .font(.caption)
                            Slider(value: $debounceInterval, in: 0.05...0.5)
                        }
                        
                        HStack(spacing: 12) {
                            Button("Animate Size") {
                                isAnimating = true
                                animateSize()
                            }
                            .buttonStyle(.borderedProminent)
                            .disabled(isAnimating)
                            
                            Button("Reset Counter") {
                                counter.reset()
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                }
                .padding(.horizontal)
                
                // Comparison boxes
                HStack(spacing: 16) {
                    // Raw updates (no debounce)
                    VStack(spacing: 8) {
                        Text("Raw Updates")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.red.opacity(0.2))
                            .frame(width: boxWidth, height: 100)
                            .overlay(
                                Text("\(Int(rawSize.width))×\(Int(rawSize.height))")
                                    .font(.system(.caption, design: .monospaced))
                            )
                            .background(
                                GeometryReader { geo in
                                    Color.clear
                                        .onChange(of: geo.size) { _, newSize in
                                            rawSize = newSize
                                            counter.rawUpdates += 1
                                        }
                                        .onAppear { rawSize = geo.size }
                                }
                            )
                        
                        Text("Updates: \(counter.rawUpdates)")
                            .font(.system(.caption, design: .monospaced))
                            .foregroundColor(.red)
                    }
                    
                    // Debounced updates
                    VStack(spacing: 8) {
                        Text("Debounced")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        DebouncedSizeReader(size: $debouncedSize, debounceInterval: debounceInterval) {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.green.opacity(0.2))
                                .frame(width: boxWidth, height: 100)
                                .overlay(
                                    Text("\(Int(debouncedSize.width))×\(Int(debouncedSize.height))")
                                        .font(.system(.caption, design: .monospaced))
                                )
                        }
                        .onChange(of: debouncedSize) { _, _ in
                            counter.debouncedUpdates += 1
                        }
                        
                        Text("Updates: \(counter.debouncedUpdates)")
                            .font(.system(.caption, design: .monospaced))
                            .foregroundColor(.green)
                    }
                }
                .padding(.horizontal)
                .animation(.easeInOut(duration: 0.3), value: boxWidth)
                
                // Stats
                GroupBox("📊 Statistics") {
                    VStack(spacing: 12) {
                        HStack {
                            Text("Raw Updates")
                            Spacer()
                            Text("\(counter.rawUpdates)")
                                .font(.system(.body, design: .monospaced))
                                .foregroundColor(.red)
                        }
                        
                        HStack {
                            Text("Debounced Updates")
                            Spacer()
                            Text("\(counter.debouncedUpdates)")
                                .font(.system(.body, design: .monospaced))
                                .foregroundColor(.green)
                        }
                        
                        Divider()
                        
                        HStack {
                            Text("Updates Saved")
                            Spacer()
                            Text("\(max(0, counter.rawUpdates - counter.debouncedUpdates))")
                                .font(.system(.body, design: .monospaced))
                                .fontWeight(.bold)
                                .foregroundColor(.blue)
                        }
                        
                        if counter.rawUpdates > 0 {
                            let savings = Double(counter.rawUpdates - counter.debouncedUpdates) / Double(counter.rawUpdates) * 100
                            Text("Efficiency: \(String(format: "%.1f", max(0, savings)))% fewer updates")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding(.horizontal)
                
                // Best practices
                GroupBox("💡 Best Practices") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("• Use debouncing for frequently changing sizes")
                        Text("• Avoid state updates during layout passes")
                        Text("• Use PreferenceKey (deferred after layout)")
                        Text("• Profile with Instruments to find bottlenecks")
                        Text("• Consider using equatable views")
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .navigationTitle("Debounced Updates")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func animateSize() {
        let originalWidth = boxWidth
        let targetWidth: CGFloat = boxWidth < 225 ? 300 : 150
        
        // Animate to target
        withAnimation(.easeInOut(duration: 1)) {
            boxWidth = targetWidth
        }
        
        // Animate back
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            withAnimation(.easeInOut(duration: 1)) {
                boxWidth = originalWidth
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                isAnimating = false
            }
        }
    }
}

#Preview {
    NavigationStack {
        DebouncedSizeDemo()
    }
}
