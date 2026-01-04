import SwiftUI

struct TimerView: View {
    @EnvironmentObject var manager: TimerManager
    
    // We need a way to close the window from inside the view
    var closeAction: () -> Void
    
    var body: some View {
        VStack(spacing: 15) {
            // Header: Drag handle + Close Button
            HStack {
                Spacer()
                Button(action: closeAction) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                }
                .buttonStyle(.plain)
            }
            
            // Time Display
            Text(manager.timeString)
                .font(.system(size: 50, weight: .thin))
                .monospacedDigit()
                .contentShape(Rectangle()) // Makes the text clickable area solid
            
            // Controls
            HStack(spacing: 20) {
                Button(action: {
                    if manager.status == .running {
                        manager.pause()
                    } else {
                        manager.start()
                    }
                }) {
                    Image(systemName: manager.status == .running ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 35))
                }
                .buttonStyle(.plain)
                
                Button(action: manager.reset) {
                    Image(systemName: "arrow.clockwise.circle")
                        .font(.system(size: 35))
                }
                .buttonStyle(.plain)
                
                SettingsLink {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 18))
                        .foregroundColor(.gray)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(20)
        .background(.ultraThinMaterial) // Glass effect background
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.2), lineWidth: 1)
        )
        // This makes the whole background draggable
        .edgesIgnoringSafeArea(.all)
    }
}
