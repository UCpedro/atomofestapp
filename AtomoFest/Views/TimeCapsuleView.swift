import SwiftUI
import PhotosUI

struct TimeCapsuleView: View {
    let currentUserId: UUID
    @StateObject private var vm = TimeCapsuleViewModel()
    @State private var draftMessage = ""
    @State private var picked: PhotosPickerItem?
    @State private var draftImage: UIImage?

    var body: some View {
        ZStack {
            LinearGradient.atomoNight.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 18) {
                    composer
                    Divider().background(Color.atomoPurple.opacity(0.3))
                    Text("Cápsulas desbloqueadas")
                        .font(.headline).foregroundStyle(Color.atomoText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if vm.isLoading && vm.capsules.isEmpty {
                        ProgressView().tint(.atomoPurple)
                    } else if vm.unlockedCapsules.isEmpty {
                        EmptyStateView(symbol: "hourglass",
                                       title: "Aún cerradas",
                                       subtitle: "Las cápsulas se abren al día siguiente al mediodía.")
                    } else {
                        ForEach(vm.unlockedCapsules) { capsule in
                            capsuleCard(capsule)
                        }
                    }

                    if !vm.mine.isEmpty {
                        Divider().background(Color.atomoPurple.opacity(0.3))
                        Text("Mis cápsulas").font(.headline).foregroundStyle(Color.atomoText)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        ForEach(vm.mine) { capsule in
                            myCapsuleCard(capsule)
                        }
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Cápsula del tiempo")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .task { await vm.load(userId: currentUserId) }
        .refreshable { await vm.load(userId: currentUserId) }
        .onChange(of: picked) { _, newValue in
            Task {
                if let data = try? await newValue?.loadTransferable(type: Data.self),
                   let img = UIImage(data: data) {
                    draftImage = img
                }
            }
        }
        .alert("Aviso", isPresented: Binding(
            get: { vm.errorMessage != nil || vm.successMessage != nil },
            set: { if !$0 { vm.errorMessage = nil; vm.successMessage = nil } }
        )) { Button("OK") { vm.errorMessage = nil; vm.successMessage = nil } }
        message: { Text(vm.errorMessage ?? vm.successMessage ?? "") }
    }

    private var composer: some View {
        VStack(spacing: 10) {
            Label("Mensaje para mañana al mediodía", systemImage: "hourglass.tophalf.filled")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.atomoText)
                .frame(maxWidth: .infinity, alignment: .leading)
            TextField("Escribe algo para tu yo del futuro…", text: $draftMessage, axis: .vertical)
                .lineLimit(2...4)
                .padding(12)
                .background(Color.atomoCard, in: .rect(cornerRadius: 10))
                .foregroundStyle(Color.atomoText)
            HStack {
                PhotosPicker(selection: $picked, matching: .images) {
                    Label("Foto", systemImage: "photo.badge.plus")
                        .font(.subheadline)
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(Color.atomoElevated, in: .capsule)
                        .foregroundStyle(Color.atomoText)
                }
                if let draftImage {
                    Image(uiImage: draftImage)
                        .resizable().scaledToFill()
                        .frame(width: 60, height: 60)
                        .clipShape(.rect(cornerRadius: 8))
                }
                Spacer()
                Button {
                    Task {
                        await vm.add(userId: currentUserId, message: draftMessage, image: draftImage)
                        draftMessage = ""; draftImage = nil; picked = nil
                    }
                } label: {
                    Text("Guardar").bold().padding(.horizontal, 18).padding(.vertical, 10)
                        .background(LinearGradient.atomoBrand, in: .capsule).foregroundStyle(.white)
                }
            }
        }
        .padding()
        .background(Color.atomoCard, in: .rect(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.atomoPurple.opacity(0.3)))
    }

    private func capsuleCard(_ capsule: TimeCapsule) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if let msg = capsule.message, !msg.isEmpty {
                Text(msg).foregroundStyle(Color.atomoText)
            }
            if let url = capsule.imageURL.flatMap({ URL(string: $0) }) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let img): img.resizable().scaledToFill()
                    default: Color.atomoElevated
                    }
                }
                .frame(height: 180)
                .clipShape(.rect(cornerRadius: 12))
            }
            Text(capsule.createdAt ?? capsule.unlockAt, style: .date)
                .font(.caption).foregroundStyle(Color.atomoTextDim)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.atomoCard, in: .rect(cornerRadius: 14))
    }

    private func myCapsuleCard(_ capsule: TimeCapsule) -> some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading) {
                Text(capsule.message ?? "(foto)")
                    .foregroundStyle(Color.atomoText)
                    .lineLimit(2)
                Text(capsule.isUnlocked ? "Abierta" : "Se abre el \(Self.dateF.string(from: capsule.unlockAt))")
                    .font(.caption).foregroundStyle(Color.atomoTextDim)
            }
            Spacer()
            Button(role: .destructive) {
                Task { await vm.delete(capsule, userId: currentUserId) }
            } label: {
                Image(systemName: "trash").foregroundStyle(Color.atomoRed)
            }
        }
        .padding()
        .background(Color.atomoElevated, in: .rect(cornerRadius: 12))
    }

    private static let dateF: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "d MMM HH:mm"
        f.locale = Locale(identifier: "es_ES")
        return f
    }()
}
