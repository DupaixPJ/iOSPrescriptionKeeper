import Foundation

@Observable
@MainActor
final class PrescriptionEditViewModel {
  var medicationName = ""
  var dosage = ""
  var frequency = ""
  var startDate: Date? = nil
  var endDate: Date? = nil
  var doctor = ""
  var pharmacy = ""
  var refillsRemaining = 0
  var rxcui: String? = nil
  var isActive = true
  var isSaving = false
  var savedSuccessfully = false
  var errorMessage: String?

  // Drug search
  var drugSuggestions: [DrugSearchResult] = []
  var isSearching = false

  private let prescriptionRepository: PrescriptionRepository
  private let interactionRepository: DrugInteractionRepository
  private let personId: String
  private let prescriptionId: String?

  private var searchTask: Task<Void, Never>?

  init(prescriptionRepository: PrescriptionRepository,
       interactionRepository: DrugInteractionRepository,
       personId: String,
       prescriptionId: String?) {
    self.prescriptionRepository = prescriptionRepository
    self.interactionRepository = interactionRepository
    self.personId = personId
    self.prescriptionId = prescriptionId

    if let id = prescriptionId, let existing = try? prescriptionRepository.fetch(id: id) {
      medicationName = existing.medicationName
      dosage = existing.dosage
      frequency = existing.frequency
      startDate = existing.startDate
      endDate = existing.endDate
      doctor = existing.doctor
      pharmacy = existing.pharmacy
      refillsRemaining = existing.refillsRemaining
      rxcui = existing.rxcui
      isActive = existing.isActive
    }
  }

  var canSave: Bool { !medicationName.trimmingCharacters(in: .whitespaces).isEmpty }

  func onMedicationNameChanged(_ value: String) {
    rxcui = nil
    drugSuggestions = []
    searchTask?.cancel()
    guard value.count >= 2 else { return }
    searchTask = Task {
      try? await Task.sleep(for: .milliseconds(300))
      guard !Task.isCancelled else { return }
      isSearching = true
      let results = (try? await interactionRepository.searchDrugs(query: value)) ?? []
      guard !Task.isCancelled else { return }
      drugSuggestions = results
      isSearching = false
    }
  }

  func selectDrug(_ result: DrugSearchResult) {
    medicationName = result.name
    rxcui = result.rxcui
    drugSuggestions = []
    searchTask?.cancel()
  }

  func save() {
    guard canSave else { return }
    isSaving = true
    let prescription: Prescription
    if let id = prescriptionId {
      prescription = Prescription(id: id, personId: personId, medicationName: medicationName,
                                  dosage: dosage, frequency: frequency, startDate: startDate,
                                  endDate: endDate, doctor: doctor, pharmacy: pharmacy,
                                  refillsRemaining: refillsRemaining, rxcui: rxcui, isActive: isActive)
    } else {
      prescription = Prescription.create(personId: personId, medicationName: medicationName,
                                         dosage: dosage, frequency: frequency, startDate: startDate,
                                         endDate: endDate, doctor: doctor, pharmacy: pharmacy,
                                         refillsRemaining: refillsRemaining, rxcui: rxcui, isActive: isActive)
    }
    do {
      try prescriptionRepository.save(prescription)
      savedSuccessfully = true
    } catch {
      errorMessage = error.localizedDescription
    }
    isSaving = false
  }
}
