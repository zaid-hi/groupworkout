//
//  CameraView.swift
//  SweatMates
//

import SwiftUI
import PhotosUI

struct CameraView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var dataManager = DataManager.shared
    @State private var selectedImage: UIImage?
    @State private var showImagePicker = false
    @State private var caption = ""
    @State private var showSuccess = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 25) {
                    // Header
                    HStack {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(10)
                                .background(Color.white.opacity(0.2))
                                .clipShape(Circle())
                        }

                        Spacer()

                        Text("log your workout")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.white)

                        Spacer()

                        Color.clear
                            .frame(width: 40, height: 40)
                    }
                    .padding(.horizontal, 30)
                    .padding(.top, 20)

                    if let image = selectedImage {
                        // Image preview
                        VStack(spacing: 20) {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(maxWidth: .infinity)
                                .frame(height: 400)
                                .clipShape(RoundedRectangle(cornerRadius: 20))
                                .padding(.horizontal, 30)

                            // Caption input
                            VStack(alignment: .leading, spacing: 8) {
                                Text("add a caption (optional)")
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                                    .foregroundColor(.white.opacity(0.9))

                                TextField("", text: $caption, prompt: Text("feeling strong 💪").foregroundColor(.white.opacity(0.5)))
                                    .font(.system(size: 16, weight: .medium, design: .rounded))
                                    .foregroundColor(.white)
                                    .padding()
                                    .background(Color.white.opacity(0.2))
                                    .cornerRadius(12)
                            }
                            .padding(.horizontal, 30)

                            Spacer()

                            // Save button
                            Button {
                                saveWorkout()
                            } label: {
                                Text("save workout 🔥")
                                    .font(.system(size: 20, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 18)
                                    .background(
                                        LinearGradient(
                                            colors: [Color(hex: "f093fb"), Color(hex: "f5576c")],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .cornerRadius(16)
                                    .shadow(color: .black.opacity(0.2), radius: 10, y: 5)
                            }
                            .padding(.horizontal, 30)
                            .padding(.bottom, 40)
                        }
                    } else {
                        // No image selected
                        VStack(spacing: 30) {
                            Spacer()

                            VStack(spacing: 15) {
                                Image(systemName: "camera.fill")
                                    .font(.system(size: 80))
                                    .foregroundColor(.white.opacity(0.6))

                                Text("proof or it didn't happen")
                                    .font(.system(size: 20, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)

                                Text("snap a pic of your workout")
                                    .font(.system(size: 16, weight: .medium, design: .rounded))
                                    .foregroundColor(.white.opacity(0.8))
                            }

                            Spacer()

                            Button {
                                showImagePicker = true
                            } label: {
                                Text("choose photo")
                                    .font(.system(size: 20, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 18)
                                    .background(
                                        LinearGradient(
                                            colors: [Color(hex: "f093fb"), Color(hex: "f5576c")],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .cornerRadius(16)
                                    .shadow(color: .black.opacity(0.2), radius: 10, y: 5)
                            }
                            .padding(.horizontal, 30)
                            .padding(.bottom, 40)
                        }
                    }
                }

                // Success overlay
                if showSuccess {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()

                    VStack(spacing: 20) {
                        Text("🔥")
                            .font(.system(size: 80))

                        Text("workout logged!")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.white)

                        Text("streak maintained")
                            .font(.system(size: 18, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.9))
                    }
                    .padding(40)
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(30)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            dismiss()
                        }
                    }
                }
            }
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(selectedImage: $selectedImage)
            }
        }
    }

    private func saveWorkout() {
        guard let image = selectedImage,
              let currentUser = dataManager.currentUser,
              let fileName = PhotoManager.shared.savePhoto(image) else {
            return
        }

        dataManager.logWorkout(
            userID: currentUser.id,
            photoFileName: fileName,
            caption: caption.isEmpty ? nil : caption
        )

        showSuccess = true
    }
}

// MARK: - Image Picker

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    @Environment(\.dismiss) var dismiss

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration(photoLibrary: .shared())
        config.filter = .images
        config.selectionLimit = 1

        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: ImagePicker

        init(_ parent: ImagePicker) {
            self.parent = parent
        }

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            parent.dismiss()

            guard let provider = results.first?.itemProvider,
                  provider.canLoadObject(ofClass: UIImage.self) else {
                return
            }

            provider.loadObject(ofClass: UIImage.self) { image, error in
                DispatchQueue.main.async {
                    self.parent.selectedImage = image as? UIImage
                }
            }
        }
    }
}

#Preview {
    CameraView()
}
