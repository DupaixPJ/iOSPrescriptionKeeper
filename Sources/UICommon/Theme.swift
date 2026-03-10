import SwiftUI

extension Color {
  static let pkPrimary = Color(red: 0.086, green: 0.396, blue: 0.753)   // #1565C0
  static let pkSecondary = Color(red: 0.0, green: 0.412, blue: 0.361)   // #00695C
  static let pkBackground = Color(UIColor.systemGroupedBackground)
  static let pkSurface = Color(UIColor.secondarySystemGroupedBackground)
}

struct PKButtonStyle: ButtonStyle {
  var isSecondary = false

  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .frame(maxWidth: .infinity)
      .padding(.vertical, 12)
      .background(isSecondary ? Color.clear : Color.pkPrimary)
      .foregroundStyle(isSecondary ? Color.pkPrimary : Color.white)
      .overlay(
        RoundedRectangle(cornerRadius: 8)
          .stroke(isSecondary ? Color.pkPrimary : Color.clear, lineWidth: 1.5)
      )
      .clipShape(RoundedRectangle(cornerRadius: 8))
      .opacity(configuration.isPressed ? 0.75 : 1)
  }
}
