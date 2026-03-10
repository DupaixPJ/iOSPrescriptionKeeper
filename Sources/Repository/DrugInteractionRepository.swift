import SwiftData
import Foundation

/// Mirrors the Android Store5-based DrugInteractionRepository.
/// Checks the SwiftData cache first; fetches from RxNorm API when stale or missing.
@MainActor
final class DrugInteractionRepository {
  private let context: ModelContext
  private let client: RxNormClient

  init(context: ModelContext, client: RxNormClient) {
    self.context = context
    self.client = client
  }

  func getInteractions(rxcuis: [String]) async throws -> [DrugInteraction] {
    guard rxcuis.count >= 2 else { return [] }
    let key = rxcuis.sorted().joined(separator: ",")

    // Check cache
    let cached = try fetchCached(cacheKey: key)
    if !cached.isEmpty, let first = cached.first, !first.isExpired {
      return cached.map { $0.toDomain() }
    }

    // Fetch from API
    let interactions = try await client.getInteractions(rxcuis: rxcuis)

    // Persist
    try deleteCached(cacheKey: key)
    for interaction in interactions {
      let record = DrugInteractionRecord(
        cacheKey: key,
        drug1Rxcui: interaction.drug1Rxcui,
        drug1Name: interaction.drug1Name,
        drug2Rxcui: interaction.drug2Rxcui,
        drug2Name: interaction.drug2Name,
        severity: interaction.severity,
        interactionDescription: interaction.description
      )
      context.insert(record)
    }
    try context.save()

    return interactions
  }

  func searchDrugs(query: String) async throws -> [DrugSearchResult] {
    try await client.searchDrugs(query: query)
  }

  private func fetchCached(cacheKey: String) throws -> [DrugInteractionRecord] {
    let descriptor = FetchDescriptor<DrugInteractionRecord>(
      predicate: #Predicate { $0.cacheKey == cacheKey }
    )
    return try context.fetch(descriptor)
  }

  private func deleteCached(cacheKey: String) throws {
    let records = try fetchCached(cacheKey: cacheKey)
    records.forEach { context.delete($0) }
  }
}
