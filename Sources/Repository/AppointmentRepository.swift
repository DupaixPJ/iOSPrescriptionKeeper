import SwiftData
import Foundation

@MainActor
final class AppointmentRepository {
  private let context: ModelContext

  init(context: ModelContext) {
    self.context = context
  }

  func fetchAll(personId: String) throws -> [Appointment] {
    let descriptor = FetchDescriptor<AppointmentRecord>(
      predicate: #Predicate { $0.personId == personId },
      sortBy: [SortDescriptor(\.dateTime, order: .reverse)]
    )
    return try context.fetch(descriptor).map { $0.toDomain() }
  }

  func fetch(id: String) throws -> Appointment? {
    var descriptor = FetchDescriptor<AppointmentRecord>(predicate: #Predicate { $0.id == id })
    descriptor.fetchLimit = 1
    return try context.fetch(descriptor).first?.toDomain()
  }

  func save(_ appointment: Appointment) throws {
    if let existing = try findRecord(id: appointment.id) {
      appointment.update(record: existing)
    } else {
      context.insert(appointment.toRecord())
    }
    try context.save()
  }

  func delete(id: String) throws {
    if let record = try findRecord(id: id) {
      context.delete(record)
      try context.save()
    }
  }

  private func findRecord(id: String) throws -> AppointmentRecord? {
    var descriptor = FetchDescriptor<AppointmentRecord>(predicate: #Predicate { $0.id == id })
    descriptor.fetchLimit = 1
    return try context.fetch(descriptor).first
  }
}
