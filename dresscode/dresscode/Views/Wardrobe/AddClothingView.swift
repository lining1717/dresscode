import SwiftUI
import PhotosUI

struct AddClothingView: View {
    @StateObject private var store = AppDataStore.shared
    @StateObject private var auth = AuthService.shared
    @Environment(\.dismiss) var dismiss

    // Photo picker
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var selectedImage: Image?
    @State private var imageData: Data?
    @State private var showCamera = false

    // Upload state
    @State private var isUploading = false
    @State private var uploadError: String?

    // AI Recognition state
    @State private var isRecognizing = false
    @State private var recognitionDone = false

    // Recognized results (simulated)
    @State private var recognizedCategory: ClothingCategory = .top
    @State private var recognizedSubCategory: String = ""
    @State private var recognizedPrimaryColor: String = ""
    @State private var recognizedColors: [String] = []
    @State private var recognizedMaterial: String = ""
    @State private var recognizedStyleTags: [String] = []
    @State private var recognizedSeasons: [Season] = []
    @State private var recognizedOccasions: [Occasion] = []

    // Manual edit state
    @State private var showManualEntry = false
    @State private var manualSubCategory: String = ""
    @State private var manualPrimaryColor: String = ""
    @State private var manualMaterial: String = ""
    @State private var manualBrand: String = ""
    @State private var manualCustomTags: String = ""

    // Step tracking
    @State private var currentStep: AddStep = .capture

    enum AddStep {
        case capture, recognizing, confirm, done
    }

    var body: some View {
        NavigationStack {
            VStack {
                switch currentStep {
                case .capture:
                    captureView
                case .recognizing:
                    recognizingView
                case .confirm:
                    confirmView
                case .done:
                    doneView
                }
            }
            .navigationTitle(navTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
            }
        }
    }

    private var navTitle: String {
        switch currentStep {
        case .capture: return "添加衣物"
        case .recognizing: return "AI 识别中..."
        case .confirm: return "确认信息"
        case .done: return "添加成功"
        }
    }

    // MARK: - Capture View

    private var captureView: some View {
        VStack(spacing: 32) {
            Spacer()

            // Preview area
            if let selectedImage = selectedImage {
                selectedImage
                    .resizable()
                    .scaledToFit()
                    .frame(height: 300)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            } else {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemGray6))
                    .frame(height: 300)
                    .overlay {
                        VStack(spacing: 12) {
                            Image(systemName: "tshirt")
                                .font(.system(size: 60))
                                .foregroundStyle(.secondary)
                            Text("拍摄或选择衣物照片")
                                .foregroundStyle(.secondary)
                        }
                    }
            }

            // Action buttons
            VStack(spacing: 14) {
                PhotosPicker(selection: $selectedPhoto, matching: .images) {
                    Label("从相册选择", systemImage: "photo.on.rectangle")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)

                Button {
                    showCamera = true
                } label: {
                    Label("拍照", systemImage: "camera.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
            .padding(.horizontal, 40)

            Spacer()
        }
        .onChange(of: selectedPhoto) { _, newValue in
            Task {
                if let data = try? await newValue?.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    imageData = data
                    selectedImage = Image(uiImage: uiImage)
                    startRecognition()
                }
            }
        }
        .fullScreenCover(isPresented: $showCamera) {
            // Camera placeholder - UIImagePickerController wrapper
            VStack {
                Text("相机功能")
                    .font(.title)
                Button("关闭（使用相册代替）") {
                    showCamera = false
                }
                .padding()
            }
        }
    }

    // MARK: - Recognizing View

    private var recognizingView: some View {
        VStack(spacing: 24) {
            Spacer()

            ProgressView()
                .scaleEffect(1.5)

            Text("AI 正在识别衣物信息...")
                .font(.headline)

            Text("分析品类、颜色、风格中")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Spacer()
        }
    }

    // MARK: - Confirm View

    private var confirmView: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Image preview
                if let selectedImage = selectedImage {
                    selectedImage
                        .resizable()
                        .scaledToFit()
                        .frame(height: 200)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                // AI Results Card
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "sparkles")
                            .foregroundStyle(.yellow)
                        Text("AI 识别结果")
                            .font(.headline)
                        Spacer()
                        Text("准确率 95%")
                            .font(.caption)
                            .foregroundStyle(.green)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.green.opacity(0.1))
                            .clipShape(Capsule())
                    }

                    Divider()

                    confirmFieldRow(label: "品类", value: "\(recognizedCategory.rawValue) · \(recognizedSubCategory)")
                    confirmFieldRow(label: "主色", value: recognizedPrimaryColor)
                    confirmFieldRow(label: "颜色标签", value: recognizedColors.joined(separator: " · "))
                    confirmFieldRow(label: "材质", value: recognizedMaterial.isEmpty ? "棉（默认）" : recognizedMaterial)
                    confirmFieldRow(label: "风格", value: recognizedStyleTags.joined(separator: " · "))
                    confirmFieldRow(label: "季节", value: recognizedSeasons.map(\.rawValue).joined(separator: " · "))
                    confirmFieldRow(label: "场景", value: recognizedOccasions.map(\.rawValue).joined(separator: " · "))
                }
                .padding(16)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))

                // Edit button
                Button {
                    showManualEntry.toggle()
                } label: {
                    Label("手动修改信息", systemImage: "pencil")
                }

                if showManualEntry {
                    manualEditSection
                }

                // Upload error
                if let error = uploadError {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.red)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                // Confirm button
                Button {
                    saveClothing()
                } label: {
                    HStack {
                        if isUploading {
                            ProgressView()
                                .tint(.white)
                        }
                        Text("确认添加")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(isUploading)
            }
            .padding(16)
        }
    }

    private var manualEditSection: some View {
        VStack(spacing: 12) {
            TextField("子品类", text: $manualSubCategory)
                .textFieldStyle(.roundedBorder)
            TextField("主色", text: $manualPrimaryColor)
                .textFieldStyle(.roundedBorder)
            TextField("材质", text: $manualMaterial)
                .textFieldStyle(.roundedBorder)
            TextField("品牌（选填）", text: $manualBrand)
                .textFieldStyle(.roundedBorder)
            TextField("自定义标签（逗号分隔）", text: $manualCustomTags)
                .textFieldStyle(.roundedBorder)
        }
        .padding(16)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Done View

    private var doneView: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(.green)

            Text("添加成功！")
                .font(.title2)
                .fontWeight(.bold)

            Text("\(recognizedPrimaryColor)\(recognizedSubCategory) 已加入衣柜")
                .foregroundStyle(.secondary)

            Button {
                dismiss()
            } label: {
                Text("返回衣柜")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .padding(.horizontal, 40)

            Button {
                // Reset for another item
                resetState()
            } label: {
                Text("继续添加")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .controlSize(.large)
            .padding(.horizontal, 40)

            Spacer()
        }
    }

    // MARK: - Confirm Field Row

    private func confirmFieldRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(width: 60, alignment: .leading)
            Text(value)
                .font(.subheadline)
            Spacer()
        }
    }

    // MARK: - Actions

    private func startRecognition() {
        currentStep = .recognizing
        isRecognizing = true

        // Simulate AI recognition (1.5s delay)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            // Simulated results
            recognizedCategory = .top
            recognizedSubCategory = "白衬衫"
            recognizedPrimaryColor = "白色"
            recognizedColors = ["白色"]
            recognizedMaterial = "棉"
            recognizedStyleTags = ["简约", "商务"]
            recognizedSeasons = [.spring, .summer, .autumn]
            recognizedOccasions = [.commute, .meeting]

            manualSubCategory = recognizedSubCategory
            manualPrimaryColor = recognizedPrimaryColor
            manualMaterial = recognizedMaterial

            isRecognizing = false
            recognitionDone = true
            currentStep = .confirm
        }
    }

    private func saveClothing() {
        guard let userId = auth.currentUserId else {
            uploadError = "请先登录"
            return
        }

        let finalSubCategory = manualSubCategory.isEmpty ? recognizedSubCategory : manualSubCategory
        let finalPrimaryColor = manualPrimaryColor.isEmpty ? recognizedPrimaryColor : manualPrimaryColor
        let finalMaterial = manualMaterial.isEmpty ? recognizedMaterial : manualMaterial
        let customTags = manualCustomTags
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        isUploading = true
        uploadError = nil

        Task {
            var uploadedImageURL = ""

            // 上传图片到 Supabase Storage
            if let data = imageData {
                let fileName = "\(UUID().uuidString).jpg"
                do {
                    uploadedImageURL = try await SupabaseService.shared.uploadImage(
                        data: data,
                        fileName: fileName
                    )
                } catch {
                    await MainActor.run {
                        uploadError = "图片上传失败：\(error.localizedDescription)"
                        isUploading = false
                    }
                    return
                }
            }

            let item = ClothingItem(
                userId: userId.uuidString,
                imageURL: uploadedImageURL,
                category: recognizedCategory,
                subCategory: finalSubCategory,
                colors: recognizedColors,
                primaryColor: finalPrimaryColor,
                material: finalMaterial.isEmpty ? nil : finalMaterial,
                styleTags: recognizedStyleTags,
                seasons: recognizedSeasons,
                occasions: recognizedOccasions,
                brand: manualBrand.isEmpty ? nil : manualBrand,
                customTags: customTags
            )

            await MainActor.run {
                store.addItem(item)
                isUploading = false
                currentStep = .done
            }
        }
    }

    private func resetState() {
        selectedPhoto = nil
        selectedImage = nil
        imageData = nil
        isUploading = false
        uploadError = nil
        isRecognizing = false
        recognitionDone = false
        showManualEntry = false
        manualSubCategory = ""
        manualPrimaryColor = ""
        manualMaterial = ""
        manualBrand = ""
        manualCustomTags = ""
        currentStep = .capture
    }
}

#Preview {
    AddClothingView()
}
