import SwiftUI

struct ContentView: View {
  @Environment(AppNavigator.self) private var navigator
  @Environment(AppContainer.self) private var container

  var body: some View {
    @Bindable var nav = navigator
    NavigationStack(path: $nav.path) {
      PersonListView(
        viewModel: PersonListViewModel(repository: container.personRepository)
      )
      .navigationDestination(for: AppRoute.self) { route in
        destination(for: route)
      }
    }
  }

  @ViewBuilder
  private func destination(for route: AppRoute) -> some View {
    switch route {
    case .personList:
      PersonListView(
        viewModel: PersonListViewModel(repository: container.personRepository)
      )

    case .personDetail(let personId):
      PersonDetailView(
        personId: personId,
        personRepository: container.personRepository
      )

    case .personEdit(let personId):
      PersonEditView(
        viewModel: PersonEditViewModel(
          repository: container.personRepository,
          personId: personId
        )
      )

    case .prescriptionList(let personId):
      PrescriptionListView(
        personId: personId,
        repository: container.prescriptionRepository
      )

    case .prescriptionEdit(let personId, let prescriptionId):
      PrescriptionEditView(
        viewModel: PrescriptionEditViewModel(
          prescriptionRepository: container.prescriptionRepository,
          interactionRepository: container.drugInteractionRepository,
          personId: personId,
          prescriptionId: prescriptionId
        )
      )

    case .appointmentList(let personId):
      AppointmentListView(
        personId: personId,
        repository: container.appointmentRepository
      )

    case .appointmentEdit(let personId, let appointmentId):
      AppointmentEditView(
        personId: personId,
        appointmentId: appointmentId,
        repository: container.appointmentRepository
      )

    case .interactions(let personId):
      InteractionView(
        personId: personId,
        prescriptionRepository: container.prescriptionRepository,
        interactionRepository: container.drugInteractionRepository
      )
    }
  }
}
