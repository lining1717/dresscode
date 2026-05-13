import Combine
import Foundation
import Supabase

/// 认证服务，管理用户登录/注册/登出
@MainActor
final class AuthService: ObservableObject {
    static let shared = AuthService()

    @Published var session: Session?
    @Published var currentUser: User?
    @Published var isLoading = false
    @Published var errorMessage: String?

    var isLoggedIn: Bool { session != nil }
    var currentUserId: UUID? { currentUser?.id }

    private init() {
        Task {
            await restoreSession()
        }
    }

    private func restoreSession() async {
        do {
            let restored = try await supabase.auth.session
            self.session = restored
            self.currentUser = restored.user
        } catch {
            // 未登录状态，静默处理
        }
    }

    func signUp(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        do {
            let response = try await supabase.auth.signUp(
                email: email,
                password: password
            )
            session = response.session
            currentUser = response.user
        } catch {
            errorMessage = "注册失败：\(error.localizedDescription)"
        }
        isLoading = false
    }

    func signIn(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        do {
            let response = try await supabase.auth.signIn(
                email: email,
                password: password
            )
            session = response
            currentUser = response.user
        } catch {
            errorMessage = "登录失败：\(error.localizedDescription)"
        }
        isLoading = false
    }

    func signOut() async {
        isLoading = true
        do {
            try await supabase.auth.signOut()
            session = nil
            currentUser = nil
        } catch {
            errorMessage = "登出失败：\(error.localizedDescription)"
        }
        isLoading = false
    }
}
