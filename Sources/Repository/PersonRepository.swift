import SwiftData
import Foundation

@MainActor
final class PersonRepository {
  private let context: ModelContext

  init(context: ModelContext) {
    self.context = context
  }

  func fetchAll() throws -> [Person] {
    let descriptor = FetchDescriptor<PersonRecord>(sortBy: [SortDescriptor(\.lastName), SortDescriptor(\.firstName)])
    return try context.fetch(descriptor).map { $0.toDomain() }
  }

  func fetch(id: String) throws -> Person? {
    var descriptor = FetchDescriptor<PersonRecord>(predicate: #Predicate { $0.id == id })
    descriptor.fetchLimit = 1
    return try context.fetch(descriptor).first?.toDomain()
  }

  func save(_ person: Person) throws {
    if let existing = try findRecord(id: person.id) {
      person.update(record: existing)
    } else {
      context.insert(person.toRecord())
    }
    try context.save()
  }

  func delete(id: String) throws {
    if let record = try findRecord(id: id) {
      context.delete(record)
      try context.save()
    }
  }

  private func findRecord(id: String) throws -> PersonRecord? {
    var descriptor = FetchDescriptor<PersonRecord>(predicate: #Predicate { $0.id == id })
    descriptor.fetchLimit = 1
    return try context.fetch(descriptor).first
  }
}
