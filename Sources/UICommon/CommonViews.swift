import SwiftUI

// MARK: - Primary Button

struct PrimaryButton: View {
  let title: String
  let action: () -> Void
  var isEnabled: Bool = true

  var body: some View {
    Button(title, action: action)
      .buttonStyle(PKButtonStyle())
      .disabled(!isEnabled)
  }
}

// MARK: - Secondary Button

struct SecondaryButton: View {
  let title: String
  let action: () -> Void
  var isEnabled: Bool = true

  var body: some View {
    Button(title, action: action)
      .buttonStyle(PKButtonStyle(isSecondary: true))
      .disabled(!isEnabled)
  }
}

// MARK: - Loading Indicator

struct LoadingView: View {
  var body: some View {
    VStack {
      Spacer()
      ProgressView()
        .scaleEffect(1.5)
      Spacer()
    }
    .frame(maxWidth: .infinity)
  }
}

// MARK: - Empty State

struct EmptyStateView: View {
  let message: String

  var body: some View {
    VStack {
      Spacer()
      Image(systemName: "tray")
        .font(.system(size: 48))
        .foregroundStyle(.secondary)
      Text(message)
        .font(.body)
        .foregroundStyle(.secondary)
        .multilineTextAlignment(.center)
        .padding(.top, 8)
      Spacer()
    }
    .frame(maxWidth: .infinity)
    .padding(32)
  }
}

// MARK: - Section Label Field

struct LabeledField: View {
  let label: String
  @Binding var text: String
  var isMultiline = false
  var keyboardType: UIKeyboardType = .default

  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(label)
        .font(.caption)
        .foregroundStyle(.secondary)
      if isMultiline {
        TextEditor(text: $text)
          .frame(minHeight: 80)
          .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.secondary.opacity(0.3)))
      } else {
        TextField(label, text: $text)
          .keyboardType(keyboardType)
          .textFieldStyle(.roundedBorder)
      }
    }
  }
}
