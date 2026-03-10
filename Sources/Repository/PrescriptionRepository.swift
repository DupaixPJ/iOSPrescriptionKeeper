import SwiftData
import Foundation

@MainActor
final class PrescriptionRepository {
  private let context: ModelContext

  init(context: ModelContext) {
    self.context = context
  }

  func fetchAll(personId: String) throws -> [Prescription] {
    let descriptor = FetchDescriptor<PrescriptionRecord>(
      predicate: #Predicate { $0.personId == personId },
      sortBy: [SortDescriptor(\.medicationName)]
    )
    return try context.fetch(descriptor).map { $0.toDomain() }
  }

  func fetchActive(personId: String) throws -> [Prescription] {
    let descriptor = FetchDescriptor<PrescriptionRecord>(
      predicate: #Predicate { $0.personId == personId && $0.isActive },
      sortBy: [SortDescriptor(\.medicationName)]
    )
    return try context.fetch(descriptor).map { $0.toDomain() }
  }

  func fetch(id: String) throws -> Prescription? {
    var descriptor = FetchDescriptor<PrescriptionRecord>(predicate: #Predicate { $0.id == id })
    descriptor.fetchLimit = 1
    return try context.fetch(descriptor).first?.toDomain()
  }

  func save(_ prescription: Prescription) throws {
    if let existing = try findRecord(id: prescription.id) {
      prescription.update(record: existing)
    } else {
      context.insert(prescription.toRecord())
    }
    try context.save()
  }

  func delete(id: String) throws {
    if let record = try findRecord(id: id) {
      context.delete(record)
      try context.save()
    }
  }

  private func findRecord(id: String) throws -> PrescriptionRecord? {
    var descriptor = FetchDescriptor<PrescriptionRecord>(predicate: #Predicate { $0.id == id })
    descriptor.fetchLimit = 1
    return try context.fetch(descriptor).first
  }
}
