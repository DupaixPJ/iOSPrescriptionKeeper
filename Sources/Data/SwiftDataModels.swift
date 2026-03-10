import SwiftData
import Foundation

@Model
final class PersonRecord {
  @Attribute(.unique) var id: String
  var firstName: String
  var lastName: String
  var dateOfBirth: Date?
  var relationship: String

  @Relationship(deleteRule: .cascade) var prescriptions: [PrescriptionRecord] = []
  @Relationship(deleteRule: .cascade) var appointments: [AppointmentRecord] = []

  init(id: String, firstName: String, lastName: String, dateOfBirth: Date?, relationship: String) {
    self.id = id
    self.firstName = firstName
    self.lastName = lastName
    self.dateOfBirth = dateOfBirth
    self.relationship = relationship
  }
}

@Model
final class PrescriptionRecord {
  @Attribute(.unique) var id: String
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

  init(id: String, personId: String, medicationName: String, dosage: String, frequency: String,
       startDate: Date?, endDate: Date?, doctor: String, pharmacy: String,
       refillsRemaining: Int, rxcui: String?, isActive: Bool) {
    self.id = id
    self.personId = personId
    self.medicationName = medicationName
    self.dosage = dosage
    self.frequency = frequency
    self.startDate = startDate
    self.endDate = endDate
    self.doctor = doctor
    self.pharmacy = pharmacy
    self.refillsRemaining = refillsRemaining
    self.rxcui = rxcui
    self.isActive = isActive
  }
}

@Model
final class AppointmentRecord {
  @Attribute(.unique) var id: String
  var personId: String
  var appointmentType: String
  var providerName: String
  var location: String
  var dateTime: Date?
  var notes: String
  var recurring: Bool

  init(id: String, personId: String, appointmentType: String, providerName: String,
       location: String, dateTime: Date?, notes: String, recurring: Bool) {
    self.id = id
    self.personId = personId
    self.appointmentType = appointmentType
    self.providerName = providerName
    self.location = location
    self.dateTime = dateTime
    self.notes = notes
    self.recurring = recurring
  }
}

@Model
final class DrugInteractionRecord {
  @Attribute(.unique) var cacheKey: String
  var drug1Rxcui: String
  var drug1Name: String
  var drug2Rxcui: String
  var drug2Name: String
  var severity: String
  var interactionDescription: String
  var cachedAt: Date

  init(cacheKey: String, drug1Rxcui: String, drug1Name: String, drug2Rxcui: String,
       drug2Name: String, severity: String, interactionDescription: String) {
    self.cacheKey = cacheKey
    self.drug1Rxcui = drug1Rxcui
    self.drug1Name = drug1Name
    self.drug2Rxcui = drug2Rxcui
    self.drug2Name = drug2Name
    self.severity = severity
    self.interactionDescription = interactionDescription
    self.cachedAt = Date()
  }

  var isExpired: Bool {
    Date().timeIntervalSince(cachedAt) > 3600 // 1 hour
  }
}

// MARK: - Domain Adapters

extension PersonRecord {
  func toDomain() -> Person {
    Person(id: id, firstName: firstName, lastName: lastName,
           dateOfBirth: dateOfBirth, relationship: relationship)
  }
}

extension Person {
  func toRecord() -> PersonRecord {
    PersonRecord(id: id, firstName: firstName, lastName: lastName,
                 dateOfBirth: dateOfBirth, relationship: relationship)
  }

  func update(record: PersonRecord) {
    record.firstName = firstName
    record.lastName = lastName
    record.dateOfBirth = dateOfBirth
    record.relationship = relationship
  }
}

extension PrescriptionRecord {
  func toDomain() -> Prescription {
    Prescription(id: id, personId: personId, medicationName: medicationName,
                 dosage: dosage, frequency: frequency, startDate: startDate,
                 endDate: endDate, doctor: doctor, pharmacy: pharmacy,
                 refillsRemaining: refillsRemaining, rxcui: rxcui, isActive: isActive)
  }
}

extension Prescription {
  func toRecord() -> PrescriptionRecord {
    PrescriptionRecord(id: id, personId: personId, medicationName: medicationName,
                       dosage: dosage, frequency: frequency, startDate: startDate,
                       endDate: endDate, doctor: doctor, pharmacy: pharmacy,
                       refillsRemaining: refillsRemaining, rxcui: rxcui, isActive: isActive)
  }

  func update(record: PrescriptionRecord) {
    record.medicationName = medicationName
    record.dosage = dosage
    record.frequency = frequency
    record.startDate = startDate
    record.endDate = endDate
    record.doctor = doctor
    record.pharmacy = pharmacy
    record.refillsRemaining = refillsRemaining
    record.rxcui = rxcui
    record.isActive = isActive
  }
}

extension AppointmentRecord {
  func toDomain() -> Appointment {
    Appointment(id: id, personId: personId,
                appointmentType: AppointmentType(rawValue: appointmentType) ?? .other,
                providerName: providerName, location: location, dateTime: dateTime,
                notes: notes, recurring: recurring)
  }
}

extension Appointment {
  func toRecord() -> AppointmentRecord {
    AppointmentRecord(id: id, personId: personId, appointmentType: appointmentType.rawValue,
                      providerName: providerName, location: location, dateTime: dateTime,
                      notes: notes, recurring: recurring)
  }

  func update(record: AppointmentRecord) {
    record.appointmentType = appointmentType.rawValue
    record.providerName = providerName
    record.location = location
    record.dateTime = dateTime
    record.notes = notes
    record.recurring = recurring
  }
}

extension DrugInteractionRecord {
  func toDomain() -> DrugInteraction {
    DrugInteraction(drug1Rxcui: drug1Rxcui, drug1Name: drug1Name,
                    drug2Rxcui: drug2Rxcui, drug2Name: drug2Name,
                    severity: severity, description: interactionDescription)
  }
}
