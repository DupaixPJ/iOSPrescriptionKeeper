import Foundation

// MARK: - Drug Search (Spelling Suggestions)

struct SpellingSuggestionsResponse: Decodable {
  let suggestionGroup: DrugSuggestionGroup?
}

struct DrugSuggestionGroup: Decodable {
  let name: String?
  let suggestionList: DrugSuggestionList?
}

struct DrugSuggestionList: Decodable {
  let suggestion: [String]?
}

// MARK: - Drug Interactions

struct InteractionResponse: Decodable {
  let fullInteractionTypeGroup: [FullInteractionTypeGroup]?
}

struct FullInteractionTypeGroup: Decodable {
  let fullInteractionType: [FullInteractionType]?
}

struct FullInteractionType: Decodable {
  let interactionPair: [InteractionPair]?
}

struct InteractionPair: Decodable {
  let interactionConcept: [InteractionConcept]?
  let severity: String?
  let description: String?
}

struct InteractionConcept: Decodable {
  let minConceptItem: MinConcept?
}

struct MinConcept: Decodable {
  let rxcui: String?
  let name: String?
}
