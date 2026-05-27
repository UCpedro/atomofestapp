import SwiftUI

struct LoginView: View {
    @EnvironmentObject var auth: AuthViewModel
    @State private var email = ""
    @State private var password = ""
    @State private var showRegister = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.atomoLogin.ignoresSafeArea()

                VStack(spacing: 24) {
                    Spacer()
                    VStack(spacing: 6) {
                        Image("AtomoLogo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 180, height: 180)
                            .clipShape(.rect(cornerRadius: 28))
                            .shadow(color: .black.opacity(0.4), radius: 20, y: 8)
                        Text("Energía explosiva, comunidad eléctrica")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.85))
                            .padding(.top, 4)
                    }

                    VStack(spacing: 12) {
                        TextField("Email", text: $email)
                            .textInputAutocapitalization(.never)
                            .keyboardType(.emailAddress)
                            .padding()
                            .background(.white.opacity(0.95), in: .rect(cornerRadius: 12))
                        SecureField("Contraseña", text: $password)
                            .padding()
                            .background(.white.opacity(0.95), in: .rect(cornerRadius: 12))
                    }

                    if let error = auth.errorMessage {
                        Text(error)
                            .font(.footnote)
                            .foregroundStyle(Color.atomoPink)
                            .multilineTextAlignment(.center)
                    }

                    Button {
                        Task { await auth.signIn(email: email, password: password) }
                    } label: {
                        HStack {
                            if auth.isLoading { ProgressView().tint(.white) }
                            Text("Iniciar sesión").bold()
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(LinearGradient.atomoBrand, in: .rect(cornerRadius: 12))
                        .foregroundStyle(.white)
                    }
                    .disabled(auth.isLoading || email.isEmpty || password.isEmpty)

                    Button("¿No tienes cuenta? Regístrate") {
                        showRegister = true
                    }
                    .foregroundStyle(.white)
                    Spacer()
                }
                .padding(.horizontal, 28)
            }
            .navigationDestination(isPresented: $showRegister) {
                RegisterView().environmentObject(auth)
            }
        }
    }
}
