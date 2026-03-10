import SwiftUI

struct PrescriptionEditView: View {
  @Environment(AppNavigator.self) private var navigator
  @State private var viewModel: PrescriptionEditViewModel

  init(viewModel: PrescriptionEditViewModel) {
    _viewModel = State(initialValue: viewModel)
  }

  var body: some View {
    Form {
      Section("Medication") {
        VStack(alignment: .leading, spacing: 0) {
          TextField("Medication Name", text: $viewModel.medicationName)
            .onChange(of: viewModel.medicationName) { _, newValue in
              viewModel.onMedicationNameChanged(newValue)
            }
          if viewModel.isSearching {
            HStack {
              ProgressView()
                .scaleEffect(0.7)
              Text("Searching…")
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            .padding(.top, 4)
          }
          if !viewModel.drugSuggestions.isEmpty {
            Divider().padding(.top, 4)
            ForEach(viewModel.drugSuggestions) { suggestion in
              Button(suggestion.name) {
                viewModel.selectDrug(suggestion)
              }
              .font(.subheadline)
              .foregroundStyle(.primary)
              .padding(.vertical, 6)
              Divider()
            }
          }
        }
        TextField("Dosage (e.g. 10mg)", text: $viewModel.dosage)
        TextField("Frequency (e.g. Once daily)", text: $viewModel.frequency)
      }

      Section("Prescriber") {
        TextField("Doctor", text: $viewModel.doctor)
        TextField("Pharmacy", text: $viewModel.pharmacy)
        Stepper("Refills remaining: \(viewModel.refillsRemaining)",
                value: $viewModel.refillsRemaining, in: 0...99)
      }

      Section("Dates") {
        OptionalDateRow(label: "Start Date", date: $viewModel.startDate)
        OptionalDateRow(label: "End Date", date: $viewModel.endDate)
      }

      Section {
        Toggle("Active", isOn: $viewModel.isActive)
      }

      Section {
        PrimaryButton(title: "Save", action: viewModel.save,
                      isEnabled: viewModel.canSave && !viewModel.isSaving)
      }
      .listRowBackground(Color.clear)
      .listRowInsets(.init())
    }
    .navigationTitle(viewModel.medicationName.isEmpty ? "Add Prescription" : "Edit Prescription")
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

private struct OptionalDateRow: View {
  let label: String
  @Binding var date: Date?
  @State private var showPicker = false

  var body: some View {
    VStack(alignment: .leading) {
      HStack {
        Text(label)
        Spacer()
        if let d = date {
          Text(d.formatted(date: .abbreviated, time: .omitted))
            .foregroundStyle(.secondary)
          Button { date = nil } label: {
            Image(systemName: "xmark.circle.fill")
              .foregroundStyle(.secondary)
          }
          .buttonStyle(.plain)
        } else {
          Button("Set") { date = Date(); showPicker = true }
            .font(.subheadline)
        }
      }
      .contentShape(Rectangle())
      .onTapGesture { if date != nil { showPicker.toggle() } }

      if showPicker, let _ = date {
        DatePicker("", selection: Binding(get: { date ?? Date() }, set: { date = $0 }),
                   displayedComponents: .date)
        .datePickerStyle(.graphical)
      }
    }
  }
}
