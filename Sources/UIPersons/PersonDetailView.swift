import SwiftUI

struct PersonDetailView: View {
  @Environment(AppNavigator.self) private var navigator
  let personId: String
  @State private var person: Person?
  @State private var isLoading = true

  private let personRepository: PersonRepository

  init(personId: String, personRepository: PersonRepository) {
    self.personId = personId
    self.personRepository = personRepository
  }

  var body: some View {
    Group {
      if isLoading {
        LoadingView()
      } else if let person {
        ScrollView {
          VStack(alignment: .leading, spacing: 16) {
            // Header card
            VStack(alignment: .leading, spacing: 4) {
              Text(person.fullName)
                .font(.title2.bold())
              Text(person.relationship)
                .font(.subheadline)
                .foregroundStyle(.secondary)
              if let dob = person.dateOfBirth {
                Text(dob.formatted(date: .abbreviated, time: .omitted))
                  .font(.subheadline)
                  .foregroundStyle(.secondary)
              }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.pkSurface, in: RoundedRectangle(cornerRadius: 12))

            // Navigation actions
            VStack(spacing: 12) {
              PrimaryButton(title: "Prescriptions") {
                navigator.navigate(to: .prescriptionList(personId: person.id))
              }
              PrimaryButton(title: "Appointments") {
                navigator.navigate(to: .appointmentList(personId: person.id))
              }
              SecondaryButton(title: "Drug Interactions") {
                navigator.navigate(to: .interactions(personId: person.id))
              }
            }
          }
          .padding()
        }
        .background(Color.pkBackground)
      }
    }
    .navigationTitle(person?.fullName ?? "")
    .navigationBarTitleDisplayMode(.inline)
    .toolbar {
      ToolbarItem(placement: .navigationBarTrailing) {
        Button("Edit") {
          navigator.navigate(to: .personEdit(personId: personId))
        }
      }
    }
    .onAppear { loadPerson() }
  }

  private func loadPerson() {
    person = try? personRepository.fetch(id: personId)
    isLoading = false
  }
}
