import SwiftUI

struct PrescriptionListView: View {
  @Environment(AppNavigator.self) private var navigator
  let personId: String
  @State private var prescriptions: [Prescription] = []
  @State private var isLoading = true

  private let repository: PrescriptionRepository

  init(personId: String, repository: PrescriptionRepository) {
    self.personId = personId
    self.repository = repository
  }

  var body: some View {
    Group {
      if isLoading {
        LoadingView()
      } else if prescriptions.isEmpty {
        EmptyStateView(message: "No prescriptions.\nTap + to add.")
      } else {
        List {
          ForEach(prescriptions) { prescription in
            PrescriptionRowView(prescription: prescription)
              .contentShape(Rectangle())
              .onTapGesture {
                navigator.navigate(to: .prescriptionEdit(personId: personId, prescriptionId: prescription.id))
              }
          }
          .onDelete { offsets in
            offsets.forEach { index in
              try? repository.delete(id: prescriptions[index].id)
              prescriptions.remove(at: index)
            }
          }
        }
        .listStyle(.insetGrouped)
      }
    }
    .navigationTitle("Prescriptions")
    .toolbar {
      ToolbarItem(placement: .navigationBarTrailing) {
        Button {
          navigator.navigate(to: .prescriptionEdit(personId: personId, prescriptionId: nil))
        } label: {
          Image(systemName: "plus")
        }
      }
    }
    .onAppear { load() }
  }

  private func load() {
    prescriptions = (try? repository.fetchAll(personId: personId)) ?? []
    isLoading = false
  }
}

private struct PrescriptionRowView: View {
  let prescription: Prescription

  var body: some View {
    HStack {
      VStack(alignment: .leading, spacing: 2) {
        Text(prescription.medicationName)
          .font(.headline)
        Text("\(prescription.dosage) · \(prescription.frequency)")
          .font(.subheadline)
          .foregroundStyle(.secondary)
      }
      Spacer()
      if prescription.isActive {
        Text("Active")
          .font(.caption.bold())
          .padding(.horizontal, 8)
          .padding(.vertical, 3)
          .background(Color.pkPrimary.opacity(0.15), in: Capsule())
          .foregroundStyle(Color.pkPrimary)
      }
    }
    .padding(.vertical, 4)
  }
}
