import SwiftUI

@Observable
@MainActor
private final class AppointmentEditViewModel {
  var appointmentType: AppointmentType = .doctor
  var providerName = ""
  var location = ""
  var dateTime: Date? = nil
  var notes = ""
  var recurring = false
  var isSaving = false
  var savedSuccessfully = false
  var errorMessage: String?

  private let repository: AppointmentRepository
  private let personId: String
  private let appointmentId: String?

  init(repository: AppointmentRepository, personId: String, appointmentId: String?) {
    self.repository = repository
    self.personId = personId
    self.appointmentId = appointmentId
    if let id = appointmentId, let existing = try? repository.fetch(id: id) {
      appointmentType = existing.appointmentType
      providerName = existing.providerName
      location = existing.location
      dateTime = existing.dateTime
      notes = existing.notes
      recurring = existing.recurring
    }
  }

  var canSave: Bool { !providerName.trimmingCharacters(in: .whitespaces).isEmpty }

  func save() {
    guard canSave else { return }
    isSaving = true
    let appointment: Appointment
    if let id = appointmentId {
      appointment = Appointment(id: id, personId: personId, appointmentType: appointmentType,
                                providerName: providerName, location: location, dateTime: dateTime,
                                notes: notes, recurring: recurring)
    } else {
      appointment = Appointment.create(personId: personId, appointmentType: appointmentType,
                                       providerName: providerName, location: location,
                                       dateTime: dateTime, notes: notes, recurring: recurring)
    }
    do {
      try repository.save(appointment)
      savedSuccessfully = true
    } catch {
      errorMessage = error.localizedDescription
    }
    isSaving = false
  }
}

struct AppointmentEditView: View {
  @Environment(AppNavigator.self) private var navigator
  @State private var viewModel: AppointmentEditViewModel
  @State private var showDatePicker = false

  init(personId: String, appointmentId: String?, repository: AppointmentRepository) {
    _viewModel = State(initialValue: AppointmentEditViewModel(
      repository: repository, personId: personId, appointmentId: appointmentId))
  }

  var body: some View {
    Form {
      Section("Type & Provider") {
        Picker("Type", selection: $viewModel.appointmentType) {
          ForEach(AppointmentType.allCases, id: \.self) { type in
            Text(type.rawValue).tag(type)
          }
        }
        TextField("Provider Name", text: $viewModel.providerName)
        TextField("Location", text: $viewModel.location)
      }

      Section("Date & Time") {
        HStack {
          Text("Date & Time")
          Spacer()
          if let dt = viewModel.dateTime {
            Text(dt.formatted(date: .abbreviated, time: .shortened))
              .foregroundStyle(.secondary)
            Button { viewModel.dateTime = nil } label: {
              Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
          } else {
            Button("Set") { viewModel.dateTime = Date(); showDatePicker = true }
          }
        }
        if showDatePicker, viewModel.dateTime != nil {
          DatePicker("", selection: Binding(
            get: { viewModel.dateTime ?? Date() },
            set: { viewModel.dateTime = $0 }
          ))
          .datePickerStyle(.graphical)
        }
        Toggle("Recurring", isOn: $viewModel.recurring)
      }

      Section("Notes") {
        TextField("Notes", text: $viewModel.notes, axis: .vertical)
          .lineLimit(3...6)
      }

      Section {
        PrimaryButton(title: "Save", action: viewModel.save,
                      isEnabled: viewModel.canSave && !viewModel.isSaving)
      }
      .listRowBackground(Color.clear)
      .listRowInsets(.init())
    }
    .navigationTitle(viewModel.providerName.isEmpty ? "Add Appointment" : "Edit Appointment")
    .navigationBarTitleDisplayMode(.inline)
    .toolbar {
      ToolbarItem(placement: .navigationBarLeading) {
        Button("Cancel") { navigator.navigateUp() }
      }
    }
    .onChange(of: viewModel.savedSuccessfully) { _, saved in
      if saved { navigator.navigateUp() }
    }
    .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
      Button("OK") { viewModel.errorMessage = nil }
    } message: {
      Text(viewModel.errorMessage ?? "")
    }
  }
}
