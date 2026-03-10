import Foundation

// MARK: - Person

struct Person: Identifiable, Hashable {
  let id: String
  var firstName: String
  var lastName: String
  var dateOfBirth: Date?
  var relationship: String

  var fullName: String { "\(firstName) \(lastName)".trimmingCharacters(in: .whitespaces) }

  static func create(firstName: String, lastName: String, dateOfBirth: Date? = nil, relationship: String) -> Person {
    Person(id: UUID().uuidString, firstName: firstName, lastName: lastName, dateOfBirth: dateOfBirth, relationship: relationship)
  }
}

// MARK: - Prescription

struct Prescription: Identifiable, Hashable {
  let id: String
  var personId: String
  var medicationName: String
  var dosage: String
  var frequency: String
  var startDate: Date?
  var endDate: Date?
  var doctor: String
  var pharmacy: String
  var refillsRemaining: Int
  var rxcui: String?
  var isActive: Bool

  static func create(personId: String, medicationName: String, dosage: String, frequency: String,
                     startDate: Date? = nil, endDate: Date? = nil, doctor: String = "",
                     pharmacy: String = "", refillsRemaining: Int = 0, rxcui: String? = nil,
                     isActive: Bool = true) -> Prescription {
    Prescription(id: UUID().uuidString, personId: personId, medicationName: medicationName,
                 dosage: dosage, frequency: frequency, startDate: startDate, endDate: endDate,
                 doctor: doctor, pharmacy: pharmacy, refillsRemaining: refillsRemaining,
                 rxcui: rxcui, isActive: isActive)
  }
}

// MARK: - Appointment

enum AppointmentType: String, CaseIterable, Codable {
  case doctor = "Doctor"
  case dentist = "Dentist"
  case physicalTherapy = "Physical Therapy"
  case specialist = "Specialist"
  case optometrist = "Optometrist"
  case other = "Other"
}

struct Appointment: Identifiable, Hashable {
  let id: String
  var personId: String
  var appointmentType: AppointmentType
  var providerName: String
  var location: String
  var dateTime: Date?
  var notes: String
  var recurring: Bool

  static func create(personId: String, appointmentType: AppointmentType = .doctor,
                     providerName: String, location: String = "", dateTime: Date? = nil,
                     notes: String = "", recurring: Bool = false) -> Appointment {
    Appointment(id: UUID().uuidString, personId: personId, appointmentType: appointmentType,
                providerName: providerName, location: location, dateTime: dateTime,
                notes: notes, recurring: recurring)
  }
}

// MARK: - Drug Interaction

struct DrugInteraction: Identifiable, Hashable {
  var id: String { "\(drug1Rxcui)_\(drug2Rxcui)" }
  let drug1Rxcui: String
  let drug1Name: String
  let drug2Rxcui: String
  let drug2Name: String
  let severity: String
  let description: String
}

struct DrugSearchResult: Identifiable, Hashable {
  var id: String { name }
  let name: String
  let rxcui: String?
}
