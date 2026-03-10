import SwiftData
import Foundation

@MainActor
final class PersistenceController {
  static let shared = PersistenceController()

  let container: ModelContainer

  init() {
    let schema = Schema([
      PersonRecord.self,
      PrescriptionRecord.self,
      AppointmentRecord.self,
      DrugInteractionRecord.self,
    ])
    let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
    do {
      container = try ModelContainer(for: schema, configurations: config)
    } catch {
      fatalError("Failed to create ModelContainer: \(error)")
    }
  }
}
