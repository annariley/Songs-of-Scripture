import SwiftUI

/// Reusable loading indicator.
@MainActor
struct LoadingView: View {
    var message: String = "Loading..."

    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
            Text(message)
                .font(AppTheme.subheadlineFont)                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// Reusable error view with retry button.
@MainActor
struct ErrorView: View {
    let error: AppError
    let retryAction: (() -> Void)?

    init(error: AppError, retryAction: (() -> Void)? = nil) {
        self.error = error
        self.retryAction = retryAction
    }

    var body: some View {
        ContentUnavailableView {
            Label("Something went wrong", systemImage: "exclamationmark.triangle")
        } description: {
            Text(error.localizedDescription)
                .textSelection(.enabled)
        } actions: {
            HStack(spacing: 12) {
                if let retryAction {
                    Button("Try Again", action: retryAction)
                        .buttonStyle(.borderedProminent)
                }
                Button("Copy Error") {
                    UIPasteboard.general.string = error.localizedDescription
                }
                .buttonStyle(.bordered)
            }
        }
    }
}

/// View modifier that presents a copyable error alert.
struct CopyableErrorAlert: ViewModifier {
    @Binding var error: AppError?
    @State private var copied = false

    func body(content: Content) -> some View {
        content
            .alert("Error", isPresented: .init(
                get: { error != nil },
                set: { if !$0 { error = nil; copied = false } }
            )) {
                Button("Copy Error") {
                    UIPasteboard.general.string = error?.localizedDescription ?? ""
                    copied = true
                }
                Button("OK", role: .cancel) { error = nil }
            } message: {
                Text(error?.localizedDescription ?? "")
            }
    }
}

extension View {
    func copyableErrorAlert(_ error: Binding<AppError?>) -> some View {
        modifier(CopyableErrorAlert(error: error))
    }
}
