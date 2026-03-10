import SwiftUI

@Observable
@MainActor
private final class InteractionViewModel {
  var interactions: [DrugInteraction] = []
  var isLoading = false
  var hasChecked = false
  var errorMessage: String?

  private let prescriptionRepository: PrescriptionRepository
  private let interactionRepository: DrugInteractionRepository
  private let personId: String

  init(prescriptionRepository: PrescriptionRepository,
       interactionRepository: DrugInteractionRepository,
       personId: String) {
    self.prescriptionRepository = prescriptionRepository
    self.interactionRepository = interactionRepository
    self.personId = personId
  }

  func checkInteractions() {
    isLoading = true
    Task {
      do {
        let prescriptions = try prescriptionRepository.fetchActive(personId: personId)
        let rxcuis = prescriptions.compactMap(\.rxcui)
        guard rxcuis.count >= 2 else {
          interactions = []
          hasChecked = true
          isLoading = false
          return
        }
        interactions = try await interactionRepository.getInteractions(rxcuis: rxcuis)
        hasChecked = true
      } catch {
        errorMessage = error.localizedDescription
      }
      isLoading = false
    }
  }
}

struct InteractionView: View {
  @Environment(AppNavigator.self) private var navigator
  @State private var viewModel: InteractionViewModel

  init(personId: String, prescriptionRepository: PrescriptionRepository,
       interactionRepository: DrugInteractionRepository) {
    _viewModel = State(initialValue: InteractionViewModel(
      prescriptionRepository: prescriptionRepository,
      interactionRepository: interactionRepository,
      personId: personId))
  }

  var body: some View {
    ScrollView {
      VStack(spacing: 16) {
        PrimaryButton(title: "Check Interactions",
                      action: viewModel.checkInteractions,
                      isEnabled: !viewModel.isLoading)
          .padding(.horizontal)

        if viewModel.isLoading {
          LoadingView()
        } else if viewModel.hasChecked && viewModel.interactions.isEmpty {
          EmptyStateView(message: "No interactions found for active prescriptions.")
        } else {
          VStack(spacing: 12) {
            ForEach(viewModel.interactions) { interaction in
              InteractionCard(interaction: interaction)
            }
          }
          .padding(.horizontal)
        }
      }
      .padding(.vertical)
    }
    .background(Color.pkBackground)
    .navigationTitle("Drug Interactions")
    .navigationBarTitleDisplayMode(.inline)
    .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
      Button("OK") { viewModel.errorMessage = nil }
    } message: {
      Text(viewModel.errorMessage ?? "")
    }
  }
}

private struct InteractionCard: View {
  let interaction: DrugInteraction

  var severityColor: Color {
    switch interaction.severity.lowercased() {
    case "high":    return Color(red: 1, green: 0.8, blue: 0.8)
    case "moderate": return Color(red: 1, green: 0.98, blue: 0.77)
    default:         return Color(red: 0.78, green: 0.9, blue: 0.78)
    }
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      Text("\(interaction.drug1Name) + \(interaction.drug2Name)")
        .font(.headline)
      HStack {
        Text("Severity:")
          .font(.caption.bold())
        Text(interaction.severity)
          .font(.caption)
          .padding(.horizontal, 6)
          .padding(.vertical, 2)
          .background(severityColor, in: Capsule())
      }
      Text(interaction.description)
        .font(.subheadline)
        .foregroundStyle(.secondary)
    }
    .padding()
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(severityColor.opacity(0.5), in: RoundedRectangle(cornerRadius: 12))
  }
}
