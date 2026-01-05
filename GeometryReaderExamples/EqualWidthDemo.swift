import SwiftUI

// MARK: - Equal Width Preference Key
struct EqualWidthPreferenceKey: PreferenceKey {
    static var defaultValue: [CGFloat] = []
    
    static func reduce(value: inout [CGFloat], nextValue: () -> [CGFloat]) {
        value.append(contentsOf: nextValue())
    }
}

// MARK: - Environment Key for Equal Width
struct EqualWidthKey: EnvironmentKey {
    static let defaultValue: CGFloat = 0
}

extension EnvironmentValues {
    var equalWidth: CGFloat {
        get { self[EqualWidthKey.self] }
        set { self[EqualWidthKey.self] = newValue }
    }
}

// MARK: - Equal Width Container
struct EqualWidthHStack<Content: View>: View {
    let spacing: CGFloat
    let content: Content
    @State private var maxWidth: CGFloat = 0
    
    init(spacing: CGFloat = 12, @ViewBuilder content: () -> Content) {
        self.spacing = spacing
        self.content = content()
    }
    
    var body: some View {
        HStack(spacing: spacing) {
            content
        }
        .onPreferenceChange(EqualWidthPreferenceKey.self) { widths in
            maxWidth = widths.max() ?? 0
        }
        .environment(\.equalWidth, maxWidth)
    }
}

struct EqualWidthVStack<Content: View>: View {
    let spacing: CGFloat
    let content: Content
    @State private var maxWidth: CGFloat = 0
    
    init(spacing: CGFloat = 12, @ViewBuilder content: () -> Content) {
        self.spacing = spacing
        self.content = content()
    }
    
    var body: some View {
        VStack(spacing: spacing) {
            content
        }
        .onPreferenceChange(EqualWidthPreferenceKey.self) { widths in
            maxWidth = widths.max() ?? 0
        }
        .environment(\.equalWidth, maxWidth)
    }
}

// MARK: - Equal Width Button
struct EqualWidthButton: View {
    let title: String
    let icon: String?
    let action: () -> Void
    @Environment(\.equalWidth) var equalWidth
    
    init(_ title: String, icon: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon {
                    Image(systemName: icon)
                }
                Text(title)
            }
            .frame(minWidth: equalWidth > 0 ? equalWidth : nil)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .background(
            GeometryReader { geometry in
                Color.clear
                    .preference(
                        key: EqualWidthPreferenceKey.self,
                        value: [geometry.size.width]
                    )
            }
        )
        .buttonStyle(.borderedProminent)
    }
}

// MARK: - Demo View
struct EqualWidthDemo: View {
    @State private var selectedDemo = 0
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Problem Statement
                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("The Challenge", systemImage: "questionmark.circle.fill")
                            .font(.headline)
                            .foregroundColor(.blue)
                        
                        Text("Make multiple buttons share equal widths based on the widest one, without hardcoding sizes.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal)
                
                // Without Equal Width
                GroupBox("❌ Without Equal Width") {
                    VStack(spacing: 12) {
                        HStack(spacing: 12) {
                            Button("OK") { }
                                .buttonStyle(.borderedProminent)
                            
                            Button("Cancel") { }
                                .buttonStyle(.borderedProminent)
                            
                            Button("Save Changes") { }
                                .buttonStyle(.borderedProminent)
                        }
                        
                        Text("Buttons have different widths based on content")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal)
                
                // With Equal Width - Horizontal
                GroupBox("✅ With EqualWidthHStack") {
                    VStack(spacing: 12) {
                        EqualWidthHStack(spacing: 12) {
                            EqualWidthButton("OK") { }
                            EqualWidthButton("Cancel") { }
                            EqualWidthButton("Save Changes") { }
                        }
                        
                        Text("All buttons match the widest one!")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
                .padding(.horizontal)
                
                // With Equal Width - Vertical
                GroupBox("✅ With EqualWidthVStack") {
                    VStack(spacing: 12) {
                        EqualWidthVStack(spacing: 12) {
                            EqualWidthButton("Continue", icon: "arrow.right") { }
                            EqualWidthButton("Skip", icon: "forward") { }
                            EqualWidthButton("Learn More", icon: "book") { }
                        }
                        
                        Text("Works vertically too!")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
                .padding(.horizontal)
                
                // Real-world example: Dialog
                GroupBox("💡 Real-World: Dialog Buttons") {
                    VStack(spacing: 16) {
                        VStack(spacing: 8) {
                            Image(systemName: "trash.circle.fill")
                                .font(.system(size: 50))
                                .foregroundColor(.red)
                            
                            Text("Delete Item?")
                                .font(.headline)
                            
                            Text("This action cannot be undone.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        EqualWidthVStack(spacing: 12) {
                            EqualWidthButton("Delete", icon: "trash") { }
                                .tint(.red)
                            EqualWidthButton("Keep Item", icon: "checkmark") { }
                                .tint(.gray)
                        }
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
                }
                .padding(.horizontal)
                
                // How it works
                GroupBox("🔧 How It Works") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("1. Each button reports its width via PreferenceKey")
                        Text("2. Container collects all widths")
                        Text("3. Maximum width is set in Environment")
                        Text("4. All buttons read and apply the max width")
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .navigationTitle("Equal Width")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        EqualWidthDemo()
    }
}
