import SwiftData
import Foundation

/// Replaces Hilt's SingletonComponent. Holds all long-lived dependencies.
@MainActor
final class AppContainer {
  static let shared = AppContainer()

  let persistence = PersistenceController.shared
  let rxNormClient = RxNormClient()
  let navigator = AppNavigator()

  lazy var personRepository = PersonRepository(context: persistence.container.mainContext)
  lazy var prescriptionRepository = PrescriptionRepository(context: persistence.container.mainContext)
  lazy var appointmentRepository = AppointmentRepository(context: persistence.container.mainContext)
  lazy var drugInteractionRepository = DrugInteractionRepository(
    context: persistence.container.mainContext,
    client: rxNormClient
  )
}
