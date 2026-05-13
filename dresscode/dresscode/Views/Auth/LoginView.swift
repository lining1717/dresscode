import SwiftUI

struct LoginView: View {
    @StateObject private var auth = AuthService.shared
    @State private var email = ""
    @State private var password = ""
    @State private var isRegistering = false
    @State private var showPassword = false

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            // Logo & Title
            VStack(spacing: 12) {
                Image(systemName: "tshirt.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(Color.accentColor)

                Text("智衣橱")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("AI 驱动的智能穿搭助手")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer().frame(height: 20)

            // Form
            VStack(spacing: 16) {
                TextField("邮箱", text: $email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                    .textFieldStyle(.roundedBorder)

                HStack {
                    if showPassword {
                        TextField("密码", text: $password)
                    } else {
                        SecureField("密码", text: $password)
                    }
                    Button {
                        showPassword.toggle()
                    } label: {
                        Image(systemName: showPassword ? "eye.slash" : "eye")
                            .foregroundStyle(.secondary)
                    }
                }
                .textContentType(.password)
                .textFieldStyle(.roundedBorder)

                // Error message
                if let error = auth.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.red)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.horizontal, 20)

            // Buttons
            VStack(spacing: 12) {
                Button {
                    Task {
                        if isRegistering {
                            await auth.signUp(email: email, password: password)
                        } else {
                            await auth.signIn(email: email, password: password)
                        }
                    }
                } label: {
                    HStack {
                        if auth.isLoading {
                            ProgressView()
                                .tint(.white)
                        }
                        Text(isRegistering ? "注册" : "登录")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(email.isEmpty || password.isEmpty || auth.isLoading)
                .padding(.horizontal, 20)

                Button(isRegistering ? "已有账号？去登录" : "没有账号？去注册") {
                    isRegistering.toggle()
                    auth.errorMessage = nil
                }
                .font(.subheadline)
            }

            Spacer()
        }
        .padding()
    }
}

#Preview {
    LoginView()
}
