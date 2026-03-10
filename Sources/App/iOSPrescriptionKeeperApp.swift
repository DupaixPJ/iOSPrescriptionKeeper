import SwiftUI
import SwiftData

@main
struct iOSPrescriptionKeeperApp: App {
  private let container = AppContainer.shared

  var body: some Scene {
    WindowGroup {
      ContentView()
        .modelContainer(container.persistence.container)
        .environment(container.navigator)
        .environment(container)
    }
  }
}
