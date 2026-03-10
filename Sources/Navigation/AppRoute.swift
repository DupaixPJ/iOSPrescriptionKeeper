import Foundation

/// Mirrors the NavDest sealed hierarchy from navigation-api.
/// Used with NavigationStack + NavigationPath.
enum AppRoute: Hashable {
  // Person
  case personList
  case personDetail(personId: String)
  case personEdit(personId: String?)

  // Prescription
  case prescriptionList(personId: String)
  case prescriptionEdit(personId: String, prescriptionId: String?)

  // Appointment
  case appointmentList(personId: String)
  case appointmentEdit(personId: String, appointmentId: String?)

  // Interaction
  case interactions(personId: String)
}
