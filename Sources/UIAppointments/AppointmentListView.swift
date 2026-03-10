import SwiftUI

struct AppointmentListView: View {
  @Environment(AppNavigator.self) private var navigator
  let personId: String
  @State private var appointments: [Appointment] = []
  @State private var isLoading = true

  private let repository: AppointmentRepository

  init(personId: String, repository: AppointmentRepository) {
    self.personId = personId
    self.repository = repository
  }

  var body: some View {
    Group {
      if isLoading {
        LoadingView()
      } else if appointments.isEmpty {
        EmptyStateView(message: "No appointments.\nTap + to add.")
      } else {
        List {
          ForEach(appointments) { appointment in
            AppointmentRowView(appointment: appointment)
              .contentShape(Rectangle())
              .onTapGesture {
                navigator.navigate(to: .appointmentEdit(personId: personId, appointmentId: appointment.id))
              }
          }
          .onDelete { offsets in
            offsets.forEach { index in
              try? repository.delete(id: appointments[index].id)
              appointments.remove(at: index)
            }
          }
        }
        .listStyle(.insetGrouped)
      }
    }
    .navigationTitle("Appointments")
    .toolbar {
      ToolbarItem(placement: .navigationBarTrailing) {
        Button {
          navigator.navigate(to: .appointmentEdit(personId: personId, appointmentId: nil))
        } label: {
          Image(systemName: "plus")
        }
      }
    }
    .onAppear { load() }
  }

  private func load() {
    appointments = (try? repository.fetchAll(personId: personId)) ?? []
    isLoading = false
  }
}

private struct AppointmentRowView: View {
  let appointment: Appointment

  var body: some View {
    VStack(alignment: .leading, spacing: 2) {
      Text(appointment.appointmentType.rawValue)
        .font(.headline)
      Text(appointment.providerName)
        .font(.subheadline)
      if let dt = appointment.dateTime {
        Text(dt.formatted(date: .abbreviated, time: .shortened))
          .font(.caption)
          .foregroundStyle(.secondary)
      }
    }
    .padding(.vertical, 4)
  }
}
