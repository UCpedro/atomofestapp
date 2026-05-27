import SwiftUI

/// Pantalla "Instantáneas" — ÚNICO punto de entrada al feed.
/// Tiene un botón grande "Capturar" que abre la cámara y sube la foto
/// directamente al feed. Muestra las últimas capturas del usuario abajo.
struct SnapshotsView: View {
    let currentUserId: UUID
    @StateObject private var vm = SnapshotsViewModel()
    @State private var showCamera = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.atomoNight.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 28) {
                        counter
                        captureButton
                        myCapturesSection
                    }
                    .padding(.horizontal)
                    .padding(.top, 20)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Instantáneas")
            .toolbarColorScheme(.dark, for: .navigationBar)
            .task { await vm.load(userId: currentUserId) }
            .refreshable { await vm.load(userId: currentUserId) }
            .fullScreenCover(isPresented: $showCamera) {
                CameraPicker { image in
                    showCamera = false
                    Task {
                        await vm.publishToFeed(image: image, caption: "", userId: currentUserId)
                    }
                } onCancel: {
                    showCamera = false
                }
                .ignoresSafeArea()
            }
            .alert("Aviso", isPresented: Binding(
                get: { vm.errorMessage != nil || vm.successMessage != nil },
                set: { if !$0 { vm.errorMessage = nil; vm.successMessage = nil } }
            )) {
                Button("OK") { vm.errorMessage = nil; vm.successMessage = nil }
            } message: {
                Text(vm.errorMessage ?? vm.successMessage ?? "")
            }
        }
    }

    // MARK: - Subvistas

    private var counter: some View {
        HStack {
            Label("\(vm.count)/\(PhotoService.maxPostsPerUser) capturas", systemImage: "camera.aperture")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.atomoText)
            Spacer()
            if !vm.canCaptureMore {
                Text("Límite alcanzado")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.atomoRed)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 14).fill(Color.atomoCard)
        )
    }

    private var captureButton: some View {
        Button {
            showCamera = true
        } label: {
            VStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(LinearGradient.atomoBrand)
                        .frame(width: 180, height: 180)
                        .shadow(color: .atomoPurple.opacity(0.6), radius: 24, y: 8)
                    Circle()
                        .stroke(.white.opacity(0.25), lineWidth: 4)
                        .frame(width: 168, height: 168)
                    Image(systemName: "camera.fill")
                        .font(.system(size: 56, weight: .light))
                        .foregroundStyle(.white)
                }
                Text("CAPTURAR")
                    .font(.title2.weight(.heavy))
                    .tracking(4)
                    .foregroundStyle(Color.atomoText)
                Text(vm.canCaptureMore
                     ? "Tu foto se publica al feed al instante"
                     : "Ya alcanzaste el límite de \(PhotoService.maxPostsPerUser) capturas")
                    .font(.footnote)
                    .foregroundStyle(Color.atomoTextDim)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 32)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.atomoCard)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(LinearGradient.atomoBrand, lineWidth: 1.5)
                    )
            )
        }
        .buttonStyle(.plain)
        .disabled(!vm.canCaptureMore || vm.isUploading)
        .opacity(vm.canCaptureMore ? 1 : 0.5)
    }

    private var myCapturesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Mis capturas")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Color.atomoText)
                Spacer()
                if vm.isUploading {
                    HStack(spacing: 6) {
                        ProgressView().tint(.atomoPurple)
                        Text("Subiendo…").font(.caption).foregroundStyle(Color.atomoTextDim)
                    }
                }
            }

            if vm.myPosts.isEmpty && !vm.isLoading {
                EmptyStateView(
                    symbol: "camera.macro",
                    title: "Aún no has capturado nada",
                    subtitle: "Toca CAPTURAR para tomar tu primera foto del evento."
                )
                .padding(.top, 12)
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), spacing: 10)], spacing: 10) {
                    ForEach(vm.myPosts) { post in
                        CaptureThumbnail(post: post) {
                            Task { await vm.delete(post) }
                        }
                    }
                }
            }
        }
    }

}

// MARK: - Componentes

private struct CaptureThumbnail: View {
    let post: PhotoPost
    let onDelete: () -> Void
    @State private var confirmDelete = false

    var body: some View {
        ZStack(alignment: .topTrailing) {
            AsyncImage(url: URL(string: post.imageURL)) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().scaledToFill()
                case .failure:
                    Color.atomoCard.overlay(Image(systemName: "exclamationmark.triangle"))
                default:
                    Color.atomoCard.overlay(ProgressView().tint(.atomoPurple))
                }
            }
            .frame(width: 110, height: 140)
            .clipped()
            .clipShape(.rect(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12).stroke(Color.atomoPurple.opacity(0.3))
            )

            Button { confirmDelete = true } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title3)
                    .foregroundStyle(.white, .black.opacity(0.55))
                    .padding(6)
            }
        }
        .alert("¿Borrar captura?", isPresented: $confirmDelete) {
            Button("Cancelar", role: .cancel) {}
            Button("Borrar", role: .destructive) { onDelete() }
        } message: {
            Text("Se eliminará también del feed público.")
        }
    }
}

// MARK: - ViewModel

@MainActor
final class SnapshotsViewModel: ObservableObject {
    @Published var myPosts: [PhotoPost] = []
    @Published var isLoading = false
    @Published var isUploading = false
    @Published var errorMessage: String?
    @Published var successMessage: String?

    private let photos = PhotoService()

    var count: Int { myPosts.count }
    var canCaptureMore: Bool { count < PhotoService.maxPostsPerUser }

    func load(userId: UUID) async {
        guard SupabaseConfig.isConfigured else {
            errorMessage = AppError.notConfigured.localizedDescription
            return
        }
        isLoading = true
        defer { isLoading = false }
        do {
            myPosts = try await photos.fetchMyPosts(userId: userId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func publishToFeed(image: UIImage, caption: String, userId: UUID) async {
        guard canCaptureMore else {
            errorMessage = "Ya alcanzaste el límite de \(PhotoService.maxPostsPerUser) capturas."
            return
        }
        guard let data = image.jpegData(compressionQuality: 0.8) else {
            errorMessage = "No se pudo procesar la imagen."
            return
        }
        isUploading = true
        defer { isUploading = false }
        do {
            let post = try await photos.addPost(userId: userId, jpegData: data, caption: caption.isEmpty ? nil : caption)
            myPosts.insert(post, at: 0)
            successMessage = "¡Publicada al feed!"
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func delete(_ post: PhotoPost) async {
        do {
            try await photos.deletePost(postId: post.id)
            myPosts.removeAll { $0.id == post.id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
