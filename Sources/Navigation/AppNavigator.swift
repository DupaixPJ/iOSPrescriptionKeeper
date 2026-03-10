import SwiftUI

/// Mirrors BaseNavigator from navigation-api. Owns the NavigationPath / back-stack.
@Observable
final class AppNavigator {
  var path = NavigationPath()

  func navigate(to route: AppRoute) {
    path.append(route)
  }

  func navigateUp() {
    guard !path.isEmpty else { return }
    path.removeLast()
  }

  func replaceTop(with route: AppRoute) {
    if !path.isEmpty { path.removeLast() }
    path.append(route)
  }

  func popToRoot() {
    path = NavigationPath()
  }
}
