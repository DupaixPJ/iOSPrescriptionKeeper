import SwiftUI

struct PersonListView: View {
  @Environment(AppNavigator.self) private var navigator
  @State private var viewModel: PersonListViewModel

  init(viewModel: PersonListViewModel) {
    _viewModel = State(initialValue: viewModel)
  }

  var body: some View {
    Group {
      if viewModel.isLoading {
        LoadingView()
      } else if viewModel.persons.isEmpty {
        EmptyStateView(message: "No people added yet.\nTap + to add.")
      } else {
        List {
          ForEach(viewModel.persons) { person in
            PersonRowView(person: person)
              .contentShape(Rectangle())
              .onTapGesture {
                navigator.navigate(to: .personDetail(personId: person.id))
              }
          }
          .onDelete { offsets in
            offsets.forEach { index in
              viewModel.delete(person: viewModel.persons[index])
            }
          }
        }
        .listStyle(.insetGrouped)
      }
    }
    .navigationTitle("People")
    .toolbar {
      ToolbarItem(placement: .navigationBarTrailing) {
        Button {
          navigator.navigate(to: .personEdit(personId: nil))
        } label: {
          Image(systemName: "plus")
        }
      }
    }
    .onAppear { viewModel.load() }
    .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
      Button("OK") { viewModel.errorMessage = nil }
    } message: {
      Text(viewModel.errorMessage ?? "")
    }
  }
}

private struct PersonRowView: View {
  let person: Person

  var body: some View {
    VStack(alignment: .leading, spacing: 2) {
      Text(person.fullName)
        .font(.headline)
      Text(person.relationship)
        .font(.subheadline)
        .foregroundStyle(.secondary)
    }
    .padding(.vertical, 4)
  }
}
