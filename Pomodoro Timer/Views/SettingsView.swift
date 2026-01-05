import SwiftUI

struct SettingsView: View {
    @Environment(TimerManager.self) var manager
    
    private enum SettingsConfig {
        static let maxMinutes = 120
        static let maxSeconds = 59
        static let minuteRange = 0..<121
        static let secondRange = 0..<60
        static let presetMinColumnWidth: CGFloat = 80
        static let presetHeight: CGFloat = 60
    }
    
    // Formatter for macOS input
    private var numberFormatter: NumberFormatter {
        let formatter = NumberFormatter()
        formatter.numberStyle = .none
        formatter.minimum = 0
        formatter.maximum = NSNumber(value: SettingsConfig.maxMinutes)
        return formatter
    }
    
    // Presets List
    let presets = [
        ("Short", 5),
        ("Long", 15),
        ("Standard", 25),
        ("HalfHour", 30),
        ("Extended", 45),
        ("Hour", 60)
    ]
    
    var body: some View {
        // 1. Create the Bindable wrapper here
        @Bindable var bindableManager = manager
        
        VStack {
            if PlatformConfig.isMacOS {
                macOSLayout($bindableManager)
                    .padding()
                    .frame(width: UIConfig.SettingsView.width, height: UIConfig.SettingsView.height)
            } else {
                iOSLayout($bindableManager)
            }
        }
        .navigationTitle("Timer Settings")
        #if os(iOS)
        .if(PlatformConfig.isIOS) { view in
            view.navigationBarTitleDisplayMode(.inline)
        }
        #endif
    }
    
    // MARK: - Subviews
    
    func macOSLayout(_ bindableManager: Bindable<TimerManager>) -> some View {
        VStack(spacing: 20) {
            GroupBox(label: Label("Focus Duration", systemImage: "timer").bold()) {
                Grid(alignment: .leading, horizontalSpacing: 15, verticalSpacing: 12) {
                    GridRow {
                        Text("Minutes").foregroundColor(.secondary).gridColumnAlignment(.trailing)
                        HStack(spacing: 5) {
                            // Use bindableManager for bindings
                            TextField("0", value: bindableManager.settingsMinutes, formatter: numberFormatter)
                                .textFieldStyle(.roundedBorder).frame(width: 60).multilineTextAlignment(.center)
                            Stepper("", value: bindableManager.settingsMinutes, in: 0...SettingsConfig.maxMinutes).labelsHidden()
                            Text("min").font(.caption).foregroundColor(.secondary)
                        }
                    }
                    GridRow {
                        Text("Seconds").foregroundColor(.secondary)
                        HStack(spacing: 5) {
                            TextField("0", value: bindableManager.settingsSeconds, formatter: numberFormatter)
                                .textFieldStyle(.roundedBorder).frame(width: 60).multilineTextAlignment(.center)
                            Stepper("", value: bindableManager.settingsSeconds, in: 0...SettingsConfig.maxSeconds).labelsHidden()
                            Text("sec").font(.caption).foregroundColor(.secondary)
                        }
                    }
                }
                .padding()
            }
            
            GroupBox(label: Label("Quick Presets", systemImage: "bolt.fill").bold()) {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: SettingsConfig.presetMinColumnWidth))], spacing: 10) {
                    ForEach(presets, id: \.0) { preset in
                        let isSelected = isPresetSelected(preset.1)
                        Button(action: {
                            applyPreset(preset.1, animated: false)
                        }) {
                            Text("\(preset.1) min").frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .tint(isSelected ? .blue : nil)
                        .controlSize(.regular)
                    }
                }
                .padding(10)
            }
            
            HStack {
                Image(systemName: "info.circle")
                Text("Changes apply immediately if the timer is stopped.")
            }
            .font(.caption)
            .foregroundColor(.secondary)
            
            Spacer()
        }
    }
    
    
    func iOSLayout(_ bindableManager: Bindable<TimerManager>) -> some View {
        GeometryReader { geo in
            let isLandscape = geo.size.width > geo.size.height
            
            Form {
                if isLandscape {
                    // ===========================================
                    // LANDSCAPE: COMPACT LAYOUT (No Scrollbar)
                    // ===========================================
                    
                    // Row 1: Time & Pickers
                    // Note: Section Header removed to save vertical space
                    Section {
                        HStack(spacing: 0) {
                            // Left: Current Duration (35% Width)
                            VStack {
                                Spacer()
                                HeaderView()
                                Spacer()
                            }
                            .frame(width: geo.size.width * 0.35)
                            
                            Divider()
                            
                            // Right: Custom Time Pickers (Remaining Width)
                            // Pass bindableManager to PickerView
                            PickerView(bindableManager)
                                .frame(height: 100) // Reduced height for landscape
                        }
                    }
                    
                    // Row 2: Presets
                    // Note: Section Header removed to save vertical space
                    Section {
                        PresetsGrid
                    }
                    
                } else {
                    // ===========================================
                    // PORTRAIT LAYOUT (Standard)
                    // ===========================================
                    Section {
                        HeaderView()
                            .padding(.vertical, 10)
                    }
                    .listRowBackground(Color.clear)
                    
                    Section(header: Text("Custom Time")) {
                        PickerView(bindableManager)
                            .frame(height: 140)
                    }
                    
                    Section(header: Text("Quick Presets")) {
                        PresetsGrid
                    }
                    
                    FooterSection
                }
            }
            // 1. THIS HIDES THE SCROLL BAR VISUALLY
            .scrollIndicators(.hidden)
        }
    }
    
    // --- REUSABLE COMPONENTS FOR iOS ---
    
    // 1. Header (Current Duration)
    @ViewBuilder
    func HeaderView() -> some View {
        VStack(spacing: 4) {
            Text("\(manager.settingsMinutes):\(String(format: "%02d", manager.settingsSeconds))")
                .font(.system(size: 42, weight: .bold, design: .rounded))
                .foregroundColor(.primary)
                .monospacedDigit()
            
            Text("Current Duration")
                .font(.caption)
                .foregroundColor(.secondary)
                .textCase(.uppercase)
        }
        .frame(maxWidth: .infinity)
    }
    
    // 2. Wheel Pickers
    @ViewBuilder
    func PickerView(_ bindableManager: Bindable<TimerManager>) -> some View {
        HStack(spacing: 0) {
            // Use bindableManager for bindings
            Picker("Minutes", selection: bindableManager.settingsMinutes) {
                ForEach(SettingsConfig.minuteRange, id: \.self) { min in Text("\(min) min").tag(min) }
            }
            .frame(maxWidth: .infinity)
            .clipped()
            #if os(iOS)
            .pickerStyle(.wheel)
            #endif
            
            Picker("Seconds", selection: bindableManager.settingsSeconds) {
                ForEach(SettingsConfig.secondRange, id: \.self) { sec in Text("\(sec) sec").tag(sec) }
            }
            .frame(maxWidth: .infinity)
            .clipped()
            #if os(iOS)
            .pickerStyle(.wheel)
            #endif
        }
    }
    
    // 3. Presets Grid
    @ViewBuilder
    var PresetsGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: SettingsConfig.presetMinColumnWidth))], spacing: 12) {
            ForEach(presets, id: \.0) { preset in
                Button(action: {
                    applyPreset(preset.1, animated: true)
                }) {
                    VStack(spacing: 2) {
                        Text("\(preset.1)")
                            .font(.title3)
                            .fontWeight(.semibold)
                        Text("min")
                            .font(.caption2)
                            .textCase(.uppercase)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: SettingsConfig.presetHeight)
                    .background({
                        if isPresetSelected(preset.1) {
                            Color.blue
                        } else {
                            #if os(iOS)
                            Color(uiColor: .systemGray5)
                            #else
                            Color.gray.opacity(0.2)
                            #endif
                        }
                    }())
                    .foregroundColor(isPresetSelected(preset.1) ? .white : .primary)
                    .cornerRadius(10)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 8)
    }
    
    private func isPresetSelected(_ minutes: Int) -> Bool {
        manager.settingsMinutes == minutes && manager.settingsSeconds == 0
    }
    
    private func applyPreset(_ minutes: Int, animated: Bool) {
        let update = {
            manager.settingsMinutes = minutes
            manager.settingsSeconds = 0
        }
        if animated {
            withAnimation {
                update()
            }
        } else {
            update()
        }
    }
    
    @ViewBuilder
    var FooterSection: some View {
        Section {
        } footer: {
            Text("Changes are applied immediately if the timer is stopped.")
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
        }
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
            .environment(TimerManager())
    }
}
