import Foundation

@Observable
@MainActor
final class PersonEditViewModel {
  var firstName = ""
  var lastName = ""
  var dateOfBirth: Date? = nil
  var relationship = ""
  var isSaving = false
  var savedSuccessfully = false
  var errorMessage: String?

  private let repository: PersonRepository
  private let personId: String?

  init(repository: PersonRepository, personId: String?) {
    self.repository = repository
    self.personId = personId
    if let id = personId, let existing = try? repository.fetch(id: id) {
      firstName = existing.firstName
      lastName = existing.lastName
      dateOfBirth = existing.dateOfBirth
      relationship = existing.relationship
    }
  }

  var canSave: Bool { !firstName.trimmingCharacters(in: .whitespaces).isEmpty }

  func save() {
    guard canSave else { return }
    isSaving = true
    let person: Person
    if let id = personId {
      person = Person(id: id, firstName: firstName.trimmed, lastName: lastName.trimmed,
                      dateOfBirth: dateOfBirth, relationship: relationship.trimmed)
    } else {
      person = Person.create(firstName: firstName.trimmed, lastName: lastName.trimmed,
                             dateOfBirth: dateOfBirth, relationship: relationship.trimmed)
    }
    do {
      try repository.save(person)
      savedSuccessfully = true
    } catch {
      errorMessage = error.localizedDescription
    }
    isSaving = false
  }
}

private extension String {
  var trimmed: String { trimmingCharacters(in: .whitespaces) }
}
