import SwiftUI
import CoreML
import Vision
import PhotosUI
import Combine

// MARK: - Theme
struct AppTheme {
    static let bg          = Color(red: 0.06, green: 0.06, blue: 0.06)
    static let card        = Color(red: 0.12, green: 0.10, blue: 0.10)
    static let orange      = Color(red: 0.85, green: 0.12, blue: 0.12)   // ana kırmızı
    static let orangeDeep  = Color(red: 0.65, green: 0.06, blue: 0.06)   // koyu kırmızı
    static let amber       = Color(red: 0.18, green: 0.78, blue: 0.40)   // yeşil
    static let surface     = Color(red: 0.16, green: 0.13, blue: 0.13)
    static let textSub     = Color(red: 0.65, green: 0.62, blue: 0.62)
}

// MARK: - Disease Data
struct DiseaseInfo {
    let name: String
    let description: String
    let treatment: String
    let severity: String
    let icon: String
    let color: Color
}

let diseaseDatabase: [String: DiseaseInfo] = [
    "Bakteriyel Benek": DiseaseInfo(
        name: "Bakteriyel Benek",
        description: "Pseudomonas syringae pv. tomato bakterisi tarafından oluşturulan, yapraklarda küçük koyu lekeler bırakan hastalık.",
        treatment: "Bakır içerikli fungisit veya bakterisit preparatlar 7-10 günde bir uygulanmalı. Hasta yapraklar toplanmalı.",
        severity: "Orta",
        icon: "circle.hexagongrid.fill",
        color: .orange
    ),
    "Bakteriyel Kanser": DiseaseInfo(
        name: "Bakteriyel Kanser",
        description: "Clavibacter michiganensis bakterisinin neden olduğu, damarlarda tıkanmaya yol açan ölümcül hastalık.",
        treatment: "Hasta bitkiler derhal sökülüp imha edilmeli. Tohumlar sertifikalı kaynaklardan temin edilmeli.",
        severity: "Kritik",
        icon: "bolt.circle.fill",
        color: .red
    ),
    "Bakteriyel Leke": DiseaseInfo(
        name: "Bakteriyel Leke",
        description: "Xanthomonas vesicatoria bakterisinin neden olduğu, meyve ve yapraklarda koyu lekeler oluşturan hastalık.",
        treatment: "Bakır oksiklorit ve mancozeb karışımı kullanılmalı. Sulama yöntemi toprak altına alınmalı.",
        severity: "Orta",
        icon: "leaf.circle.fill",
        color: Color(red: 0.8, green: 0.4, blue: 0.1)
    ),
    "Blossom and Root": DiseaseInfo(
        name: "Çiçek Ucu Çürüklüğü",
        description: "Kalsiyum eksikliği veya düzensiz sulama kaynaklı fizyolojik bozukluk. Meyvenin dibinde çürüme görülür.",
        treatment: "Düzenli sulama programı oluşturulmalı, kalsiyum nitrat ile yapraktan takviye yapılmalı.",
        severity: "Düşük",
        icon: "drop.circle.fill",
        color: .purple
    ),
    "Domates Lekeli Solgunluk": DiseaseInfo(
        name: "Lekeli Solgunluk Virüsü",
        description: "Thrips böceği ile taşınan TSWV virüsü. Genç yapraklarda halkalar, solgunluk ve büyüme geriliği oluşturur.",
        treatment: "Thrips vektör kontrolü için imidakloprit kullanılmalı. Hasta bitkiler imha edilmeli.",
        severity: "Yüksek",
        icon: "antenna.radiowaves.left.and.right",
        color: .indigo
    ),
    "Gray Mold": DiseaseInfo(
        name: "Gri Küf",
        description: "Botrytis cinerea fungusunun neden olduğu, yüksek nemde hızla yayılan hastalık.",
        treatment: "Hava sirkülasyonu artırılmalı, nem azaltılmalı. İprodion veya fenheksamid uygulanabilir.",
        severity: "Orta",
        icon: "cloud.fill",
        color: .gray
    ),
    "Güneş Yanıklığı": DiseaseInfo(
        name: "Güneş Yanıklığı",
        description: "Yoğun güneş ışığı ve yüksek sıcaklığa maruz kalan meyvelerde beyaz-sarı lekeler oluşur.",
        treatment: "Gölgeleme ağları kullanılabilir. Meyve örtüsünü artıracak şekilde budama yapılmalı.",
        severity: "Düşük",
        icon: "sun.max.fill",
        color: .yellow
    ),
    "Kediyüzü": DiseaseInfo(
        name: "Kediyüzü (Catface)",
        description: "Çiçeklenme dönemindeki soğuk hava veya hormonal dengesizlik nedeniyle meyvelerde şekil bozukluğu.",
        treatment: "Sıcaklık 10°C altına düşmemeli. Dengeli azot-fosfor-potasyum beslemesi sağlanmalı.",
        severity: "Düşük",
        icon: "waveform.path.ecg",
        color: .pink
    ),
    "Mildiyö": DiseaseInfo(
        name: "Mildiyö",
        description: "Phytophthora infestans su küfü kaynaklı, tarihte büyük tahribata yol açmış yıkıcı hastalık.",
        treatment: "Koruyucu fungisitler (mankozeb, bakır) kullanılmalı. Dayanıklı çeşitler tercih edilmeli.",
        severity: "Kritik",
        icon: "humidity.fill",
        color: .teal
    ),
    "Yeşil Kurt": DiseaseInfo(
        name: "Yeşil Kurt",
        description: "Helicoverpa armigera larvası meyveleri içten delerek büyük ekonomik zarar verir.",
        treatment: "Bacillus thuringiensis (Bt) preparatları ve feromon tuzakları kullanılmalı.",
        severity: "Yüksek",
        icon: "ant.fill",
        color: .green
    )
]

// MARK: - App State
enum AppScreen: Equatable {
    case splash
    case main
    case analyzing
    case result(String, Float)
}

// MARK: - Root View
struct ContentView: View {
    @State private var screen: AppScreen = .splash
    @State private var selectedImage: UIImage?
    @State private var showImagePicker = false
    @State private var showCamera = false
    @State private var showActionSheet = false
    @State private var selectedTab = 0

    var body: some View {
        ZStack {
            AppTheme.bg.ignoresSafeArea()

            switch screen {
            case .splash:
                SplashView(screen: $screen)
                    .transition(.opacity)

            case .main:
                MainTabView(
                    selectedTab: $selectedTab,
                    showActionSheet: $showActionSheet,
                    selectedImage: $selectedImage,
                    showImagePicker: $showImagePicker,
                    showCamera: $showCamera
                )
                .transition(.opacity)

            case .analyzing:
                AnalyzingView(selectedImage: selectedImage)
                    .transition(.opacity)

            case .result(let d, let c):
                ResultView(
                    screen: $screen,
                    disease: d,
                    confidence: c,
                    image: selectedImage
                )
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .preferredColorScheme(.dark)
        .animation(.easeInOut(duration: 0.4), value: screen)
        .sheet(isPresented: $showImagePicker) {
            ImagePickerView(image: $selectedImage) { startAnalysis() }
        }
        .fullScreenCover(isPresented: $showCamera) {
            CameraView(image: $selectedImage) { startAnalysis() }
        }
        .confirmationDialog("Görüntü Kaynağı Seç", isPresented: $showActionSheet) {
            Button("Kamerayla Çek") { showCamera = true }
            Button("Galeriden Seç")  { showImagePicker = true }
            Button("İptal", role: .cancel) {}
        }
    }

    func startAnalysis() {
        guard let image = selectedImage else { return }
        screen = .analyzing

        DispatchQueue.global(qos: .userInitiated).async {
            guard let ci = CIImage(image: image) else {
                DispatchQueue.main.async { screen = .main }; return
            }
            guard let detectorModel = try? TomatoDetector(configuration: MLModelConfiguration()),
                  let vnModel = try? VNCoreMLModel(for: detectorModel.model) else {
                DispatchQueue.main.async { screen = .main }; return
            }

            let detectionRequest = VNCoreMLRequest(model: vnModel) { req, _ in
                let detections = req.results as? [VNRecognizedObjectObservation] ?? []
                let tomatoFound = detections.contains { $0.confidence > 0.4 }

                guard tomatoFound else {
                    DispatchQueue.main.async { screen = .result("__not_tomato__", 0.0) }
                    return
                }
                guard let classifier = try? TomatoClassifier(configuration: MLModelConfiguration()),
                      let vnc = try? VNCoreMLModel(for: classifier.model) else {
                    DispatchQueue.main.async { screen = .main }; return
                }
                let classifyReq = VNCoreMLRequest(model: vnc) { r, _ in
                    guard let top = (r.results as? [VNClassificationObservation])?.first else { return }
                    DispatchQueue.main.async { screen = .result(top.identifier, top.confidence) }
                }
                classifyReq.imageCropAndScaleOption = .centerCrop
                try? VNImageRequestHandler(ciImage: ci).perform([classifyReq])
            }
            detectionRequest.imageCropAndScaleOption = .scaleFit
            try? VNImageRequestHandler(ciImage: ci).perform([detectionRequest])
        }
    }
}

// MARK: - Splash View
struct SplashView: View {
    @Binding var screen: AppScreen
    @State private var logoScale: CGFloat = 0.4
    @State private var logoOpacity: Double = 0
    @State private var titleOpacity: Double = 0
    @State private var subtitleOpacity: Double = 0
    @State private var ringScale: CGFloat = 0.6
    @State private var ringOpacity: Double = 0
    @State private var pulseScale: CGFloat = 1.0

    var body: some View {
        ZStack {
            // Gerçek domates fotoğrafı arka plan
            Image("tomato_bg")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            // Karartma katmanı
            LinearGradient(
                colors: [
                    Color.black.opacity(0.55),
                    AppTheme.orangeDeep.opacity(0.7),
                    Color.black.opacity(0.85)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 28) {
                Spacer()

                // Halka animasyonları
                ZStack {
                    ForEach(0..<3) { i in
                        Circle()
                            .stroke(
                                AppTheme.orange.opacity(0.12 - Double(i) * 0.03),
                                lineWidth: 1.5
                            )
                            .frame(width: CGFloat(160 + i * 60), height: CGFloat(160 + i * 60))
                            .scaleEffect(ringScale)
                            .opacity(ringOpacity)
                    }

                    // Nabız çemberi
                    Circle()
                        .stroke(AppTheme.orange.opacity(0.25), lineWidth: 2)
                        .frame(width: 140, height: 140)
                        .scaleEffect(pulseScale)
                        .opacity(2 - pulseScale)

                    // Ana logo çerçevesi
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [AppTheme.orangeDeep, AppTheme.orange],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 110, height: 110)
                        .shadow(color: AppTheme.orange.opacity(0.6), radius: 30)

                    Image("Tomato1")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 70, height: 70)
                        .scaleEffect(logoScale)
                        .opacity(logoOpacity)
                }
                .frame(width: 300, height: 300)

                VStack(spacing: 10) {
                    Text("TomatoScan")
                        .font(.system(size: 38, weight: .black, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [AppTheme.amber, AppTheme.orange],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .opacity(titleOpacity)

                    Text("Yapay Zeka ile Bitki Sağlığı Analizi")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(AppTheme.textSub)
                        .opacity(subtitleOpacity)
                }

                Spacer()

                HStack(spacing: 6) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 11))
                        .foregroundColor(AppTheme.amber)
                    Text("Özgün Veri Setiyle Eğitildi")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(AppTheme.textSub)
                }
                .opacity(subtitleOpacity)
                .padding(.bottom, 50)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.6).delay(0.2)) {
                logoScale = 1.0
                logoOpacity = 1.0
                ringScale = 1.0
                ringOpacity = 1.0
            }
            withAnimation(.easeOut(duration: 0.5).delay(0.5)) {
                titleOpacity = 1.0
            }
            withAnimation(.easeOut(duration: 0.5).delay(0.75)) {
                subtitleOpacity = 1.0
            }
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true).delay(1.0)) {
                pulseScale = 1.25
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.6) {
                withAnimation { screen = .main }
            }
        }
    }
}

// MARK: - Main Tab View
struct MainTabView: View {
    @Binding var selectedTab: Int
    @Binding var showActionSheet: Bool
    @Binding var selectedImage: UIImage?
    @Binding var showImagePicker: Bool
    @Binding var showCamera: Bool

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                HomeTabView(showActionSheet: $showActionSheet)
                    .tag(0)

                EncyclopediaView(selectedTab: $selectedTab)
                    .tag(1)

                AboutView(selectedTab: $selectedTab)
                    .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            // Özel Tab Bar
            CustomTabBar(selected: $selectedTab, showActionSheet: $showActionSheet)
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

// MARK: - Custom Tab Bar
struct CustomTabBar: View {
    @Binding var selected: Int
    @Binding var showActionSheet: Bool

    var body: some View {
        HStack(spacing: 0) {
            // Sol — Ansiklopedi
            TabBarItem(icon: "book.pages.fill", label: "Ansiklopedi", index: 1, selected: $selected)

            // Orta — Tarama (düz, yükselmeden)
            Button {
                showActionSheet = true
            } label: {
                VStack(spacing: 4) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [AppTheme.orange, AppTheme.orangeDeep],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(width: 52, height: 52)
                            .shadow(color: AppTheme.orange.opacity(0.5), radius: 10, y: 3)
                        Image(systemName: "camera.viewfinder")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    Text("Tara")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(AppTheme.orange)
                }
            }
            .frame(maxWidth: .infinity)

            // Sağ — Hakkında
            TabBarItem(icon: "info.circle.fill", label: "Hakkında", index: 2, selected: $selected)
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 24)
        .background(
            ZStack {
                AppTheme.surface.opacity(0.97)
                Rectangle()
                    .fill(AppTheme.orange.opacity(0.15))
                    .frame(height: 1)
                    .frame(maxHeight: .infinity, alignment: .top)
            }
        )
        .shadow(color: .black.opacity(0.5), radius: 16, y: -2)
    }
}

struct TabBarItem: View {
    let icon: String
    let label: String
    let index: Int
    @Binding var selected: Int
    var isSelected: Bool { selected == index }

    var body: some View {
        Button { withAnimation(.spring(response: 0.3)) { selected = index } } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: isSelected ? .bold : .regular))
                    .foregroundColor(isSelected ? AppTheme.orange : AppTheme.textSub)
                Text(label)
                    .font(.system(size: 10, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? AppTheme.orange : AppTheme.textSub)
            }
            .frame(maxWidth: .infinity)
        }
    }
}

// MARK: - Home Tab View
struct HomeTabView: View {
    @Binding var showActionSheet: Bool
    @State private var headerAppear = false
    @State private var cardsAppear  = false

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .top) {
                // 1) Arka plan — tam ekran
                Image("tomato_bg2")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()

                Color.black.opacity(0.70)
                    .frame(width: geo.size.width, height: geo.size.height)

                // 2) İçerik scroll
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 20) {

                        // ── Header ──
                        HStack(alignment: .center) {
                            VStack(alignment: .leading, spacing: 3) {
                                        Text("TomatoScan")
                                    .font(.system(size: 26, weight: .black, design: .rounded))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [AppTheme.amber, AppTheme.orange],
                                            startPoint: .leading, endPoint: .trailing
                                        )
                                    )
                            }
                            Spacer()
                            ZStack {
                                Circle()
                                    .fill(AppTheme.surface.opacity(0.8))
                                    .frame(width: 44, height: 44)
                                Image("Tomato1")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 30, height: 30)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, geo.safeAreaInsets.top + 12)
                        .opacity(headerAppear ? 1 : 0)
                        .offset(y: headerAppear ? 0 : -16)

                        // ── Hero Kart ──
                        HeroScanCard(showActionSheet: $showActionSheet)
                            .padding(.horizontal, 16)
                            .opacity(cardsAppear ? 1 : 0)
                            .offset(y: cardsAppear ? 0 : 24)

                        // ── Nasıl Geliştirildi — ÖN PLAN ──
                        VStack(spacing: 0) {
                            HStack(spacing: 8) {
                                Image(systemName: "cpu.fill")
                                    .font(.system(size: 15))
                                    .foregroundColor(AppTheme.orange)
                                Text("Nasıl Geliştirildi?")
                                    .font(.system(size: 15, weight: .black, design: .rounded))
                                    .foregroundColor(.white)
                                Spacer()
                            }
                            .padding(.bottom, 14)

                            TechStepRow(number: "1", icon: "camera.on.rectangle.fill", color: AppTheme.orange,
                                        title: "Veri Toplama",
                                        desc: "Domates hastalıklarına ait görüntüler sıfırdan bizzat toplanarak özgün bir veri seti oluşturuldu.")
                            DashedDivider()
                            TechStepRow(number: "2", icon: "square.stack.3d.up.fill", color: AppTheme.amber,
                                        title: "Transfer Learning",
                                        desc: "EfficientNetV2 mimarisi üzerine transfer learning uygulanarak model domates hastalıklarına özelleştirildi.")
                            DashedDivider()
                            TechStepRow(number: "3", icon: "waveform.path.ecg", color: Color(red: 0.4, green: 0.6, blue: 1.0),
                                        title: "Model Eğitimi",
                                        desc: "%95+ doğruluk oranına ulaşana kadar fine-tuning ile model optimize edildi.")
                            DashedDivider()
                            TechStepRow(number: "4", icon: "iphone", color: Color(red: 0.2, green: 0.8, blue: 0.5),
                                        title: "Mobil Entegrasyon",
                                        desc: "Eğitilen model mobil cihaza entegre edilerek internet bağlantısı olmadan çalışır hale getirildi.")
                        }
                        .padding(18)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(AppTheme.card)
                                .overlay(RoundedRectangle(cornerRadius: 20)
                                    .stroke(AppTheme.orange.opacity(0.2), lineWidth: 1))
                        )
                        .padding(.horizontal, 16)
                        .opacity(cardsAppear ? 1 : 0)

                        // ── İstatistikler ──
                        HStack(spacing: 10) {
                            StatCard(value: "10+", label: "Hastalık\nTanınıyor", icon: "waveform.path.ecg.rectangle.fill")
                            StatCard(value: "AI",  label: "Özgün\nModel",    icon: "brain.fill")
                            StatCard(value: "99%", label: "Analiz\nHızı",        icon: "bolt.fill")
                        }
                        .padding(.horizontal, 16)
                        .opacity(cardsAppear ? 1 : 0)

                        // ── Nasıl Çalışır ──
                        VStack(alignment: .leading, spacing: 10) {
                            SectionHeader(title: "Nasıl Çalışır?", subtitle: " ")
                            HowItWorksCard(step: 1, icon: "camera.fill",
                                           title: "Fotoğraf Çek",
                                           desc: "Hastalıklı yaprağı net ışıkta fotoğrafla.",
                                           color: AppTheme.orange)
                            HowItWorksCard(step: 2, icon: "cpu.fill",
                                           title: "Yapay Zeka Analiz Eder",
                                           desc: "Özel eğitilmiş model görüntüyü saniyeler içinde işler.",
                                           color: AppTheme.amber)
                            HowItWorksCard(step: 3, icon: "checkmark.seal.fill",
                                           title: "Sonucu Gör",
                                           desc: "Hastalık adı ve tedavi önerileri ekrana gelir.",
                                           color: Color(red: 0.2, green: 0.8, blue: 0.5))
                        }
                        .padding(.horizontal, 16)
                        .opacity(cardsAppear ? 1 : 0)

                        // ── İpuçları ──
                        VStack(alignment: .leading, spacing: 10) {
                            SectionHeader(title: "Tarama İpuçları", subtitle: "Daha iyi sonuç için")
                            TipRow(icon: "sun.max.fill",         color: .yellow,        text: "İyi aydınlatma en doğru sonucu verir")
                            TipRow(icon: "viewfinder.circle.fill", color: AppTheme.orange, text: "Yaprağı ortala, bulanık olmasın")
                            TipRow(icon: "arrow.up.left.and.arrow.down.right", color: .teal, text: "Yakın çekim daha fazla detay sağlar")
                        }
                        .padding(.horizontal, 16)
                        .opacity(cardsAppear ? 1 : 0)

                        // Tab bar yüksekliği kadar boşluk
                        Spacer().frame(height: 90)
                    }
                }
            }
            .ignoresSafeArea()
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5))            { headerAppear = true }
            withAnimation(.easeOut(duration: 0.6).delay(0.15)) { cardsAppear  = true }
        }
    }
}

// ── Hero Kart ──
struct HeroScanCard: View {
    @Binding var showActionSheet: Bool
    @State private var glow = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 22)
                .fill(
                    LinearGradient(
                        colors: [AppTheme.orangeDeep, Color(red: 0.5, green: 0.05, blue: 0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .stroke(AppTheme.orange.opacity(0.3), lineWidth: 1)
                )
                .shadow(color: AppTheme.orangeDeep.opacity(0.5), radius: 20, y: 6)

            // Dekoratif daireler
            ZStack {
                Circle()
                    .fill(AppTheme.orange.opacity(0.12))
                    .frame(width: 200, height: 200)
                    .offset(x: 80, y: -40)
                Circle()
                    .fill(AppTheme.amber.opacity(0.08))
                    .frame(width: 140, height: 140)
                    .offset(x: 100, y: 50)
            }

            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Bitkini Tara\nAnında Öğren")
                        .font(.system(size: 21, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .lineSpacing(4)

                    Text("Yapay zeka ile hastalık tespiti")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.65))

                    HStack(spacing: 5) {
                        Image(systemName: "arrow.down.circle.fill")
                            .font(.system(size: 11))
                            .foregroundColor(AppTheme.amber)
                        Text("Alt menüden taramayı başlat")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.white.opacity(0.5))
                    }
                }

                Spacer()

                ZStack {
                    Circle()
                        .fill(.white.opacity(0.12))
                        .frame(width: 88, height: 88)
                        .scaleEffect(glow ? 1.12 : 1.0)
                        .opacity(glow ? 0.0 : 0.12)

                    Circle()
                        .fill(.white.opacity(0.15))
                        .frame(width: 74, height: 74)

                    Image("Tomato1")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 58, height: 58)
                }
            }
            .padding(22)
        }
        .frame(height: 175)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: false)) {
                glow = true
            }
        }
    }
}

// ── Mini Stat Badge ──
struct MiniStatBadge: View {
    let emoji: String
    let label: String

    var body: some View {
        HStack(spacing: 5) {
            Text(emoji).font(.system(size: 12))
            Text(label)
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(.white.opacity(0.85))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(.white.opacity(0.15))
        .clipShape(Capsule())
    }
}

// ── Stat Kart ──
struct StatCard: View {
    let value: String
    let label: String
    let icon: String

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundColor(AppTheme.orange)
            Text(value)
                .font(.system(size: 22, weight: .black, design: .rounded))
                .foregroundColor(.white)
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(AppTheme.textSub)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(AppTheme.card)
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(AppTheme.orange.opacity(0.15), lineWidth: 1))
        )
    }
}

// ── Section Header ──
struct SectionHeader: View {
    let title: String
    let subtitle: String
    var body: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.system(size: 12))
                    .foregroundColor(AppTheme.textSub)
            }
            Spacer()
        }
    }
}

// ── How It Works ──
struct HowItWorksCard: View {
    let step: Int
    let icon: String
    let title: String
    let desc: String
    let color: Color

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(color.opacity(0.15))
                    .frame(width: 52, height: 52)
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(color)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.white)
                Text(desc)
                    .font(.system(size: 13))
                    .foregroundColor(AppTheme.textSub)
                    .lineSpacing(2)
            }

            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(AppTheme.card)
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(color.opacity(0.12), lineWidth: 1))
        )
    }
}

// ── Tip Row ──
struct TipRow: View {
    let icon: String
    let color: Color
    let text: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(color)
                .frame(width: 32)
            Text(text)
                .font(.system(size: 14))
                .foregroundColor(AppTheme.textSub)
            Spacer()
        }
        .padding(14)
        .background(AppTheme.card.opacity(0.8))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - Encyclopedia View
struct EncyclopediaView: View {
    @Binding var selectedTab: Int
    @State private var search = ""

    var filtered: [(String, DiseaseInfo)] {
        let all = diseaseDatabase.sorted { $0.value.name < $1.value.name }
        if search.isEmpty { return all }
        return all.filter { $0.value.name.localizedCaseInsensitiveContains(search) }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {

                // Header
                VStack(alignment: .leading, spacing: 10) {
                    // Geri butonu — en üstte solda
                    Button {
                        withAnimation { selectedTab = 0 }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 12, weight: .semibold))
                            Text("Ana Sayfa")
                                .font(.system(size: 13, weight: .semibold))
                        }
                        .foregroundColor(AppTheme.orange)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(AppTheme.card)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(AppTheme.orange.opacity(0.3), lineWidth: 1))
                    }

                    // Başlık
                    Text("Hastalık")
                        .font(.system(size: 30, weight: .black, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(colors: [AppTheme.amber, AppTheme.orange],
                                           startPoint: .leading, endPoint: .trailing)
                        )
                    Text("Ansiklopedisi")
                        .font(.system(size: 30, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                    Text("\(diseaseDatabase.count) hastalık kayıtlı")
                        .font(.system(size: 13))
                        .foregroundColor(AppTheme.textSub)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.top, 60)

                // Arama
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(AppTheme.textSub)
                    TextField("Hastalık ara...", text: $search)
                        .foregroundColor(.white)
                        .tint(AppTheme.orange)
                }
                .padding(14)
                .background(AppTheme.card)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(AppTheme.orange.opacity(0.2), lineWidth: 1))
                .padding(.horizontal, 20)

                // Liste
                ForEach(filtered, id: \.0) { key, info in
                    DiseaseCard(info: info)
                        .padding(.horizontal, 20)
                }

                Spacer().frame(height: 120)
            }
        }
        .background(AppTheme.bg.ignoresSafeArea())
    }
}

struct DiseaseCard: View {
    let info: DiseaseInfo
    @State private var expanded = false

    var severityColor: Color {
        switch info.severity {
        case "Kritik": return .red
        case "Yüksek": return .orange
        case "Orta": return .yellow
        default: return .green
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { withAnimation(.spring(response: 0.35)) { expanded.toggle() } } label: {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(info.color.opacity(0.2))
                            .frame(width: 46, height: 46)
                        Image(systemName: info.icon)
                            .font(.system(size: 20))
                            .foregroundColor(info.color)
                    }

                    VStack(alignment: .leading, spacing: 3) {
                        Text(info.name)
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                        HStack(spacing: 6) {
                            Circle().fill(severityColor).frame(width: 6, height: 6)
                            Text(info.severity)
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(severityColor)
                        }
                    }

                    Spacer()

                    Image(systemName: expanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(AppTheme.textSub)
                }
                .padding(16)
            }
            .buttonStyle(PlainButtonStyle())

            if expanded {
                Divider().background(AppTheme.orange.opacity(0.15)).padding(.horizontal, 16)

                VStack(alignment: .leading, spacing: 14) {
                    InfoBlock(label: "Açıklama", text: info.description, icon: "doc.text.fill", color: AppTheme.orange)
                    InfoBlock(label: "Tedavi", text: info.treatment, icon: "cross.circle.fill", color: Color(red: 0.2, green: 0.8, blue: 0.5))
                }
                .padding(16)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(AppTheme.card)
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(info.color.opacity(0.15), lineWidth: 1))
        )
    }
}

struct InfoBlock: View {
    let label: String
    let text: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: icon).font(.system(size: 12)).foregroundColor(color)
                Text(label).font(.system(size: 12, weight: .bold)).foregroundColor(color)
            }
            Text(text)
                .font(.system(size: 13))
                .foregroundColor(AppTheme.textSub)
                .lineSpacing(3)
        }
    }
}

// MARK: - About View
struct AboutView: View {
    @Binding var selectedTab: Int

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {

                // Geri butonu
                HStack {
                    Button {
                        withAnimation { selectedTab = 0 }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 12, weight: .semibold))
                            Text("Ana Sayfa")
                                .font(.system(size: 13, weight: .semibold))
                        }
                        .foregroundColor(AppTheme.orange)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(AppTheme.card)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(AppTheme.orange.opacity(0.3), lineWidth: 1))
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 60)

                // Logo bölümü
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(LinearGradient(
                                colors: [AppTheme.orangeDeep, AppTheme.orange],
                                startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 100, height: 100)
                            .shadow(color: AppTheme.orange.opacity(0.5), radius: 24)
                        Image("Tomato1")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 64, height: 64)
                    }

                    Text("TomatoScan")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(colors: [AppTheme.amber, AppTheme.orange],
                                           startPoint: .leading, endPoint: .trailing)
                        )

                    Text("Versiyon 1.0")
                        .font(.system(size: 13))
                        .foregroundColor(AppTheme.textSub)
                }
                .padding(.top, 70)

                // Açıklama
                Text("TomatoScan, domates bitkilerinde hastalık tespiti yapan özgün yapay zeka destekli bir mobil uygulamadır. Sıfırdan toplanan veri seti ve transfer learning yöntemiyle geliştirilen model, 10'dan fazla hastalığı yüksek doğrulukla tespit eder.")
                    .font(.system(size: 14))
                    .foregroundColor(AppTheme.textSub)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 28)

                // Özellikler
                VStack(spacing: 10) {
                    AboutFeatureRow(icon: "bolt.fill",           color: AppTheme.amber,  text: "Saniyeler içinde analiz sonucu")
                    AboutFeatureRow(icon: "lock.shield.fill",    color: .teal,            text: "Veriler cihazdan çıkmaz, tam gizlilik")
                    AboutFeatureRow(icon: "camera.fill",         color: .purple,          text: "Kamera ve galeri desteği")
                    AboutFeatureRow(icon: "book.pages.fill",     color: Color(red: 0.2, green: 0.8, blue: 0.5), text: "10+ hastalık ansiklopedisi")
                }
                .padding(.horizontal, 20)

                // Alt bilgi
                VStack(spacing: 6) {
                    Text("Geliştirici")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(AppTheme.textSub)
                    Text("Ayşe Sude Özkaynak")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                }
                .padding(.top, 6)

                Spacer().frame(height: 120)
            }
        }
        .background(AppTheme.bg.ignoresSafeArea())
    }
}

struct TechStepRow: View {
    let number: String
    let icon: String
    let color: Color
    let title: String
    let desc: String

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: icon)
                    .font(.system(size: 17))
                    .foregroundColor(color)
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(number + ".")
                        .font(.system(size: 11, weight: .black))
                        .foregroundColor(color)
                    Text(title)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                }
                Text(desc)
                    .font(.system(size: 12))
                    .foregroundColor(AppTheme.textSub)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, 4)
    }
}

struct DashedDivider: View {
    var body: some View {
        Rectangle()
            .fill(AppTheme.orange.opacity(0.12))
            .frame(height: 1)
            .padding(.vertical, 10)
            .padding(.leading, 54)
    }
}

struct AboutFeatureRow: View {
    let icon: String
    let color: Color
    let text: String

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(color.opacity(0.15))
                    .frame(width: 38, height: 38)
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(color)
            }
            Text(text)
                .font(.system(size: 14))
                .foregroundColor(.white)
            Spacer()
        }
        .padding(14)
        .background(AppTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - Analyzing View
struct AnalyzingView: View {
    let selectedImage: UIImage?
    @State private var rotation = 0.0
    @State private var scanY: CGFloat = -90
    @State private var pulse = false
    @State private var dotIndex = 0
    let timer = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()

    var loadingDots: String {
        String(repeating: "●", count: dotIndex + 1) + String(repeating: "○", count: 2 - dotIndex)
    }

    var body: some View {
        ZStack {
            AppTheme.bg.ignoresSafeArea()

            RadialGradient(colors: [AppTheme.orangeDeep.opacity(0.3), AppTheme.bg],
                           center: .center, startRadius: 10, endRadius: 300)
            .ignoresSafeArea()

            VStack(spacing: 40) {
                // Başlık
                VStack(spacing: 8) {
                    Text("Analiz Ediliyor")
                        .font(.system(size: 30, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                    Text("Yapay zeka modeli işliyor \(loadingDots)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(AppTheme.textSub)
                }

                // Görüntü + Tarama
                ZStack {
                    // Dış halkalar
                    ForEach(0..<3) { i in
                        Circle()
                            .stroke(AppTheme.orange.opacity(0.1 + Double(i) * 0.05), lineWidth: 1.5)
                            .frame(width: CGFloat(220 + i * 30), height: CGFloat(220 + i * 30))
                            .scaleEffect(pulse ? 1.05 : 1.0)
                    }

                    // Dönen çerçeve
                    Circle()
                        .trim(from: 0, to: 0.7)
                        .stroke(
                            AngularGradient(colors: [AppTheme.orange, AppTheme.amber, AppTheme.orange.opacity(0)],
                                            center: .center),
                            style: StrokeStyle(lineWidth: 3, lineCap: .round)
                        )
                        .frame(width: 200, height: 200)
                        .rotationEffect(.degrees(rotation))

                    // Görüntü
                    if let img = selectedImage {
                        Image(uiImage: img)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 175, height: 175)
                            .clipShape(Circle())
                            .overlay(
                                // Tarama çizgisi
                                Rectangle()
                                    .fill(
                                        LinearGradient(
                                            colors: [AppTheme.orange.opacity(0), AppTheme.amber, AppTheme.orange.opacity(0)],
                                            startPoint: .leading, endPoint: .trailing
                                        )
                                    )
                                    .frame(height: 2)
                                    .offset(y: scanY)
                                    .clipped()
                            )
                            .clipShape(Circle())
                    } else {
                        Circle()
                            .fill(AppTheme.card)
                            .frame(width: 175, height: 175)
                            .overlay(Image(systemName: "leaf.fill").font(.system(size: 50)).foregroundColor(AppTheme.orange))
                    }
                }
                .frame(width: 300, height: 300)

                // İlerleme adımları
                VStack(spacing: 14) {
                    ProgressStep(label: "Görüntü hazırlanıyor", done: true)
                    ProgressStep(label: "Domates tespiti yapılıyor", done: true)
                    ProgressStep(label: "Hastalık sınıflandırılıyor", done: false)
                }
                .padding(.horizontal, 40)
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 1.8).repeatForever(autoreverses: false)) { rotation = 360 }
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) { pulse = true }
            withAnimation(.easeInOut(duration: 1.0).repeatForever()) {
                scanY = 90
            }
        }
        .onReceive(timer) { _ in dotIndex = (dotIndex + 1) % 3 }
    }
}

struct ProgressStep: View {
    let label: String
    let done: Bool

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(done ? AppTheme.orange : AppTheme.card)
                    .frame(width: 22, height: 22)
                if done {
                    Image(systemName: "checkmark")
                        .font(.system(size: 10, weight: .black))
                        .foregroundColor(.white)
                } else {
                    Circle()
                        .fill(AppTheme.orange)
                        .frame(width: 8, height: 8)
                }
            }
            Text(label)
                .font(.system(size: 14, weight: done ? .semibold : .regular))
                .foregroundColor(done ? .white : AppTheme.textSub)
            Spacer()
        }
    }
}

// MARK: - Result View
struct ResultView: View {
    @Binding var screen: AppScreen
    let disease: String
    let confidence: Float
    let image: UIImage?

    var isHealthy: Bool   { disease == "Sağlıklı" || disease == "sağlıklı" }
    var isNotTomato: Bool { disease == "__not_tomato__" || disease == "domates_degil" }
    var isUnknown: Bool   { !isNotTomato && confidence < 0.70 }
    var info: DiseaseInfo? { diseaseDatabase[disease] }

    var statusColor: Color {
        if isNotTomato || isUnknown { return .gray }
        if isHealthy { return Color(red: 0.2, green: 0.85, blue: 0.45) }
        return info?.color ?? AppTheme.orange
    }

    var statusIcon: String {
        if isNotTomato { return "xmark.circle.fill" }
        if isUnknown   { return "questionmark.circle.fill" }
        if isHealthy   { return "checkmark.seal.fill" }
        return "exclamationmark.triangle.fill"
    }

    var displayName: String {
        if isNotTomato { return "Domates Bulunamadı" }
        if isUnknown   { return "Sonuç Belirsiz" }
        return info?.name ?? disease
    }

    var body: some View {
        ZStack(alignment: .top) {
            AppTheme.bg.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {

                    // ── Görüntü Başlık ──
                    ZStack(alignment: .topLeading) {
                        // Color.clear genişliği ekranla sınırlar; görsel overlay olarak doldurur
                        Color.clear
                            .frame(height: 280)
                            .overlay {
                                if let img = image {
                                    Image(uiImage: img)
                                        .resizable()
                                        .scaledToFill()
                                } else {
                                    AppTheme.card
                                }
                            }
                            .clipped()
                            .overlay(
                                LinearGradient(
                                    colors: [.black.opacity(0.25), .clear, AppTheme.bg],
                                    startPoint: .top, endPoint: .bottom
                                )
                            )

                        // Geri butonu
                        Button {
                            screen = .main
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "chevron.left")
                                Text("Geri")
                            }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(.ultraThinMaterial)
                            .clipShape(Capsule())
                        }
                        .padding(.top, 60)
                        .padding(.leading, 20)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 280)

                    // ── Sonuç Bandı ──
                    HStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(statusColor.opacity(0.2))
                                .frame(width: 52, height: 52)
                            Image(systemName: statusIcon)
                                .font(.system(size: 26))
                                .foregroundColor(statusColor)
                        }

                        VStack(alignment: .leading, spacing: 5) {
                            Text(displayName)
                                .font(.system(size: 19, weight: .black, design: .rounded))
                                .foregroundColor(.white)
                                .fixedSize(horizontal: false, vertical: true)
                            if !isNotTomato && !isUnknown {
                                HStack(spacing: 6) {
                                    Text("Güven")
                                        .font(.system(size: 12))
                                        .foregroundColor(AppTheme.textSub)
                                    ConfidenceBar(value: confidence)
                                    Text("%\(Int(confidence * 100))")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(statusColor)
                                }
                            }
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity)
                    .background(AppTheme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .padding(.horizontal, 16)

                    // ── İçerik ──
                    VStack(spacing: 14) {
                        if isNotTomato {
                            ResultMessageCard(
                                icon: "camera.viewfinder",
                                title: "Domates Tespit Edilemedi",
                                message: "Fotoğrafta domates yaprak veya meyvesi bulunamadı. Lütfen daha net ve yakın bir çekim yapın.",
                                color: .gray
                            )
                        } else if isUnknown {
                            ResultMessageCard(
                                icon: "light.max",
                                title: "Sonuç Yetersiz",
                                message: "Model yeterli güvenle sonuç üretemedi. Daha iyi bir aydınlatma ortamında tekrar deneyin.",
                                color: .yellow
                            )
                        } else if isHealthy {
                            ResultMessageCard(
                                icon: "checkmark.seal.fill",
                                title: "Bitkiniz Sağlıklı!",
                                message: "Yapay zeka analizi sonucunda bitkide herhangi bir hastalık belirtisi saptanamadı. Bakımına devam edin.",
                                color: Color(red: 0.2, green: 0.85, blue: 0.45)
                            )
                        } else if let details = info {
                            ResultDetailCard(
                                icon: "doc.text.fill",
                                label: "Hastalık Hakkında",
                                content: details.description,
                                color: AppTheme.orange
                            )
                            ResultDetailCard(
                                icon: "cross.circle.fill",
                                label: "Tedavi Yöntemi",
                                content: details.treatment,
                                color: Color(red: 0.2, green: 0.8, blue: 0.5)
                            )
                            SeverityBadge(severity: details.severity, color: details.color)
                        }

                        // Yeni Tarama butonu
                        Button {
                            screen = .main
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "camera.viewfinder")
                                    .font(.system(size: 16, weight: .bold))
                                Text("Yeni Tarama Yap")
                                    .font(.system(size: 16, weight: .bold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(
                                LinearGradient(colors: [AppTheme.orangeDeep, AppTheme.orange],
                                               startPoint: .leading, endPoint: .trailing)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .shadow(color: AppTheme.orange.opacity(0.5), radius: 14, y: 5)
                        }
                        .padding(.top, 6)
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 50)
                }
            }
        }
        .ignoresSafeArea(edges: .top)
    }
}

struct ConfidenceBar: View {
    let value: Float
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 3).fill(AppTheme.card).frame(height: 5)
                RoundedRectangle(cornerRadius: 3)
                    .fill(LinearGradient(colors: [AppTheme.orange, AppTheme.amber],
                                         startPoint: .leading, endPoint: .trailing))
                    .frame(width: geo.size.width * CGFloat(value), height: 5)
            }
        }
        .frame(width: 80, height: 5)
    }
}

struct ResultMessageCard: View {
    let icon: String
    let title: String
    let message: String
    let color: Color

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 40))
                .foregroundColor(color)
            Text(title)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
            Text(message)
                .font(.system(size: 14))
                .foregroundColor(AppTheme.textSub)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(AppTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

struct ResultDetailCard: View {
    let icon: String
    let label: String
    let content: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: icon).foregroundColor(color)
                Text(label)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(color)
            }
            Text(content)
                .font(.system(size: 14))
                .foregroundColor(AppTheme.textSub)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(color.opacity(0.15), lineWidth: 1))
    }
}

struct SeverityBadge: View {
    let severity: String
    let color: Color

    var bgColor: Color {
        switch severity {
        case "Kritik": return .red
        case "Yüksek": return .orange
        case "Orta": return .yellow
        default: return .green
        }
    }

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.shield.fill")
                .foregroundColor(bgColor)
                .font(.system(size: 18))
            VStack(alignment: .leading, spacing: 2) {
                Text("Risk Seviyesi")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(AppTheme.textSub)
                Text(severity)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(bgColor)
            }
            Spacer()
            Capsule()
                .fill(bgColor.opacity(0.2))
                .overlay(Capsule().stroke(bgColor.opacity(0.4), lineWidth: 1))
                .frame(width: 60, height: 26)
                .overlay(
                    Text(severity)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(bgColor)
                )
        }
        .padding(16)
        .background(AppTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}

// MARK: - Image Picker
struct ImagePickerView: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    var onSelected: () -> Void
    @Environment(\.dismiss) var dismiss

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var cfg = PHPickerConfiguration(); cfg.filter = .images
        let p = PHPickerViewController(configuration: cfg)
        p.delegate = context.coordinator
        return p
    }
    func updateUIViewController(_ vc: PHPickerViewController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let p: ImagePickerView
        init(_ p: ImagePickerView) { self.p = p }
        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            p.dismiss()
            guard let prov = results.first?.itemProvider,
                  prov.canLoadObject(ofClass: UIImage.self) else { return }
            prov.loadObject(ofClass: UIImage.self) { img, _ in
                DispatchQueue.main.async { self.p.image = img as? UIImage; self.p.onSelected() }
            }
        }
    }
}

// MARK: - Camera View
struct CameraView: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    var onSelected: () -> Void
    @Environment(\.dismiss) var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let p = UIImagePickerController()
        p.sourceType = .camera
        p.delegate = context.coordinator
        return p
    }
    func updateUIViewController(_ vc: UIImagePickerController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let p: CameraView
        init(_ p: CameraView) { self.p = p }
        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            p.dismiss()
            if let img = info[.originalImage] as? UIImage {
                DispatchQueue.main.async { self.p.image = img; self.p.onSelected() }
            }
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { p.dismiss() }
    }
}
