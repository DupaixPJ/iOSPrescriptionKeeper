import Foundation

final class RxNormClient {
  private let baseURL = URL(string: "https://rxnav.nlm.nih.gov/")!
  private let session: URLSession

  init(session: URLSession = .shared) {
    self.session = session
  }

  func searchDrugs(query: String) async throws -> [DrugSearchResult] {
    var components = URLComponents(url: baseURL.appendingPathComponent("REST/spellingsuggestions.json"), resolvingAgainstBaseURL: false)!
    components.queryItems = [URLQueryItem(name: "name", value: query)]
    let (data, _) = try await session.data(from: components.url!)
    let response = try JSONDecoder().decode(SpellingSuggestionsResponse.self, from: data)
    return response.suggestionGroup?.suggestionList?.suggestion?.map {
      DrugSearchResult(name: $0, rxcui: nil)
    } ?? []
  }

  func getInteractions(rxcuis: [String]) async throws -> [DrugInteraction] {
    guard rxcuis.count >= 2 else { return [] }
    var components = URLComponents(url: baseURL.appendingPathComponent("REST/interaction/list.json"), resolvingAgainstBaseURL: false)!
    components.queryItems = [URLQueryItem(name: "rxcuis", value: rxcuis.joined(separator: "+"))]
    let (data, _) = try await session.data(from: components.url!)
    let response = try JSONDecoder().decode(InteractionResponse.self, from: data)
    return response.fullInteractionTypeGroup?
      .flatMap { $0.fullInteractionType ?? [] }
      .flatMap { $0.interactionPair ?? [] }
      .compactMap { pair -> DrugInteraction? in
        let concepts = pair.interactionConcept ?? []
        guard concepts.count >= 2 else { return nil }
        let d1 = concepts[0].minConceptItem
        let d2 = concepts[1].minConceptItem
        return DrugInteraction(
          drug1Rxcui: d1?.rxcui ?? "",
          drug1Name: d1?.name ?? "",
          drug2Rxcui: d2?.rxcui ?? "",
          drug2Name: d2?.name ?? "",
          severity: pair.severity ?? "",
          description: pair.description ?? ""
        )
      } ?? []
  }
}
