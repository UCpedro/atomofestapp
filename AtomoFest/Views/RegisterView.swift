import SwiftUI

struct RegisterView: View {
    @EnvironmentObject var auth: AuthViewModel
    @State private var displayName = ""
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        Form {
            Section("Tu identidad átomo") {
                TextField("Nombre para mostrar", text: $displayName)
            }
            Section("Acceso") {
                TextField("Email", text: $email)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                SecureField("Contraseña (mín. 6)", text: $password)
            }
            if let error = auth.errorMessage {
                Section { Text(error).foregroundStyle(.red) }
            }
            Section {
                Button {
                    Task {
                        await auth.signUp(
                            email: email,
                            password: password,
                            displayName: displayName.isEmpty ? nil : displayName
                        )
                    }
                } label: {
                    HStack {
                        if auth.isLoading { ProgressView() }
                        Text("Crear cuenta").bold()
                    }
                    .frame(maxWidth: .infinity)
                }
                .disabled(auth.isLoading || email.isEmpty || password.count < 6)
            }
        }
        .navigationTitle("Crear cuenta")
    }
}
