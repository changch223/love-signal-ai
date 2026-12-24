import SwiftUI

// Gemini 回傳的分析結果
struct AnalysisResult: Codable {
    let couple_possibility: Int
    let judgment_reason: String
    let improvement_suggestion: String
    let encouragement_message: String
}

struct AnalysisView: View {
    @AppStorage("hasCompletedAnalysis") private var hasCompletedAnalysis = false

    // 文字（對話或輔助說明）
    @State private var conversationText: String
    // 最多可上傳 3 張圖
    @State private var selectedImages: [UIImage]
    @State private var showImagePicker = false

    // 分析結果
    @State private var analysisResult: AnalysisResult?
    @State private var navigateToResult = false
    @State private var isLoading: Bool
    @State private var loadingStep: Int
    @State private var errorMessage: String?

    @FocusState private var noteFocused: Bool

    private let maxImages = 3

    init(images: [UIImage] = [], note: String = "", loading: Bool = false) {
        _selectedImages = State(initialValue: images)
        _conversationText = State(initialValue: note)
        _isLoading = State(initialValue: loading)
        _loadingStep = State(initialValue: loading ? 1 : 0)
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            AppBackground()

            ScrollView {
                VStack(spacing: 18) {
                    VStack(spacing: 6) {
                        Text("input_title")
                            .font(Theme.rounded(24, .heavy))
                            .foregroundColor(Theme.ink)
                        Text("input_sub")
                            .font(.system(size: 14))
                            .foregroundColor(Theme.sub)
                    }
                    .multilineTextAlignment(.center)

                    VStack(spacing: 8) {
                        photoSlots
                        PrivacyLine(key: "input_privacy")
                    }

                    noteField

                    if let errorMessage {
                        errorCard(errorMessage)
                    }

                    Text("disclaimer_text")
                        .font(.footnote)
                        .foregroundColor(Theme.sub)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)

            if isLoading {
                loadingOverlay
            }
        }
        .safeAreaInset(edge: .bottom) {
            if !isLoading {
                HearingGate(titleKey: "cta_photo", validate: validate,
                            run: { runAnalysis(consumesChance: $0) },
                            onError: { errorMessage = localized($0) })
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(isLoading)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(LocalizedStringKey("keyboard_done")) { noteFocused = false }
            }
        }
        .navigationDestination(isPresented: $navigateToResult) {
            if let result = analysisResult {
                ResultView(result: result)
            }
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePicker { uiImage in
                guard let uiImage, selectedImages.count < maxImages else { return }
                Task {
                    // トークのスクショは画像のまま送らず、端末内で文字にする法廷へ案内する
                    let chat = await Transcript.read(uiImage)
                    if chat.count >= 4 {
                        errorMessage = localized("photo_is_chat")
                    } else if selectedImages.count < maxImages, let finalImage = UIImage(data: compressImage(uiImage)) {
                        selectedImages.append(finalImage)
                        errorMessage = nil
                    }
                }
            }
        }
    }

    // MARK: - 写真の選択枠（枠そのものがタップ領域）

    private var photoSlots: some View {
        HStack(spacing: 10) {
            ForEach(0..<maxImages, id: \.self) { index in
                if index < selectedImages.count {
                    filledSlot(index)
                } else {
                    emptySlot
                }
            }
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 20).fill(Theme.pinkSoft.opacity(0.55)))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(Theme.pink.opacity(0.7), style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
        )
    }

    private func filledSlot(_ index: Int) -> some View {
        Color.clear
            .aspectRatio(3.0 / 4.0, contentMode: .fit)
            .overlay(
                Image(uiImage: selectedImages[index])
                    .resizable()
                    .scaledToFill()
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(alignment: .topTrailing) {
                Button {
                    if index < selectedImages.count { selectedImages.remove(at: index) }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title3)
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.white, Color.black.opacity(0.55))
                }
                .padding(4)
                .accessibilityLabel(Text("photo_remove"))
            }
    }

    private var emptySlot: some View {
        Button {
            noteFocused = false
            showImagePicker = true
        } label: {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .aspectRatio(3.0 / 4.0, contentMode: .fit)
                .overlay(
                    Image(systemName: "plus")
                        .font(.title2.weight(.bold))
                        .foregroundColor(Theme.pink)
                )
        }
        .accessibilityLabel(Text("select_photo_button"))
    }

    // MARK: - 補足

    private var noteField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("input_note_label")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(Theme.ink)
            TextField(
                "",
                text: $conversationText,
                prompt: Text("input_note_placeholder").foregroundColor(Theme.sub.opacity(0.7)),
                axis: .vertical
            )
            .lineLimit(3...5)
            .focused($noteFocused)
            .font(.system(size: 15))
            .foregroundColor(Theme.ink)
            .onChange(of: conversationText) { _, newValue in
                if newValue.count > 300 {
                    conversationText = String(newValue.prefix(300))
                }
            }
        }
        .card()
    }

    // MARK: - エラー（何が起きたか・回数がどうなったか）

    private func errorCard(_ message: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(LocalizedStringKey("error_title"), systemImage: "exclamationmark.triangle.fill")
                .font(.system(size: 15, weight: .bold))
            Text(message)
                .font(.system(size: 14))
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundColor(Theme.warnInk)
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16).fill(Theme.warnBg))
        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Theme.warnLine, lineWidth: 1))
    }

    // MARK: - 判定中

    private var loadingOverlay: some View {
        ZStack {
            AppBackground()
            VStack(spacing: 20) {
                PulseView(beats: 3, animated: true)
                    .frame(height: 56)
                    .padding(.horizontal, 32)

                Text("loading_title")
                    .font(Theme.rounded(24, .heavy))
                    .foregroundColor(Theme.ink)

                VStack(alignment: .leading, spacing: 12) {
                    loadingRow("loading_step1", index: 0)
                    loadingRow("loading_step2", index: 1)
                    loadingRow("loading_step3", index: 2)
                }
                .card()

                Text("loading_eta")
                    .font(.system(size: 13))
                    .foregroundColor(Theme.sub)
            }
            .padding(.horizontal, 28)
        }
    }

    private func loadingRow(_ key: LocalizedStringKey, index: Int) -> some View {
        HStack(spacing: 10) {
            Circle()
                .strokeBorder(Theme.pink, lineWidth: 2)
                .background(Circle().fill(index <= loadingStep ? Theme.pink : Color.clear))
                .frame(width: 12, height: 12)
            Text(key)
                .font(.system(size: 15, weight: index <= loadingStep ? .semibold : .regular))
                .foregroundColor(index <= loadingStep ? Theme.ink : Theme.sub)
        }
    }

    private func validate() -> Bool {
        noteFocused = false
        guard conversationText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && selectedImages.isEmpty else {
            return true
        }
        errorMessage = localized("error_no_input")
        return false
    }

    // MARK: - 圖片壓縮 (直到 < 1MB)
    private func compressImage(_ image: UIImage) -> Data {
        var compressionQuality: CGFloat = 0.9
        let resized = resizeImage(image: image, targetSize: CGSize(width: 1280, height: 1280))
        var imageData = resized.jpegData(compressionQuality: compressionQuality)

        while let data = imageData,
              data.count > 1_000_000,
              compressionQuality > 0.1 {
            compressionQuality -= 0.1
            imageData = resized.jpegData(compressionQuality: compressionQuality)
        }

        return imageData ?? Data()
    }

    // MARK: - 長辺を targetSize に収める（拡大はしない）
    private func resizeImage(image: UIImage, targetSize: CGSize) -> UIImage {
        let widthRatio  = targetSize.width  / image.size.width
        let heightRatio = targetSize.height / image.size.height
        let scale = min(widthRatio, heightRatio, 1.0)

        let newSize = CGSize(
            width: image.size.width * scale,
            height: image.size.height * scale
        )

        UIGraphicsBeginImageContextWithOptions(newSize, true, 1.0)
        image.draw(in: CGRect(origin: .zero, size: newSize))
        let newImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()

        return newImage ?? image
    }

    // MARK: - 分析執行

    private func finishAnalysis(errorKey: String) {
        DispatchQueue.main.async {
            self.isLoading = false
            self.errorMessage = localized(errorKey)
        }
    }

    func runAnalysis(consumesChance: Bool = true) {
        guard !isLoading else { return }
        errorMessage = nil
        isLoading = true
        loadingStep = 0
        // 進行表示（実際の処理段階ではなく、待ち時間の目安）
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { if isLoading { loadingStep = 1 } }
        DispatchQueue.main.asyncAfter(deadline: .now() + 6.0) { if isLoading { loadingStep = 2 } }

        let systemInstructionObject: [String: Any] = [
            "parts": [
                ["text": NSLocalizedString("gemini_system_prompt", comment: "")]
            ]
        ]

        // 補充內容：使用 localized 補充前置字串
        let conversationTextCombined = NSLocalizedString("supplementary_prefix", comment: "")
            + Transcript.masked(conversationText, names: [])
        var contents: [[String: Any]] = [[
            "role": "user",
            "parts": [
                ["text": conversationTextCombined]
            ]
        ]]

        for img in selectedImages {
            // 選択時に圧縮済みなので、ここでは再圧縮しない
            let base64String = (img.jpegData(compressionQuality: 0.85) ?? Data()).base64EncodedString()
            contents.append([
                "role": "user",
                "parts": [
                    [
                        "inline_data": [
                            "mime_type": "image/jpeg",
                            "data": base64String
                        ]
                    ]
                ]
            ])
        }

        // モデルはプロキシ側で決める（アプリに固定すると提供終了時に全ユーザーが失敗する）
        let payload: [String: Any] = [
            "system_instruction": systemInstructionObject,
            "contents": contents,
            "generationConfig": [
                "temperature": 0.3,
                "topP": 0.95,
                "topK": 10,
                "maxOutputTokens": 1024,
            ]
        ]

        guard let url = URL(string: "https://gemini-api-key-proxy-731897587704.us-central1.run.app"),
              let jsonData = try? JSONSerialization.data(withJSONObject: payload) else {
            finishAnalysis(errorKey: "error_service_unavailable")
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 60
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(Secrets.apiAuthorizationKey)", forHTTPHeaderField: "Authorization")
        request.httpBody = jsonData

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("❌ Network error: \(error.localizedDescription)")
                finishAnalysis(errorKey: "error_network")
                return
            }

            // HTTP エラー（プロキシ／Gemini 側の障害）は内部エラー文言を出さず、再試行を案内する
            // 429 = プロキシの回数制限。時間をおいての再試行を案内する
            if let http = response as? HTTPURLResponse, http.statusCode == 429 {
                finishAnalysis(errorKey: "error_rate_limited")
                return
            }

            guard let data = data,
                  let http = response as? HTTPURLResponse, http.statusCode == 200 else {
                print("❌ API status \((response as? HTTPURLResponse)?.statusCode ?? -1)")
                finishAnalysis(errorKey: "error_service_unavailable")
                return
            }

            guard let rawJson = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                finishAnalysis(errorKey: "error_service_unavailable")
                return
            }

            // 200 だが候補なし = 安全フィルタ等で回答が生成されなかった
            guard let candidates = rawJson["candidates"] as? [[String: Any]],
                  let content = candidates.first?["content"] as? [String: Any],
                  let parts = content["parts"] as? [[String: Any]],
                  let text = parts.first?["text"] as? String else {
                finishAnalysis(errorKey: "error_cannot_judge")
                return
            }

            guard let decodedResult = try? JSONDecoder().decode(AnalysisResult.self, from: Data(text.utf8)) else {
                print("❌ Decode error")
                finishAnalysis(errorKey: "error_service_unavailable")
                return
            }

            DispatchQueue.main.async {
                if consumesChance { Chances.consume() }
                self.hasCompletedAnalysis = true
                self.analysisResult = decodedResult
                self.isLoading = false
                self.navigateToResult = true
            }
        }.resume()
    }
}

import UIKit

extension UIApplication {
    static var rootViewController: UIViewController? {
        return shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?
            .windows
            .first(where: { $0.isKeyWindow })?
            .rootViewController
    }
}
