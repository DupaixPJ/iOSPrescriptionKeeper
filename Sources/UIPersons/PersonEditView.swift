import SwiftUI

struct PersonEditView: View {
  @Environment(AppNavigator.self) private var navigator
  @State private var viewModel: PersonEditViewModel
  @State private var showDatePicker = false

  init(viewModel: PersonEditViewModel) {
    _viewModel = State(initialValue: viewModel)
  }

  var body: some View {
    Form {
      Section("Name") {
        TextField("First Name", text: $viewModel.firstName)
        TextField("Last Name", text: $viewModel.lastName)
      }

      Section("Details") {
        TextField("Relationship (e.g. Self, Spouse, Child)", text: $viewModel.relationship)

        if let dob = viewModel.dateOfBirth {
          HStack {
            Text("Date of Birth")
            Spacer()
            Text(dob.formatted(date: .abbreviated, time: .omitted))
              .foregroundStyle(.secondary)
          }
          .contentShape(Rectangle())
          .onTapGesture { showDatePicker.toggle() }
          if showDatePicker {
            DatePicker("", selection: Binding(
              get: { viewModel.dateOfBirth ?? Date() },
              set: { viewModel.dateOfBirth = $0 }
            ), displayedComponents: .date)
            .datePickerStyle(.graphical)
          }
          Button("Clear Date", role: .destructive) {
            viewModel.dateOfBirth = nil
          }
        } else {
          Button("Add Date of Birth") {
            viewModel.dateOfBirth = Date()
            showDatePicker = true
          }
        }
      }

      Section {
        PrimaryButton(title: "Save", action: viewModel.save, isEnabled: viewModel.canSave && !viewModel.isSaving)
      }
      .listRowBackground(Color.clear)
      .listRowInsets(.init())
    }
    .navigationTitle(viewModel.firstName.isEmpty ? "Add Person" : "Edit Person")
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
