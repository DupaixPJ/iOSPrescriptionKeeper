import Foundation

@Observable
@MainActor
final class PersonListViewModel {
  var persons: [Person] = []
  var isLoading = false
  var errorMessage: String?

  private let repository: PersonRepository

  init(repository: PersonRepository) {
    self.repository = repository
  }

  func load() {
    isLoading = true
    do {
      persons = try repository.fetchAll()
    } catch {
      errorMessage = error.localizedDescription
    }
    isLoading = false
  }

  func delete(person: Person) {
    do {
      try repository.delete(id: person.id)
      persons.removeAll { $0.id == person.id }
    } catch {
      errorMessage = error.localizedDescription
    }
  }
}
