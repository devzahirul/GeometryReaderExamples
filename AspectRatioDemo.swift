import SwiftUI

// MARK: - Aspect Ratio Container
struct AspectRatioContainer<Content: View>: View {
    let aspectRatio: CGFloat
    let content: Content
    
    init(
        aspectRatio: CGFloat,
        @ViewBuilder content: () -> Content
    ) {
        self.aspectRatio = aspectRatio
        self.content = content()
    }
    
    var body: some View {
        GeometryReader { geometry in
            let size = calculateSize(in: geometry.size)
            
            content
                .frame(width: size.width, height: size.height)
                .position(
                    x: geometry.size.width / 2,
                    y: geometry.size.height / 2
                )
        }
    }
    
    private func calculateSize(in availableSize: CGSize) -> CGSize {
        let availableAspect = availableSize.width / availableSize.height
        
        if availableAspect > aspectRatio {
            // Container is wider than needed
            let height = availableSize.height
            let width = height * aspectRatio
            return CGSize(width: width, height: height)
        } else {
            // Container is taller than needed
            let width = availableSize.width
            let height = width / aspectRatio
            return CGSize(width: width, height: height)
        }
    }
}

// MARK: - Demo View
struct AspectRatioDemo: View {
    @State private var selectedRatio: AspectRatioOption = .sixteenNine
    @State private var containerHeight: CGFloat = 300
    
    enum AspectRatioOption: String, CaseIterable {
        case oneOne = "1:1"
        case fourThree = "4:3"
        case sixteenNine = "16:9"
        case twentyOneNine = "21:9"
        
        var value: CGFloat {
            switch self {
            case .oneOne: return 1
            case .fourThree: return 4/3
            case .sixteenNine: return 16/9
            case .twentyOneNine: return 21/9
            }
        }
        
        var description: String {
            switch self {
            case .oneOne: return "Square (Instagram)"
            case .fourThree: return "Standard Photo"
            case .sixteenNine: return "Widescreen Video"
            case .twentyOneNine: return "Ultra-wide Cinema"
            }
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Controls
            VStack(spacing: 16) {
                // Aspect ratio picker
                VStack(alignment: .leading, spacing: 8) {
                    Text("Aspect Ratio")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Picker("Aspect Ratio", selection: $selectedRatio) {
                        ForEach(AspectRatioOption.allCases, id: \.self) { option in
                            Text(option.rawValue).tag(option)
                        }
                    }
                    .pickerStyle(.segmented)
                    
                    Text(selectedRatio.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                // Container height slider
                VStack(alignment: .leading, spacing: 8) {
                    Text("Container Height: \(Int(containerHeight))pt")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Slider(value: $containerHeight, in: 150...500)
                }
            }
            .padding()
            .background(Color(.systemBackground))
            
            // Demo area
            VStack(spacing: 16) {
                Text("Resize to see content maintain aspect ratio")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                // Container with aspect ratio content
                AspectRatioContainer(aspectRatio: selectedRatio.value) {
                    ZStack {
                        // Background gradient
                        LinearGradient(
                            colors: [.blue, .purple, .pink],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        
                        // Content overlay
                        VStack(spacing: 12) {
                            Image(systemName: "play.circle.fill")
                                .font(.system(size: 50))
                                .foregroundColor(.white)
                            
                            Text(selectedRatio.rawValue)
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                            
                            Text("Aspect Ratio")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.8))
                        }
                        
                        // Corner indicators
                        VStack {
                            HStack {
                                CornerIndicator()
                                Spacer()
                                CornerIndicator()
                            }
                            Spacer()
                            HStack {
                                CornerIndicator()
                                Spacer()
                                CornerIndicator()
                            }
                        }
                        .padding(8)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .frame(height: containerHeight)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.gray.opacity(0.3), style: StrokeStyle(lineWidth: 2, dash: [5]))
                )
                .padding()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemGroupedBackground))
            
            // Info box
            GroupBox("💡 How It Works") {
                VStack(alignment: .leading, spacing: 8) {
                    Text("1. GeometryReader gets available size")
                    Text("2. Calculate largest size that fits with given aspect ratio")
                    Text("3. Center content within available space")
                    Text("4. Content always maintains exact ratio")
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
            .padding()
        }
        .navigationTitle("Aspect Ratio")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct CornerIndicator: View {
    var body: some View {
        Circle()
            .fill(Color.white)
            .frame(width: 8, height: 8)
            .shadow(radius: 2)
    }
}

#Preview {
    NavigationStack {
        AspectRatioDemo()
    }
}
