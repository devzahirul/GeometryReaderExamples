import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Pattern 1: Preference Key Bridge") {
                    NavigationLink("Size Measurement Demo") {
                        SizeMeasurementDemo()
                    }
                    NavigationLink("Size Reader Component") {
                        SizeReaderDemo()
                    }
                }
                
                Section("Pattern 2: Coordinate Spaces") {
                    NavigationLink("Parallax Scroll View") {
                        ParallaxScrollDemo()
                    }
                    NavigationLink("Scroll Offset Tracking") {
                        ScrollOffsetDemo()
                    }
                }
                
                Section("Pattern 3: Adaptive Layouts") {
                    NavigationLink("Adaptive Card Layout") {
                        AdaptiveCardDemo()
                    }
                }
                
                Section("Pattern 4: Equal Width") {
                    NavigationLink("Equal Width Buttons") {
                        EqualWidthDemo()
                    }
                }
                
                Section("Pattern 5: Sticky Headers") {
                    NavigationLink("Sticky Header ScrollView") {
                        StickyHeaderDemo()
                    }
                }
                
                Section("Pattern 6: Aspect Ratio") {
                    NavigationLink("Aspect Ratio Container") {
                        AspectRatioDemo()
                    }
                }
                
                Section("Bonus: Performance") {
                    NavigationLink("Debounced Size Reader") {
                        DebouncedSizeDemo()
                    }
                }
            }
            .navigationTitle("GeometryReader Patterns")
        }
    }
}

#Preview {
    ContentView()
}
