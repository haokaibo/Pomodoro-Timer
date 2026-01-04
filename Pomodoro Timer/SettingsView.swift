import SwiftUI

struct SettingsView: View {
    @AppStorage("focusDuration") var focusDuration: Int = 1500
    
    var body: some View {
        Form {
            Picker("Focus Duration", selection: $focusDuration) {
                Text("15 Minutes").tag(900)
                Text("25 Minutes").tag(1500)
                Text("45 Minutes").tag(2700)
                Text("60 Minutes").tag(3600)
            }
            .pickerStyle(.menu)
            
            Text("Changes apply to the next session.")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(width: 300)
    }
}
