import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Gorev.tarih, order: .forward) private var tumGorevler: [Gorev]
    @State private var arananKelime = ""; @State private var secilenFiltre = "Tümü"
    @State private var eklemeEkraniAcik = false; @State private var secilenGorevDuzenle: Gorev?
    
    private func gorevleriFiltrele() -> [Gorev] {
        var sonuc: [Gorev] = []
        switch secilenFiltre {
        case "Tümü": sonuc = tumGorevler
        case "Tamamlananlar": sonuc = tumGorevler.filter { $0.tamamlandi }
        case "Bekleyenler": sonuc = tumGorevler.filter { !$0.tamamlandi }
        default: sonuc = tumGorevler.filter { $0.kategori == secilenFiltre }
        }
        if arananKelime.isEmpty { return sonuc }
        return sonuc.filter { $0.baslik.localizedCaseInsensitiveContains(arananKelime) || $0.kategori.localizedCaseInsensitiveContains(arananKelime) }
    }
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                LinearGradient(gradient: Gradient(colors: [Color.blue.opacity(0.05), Color.blue.opacity(0.2)]), startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        if arananKelime.isEmpty {
                            VStack(alignment: .leading) {
                                Text("Merhaba 👋").font(.largeTitle).fontWeight(.bold)
                                Text(Date().formatted(date: .complete, time: .omitted)).foregroundColor(.gray)
                            }.padding(.horizontal).padding(.top)
                        }
                        HStack { Text("Görevler").font(.title3).fontWeight(.bold); Spacer(); Text("\(gorevleriFiltrele().count) adet").font(.caption).foregroundColor(.gray) }.padding(.horizontal)
                        ForEach(gorevleriFiltrele()) { gorev in
                            GorevKartiView(gorev: gorev, silmeIslemi: { withAnimation { modelContext.delete(gorev) } })
                                .onTapGesture { secilenGorevDuzenle = gorev }
                        }
                        if gorevleriFiltrele().isEmpty { ContentUnavailableView("Görev Bulunamadı", systemImage: "magnifyingglass") }
                        Spacer().frame(height: 80)
                    }
                }
                Button(action: { eklemeEkraniAcik = true }) { Image(systemName: "plus").font(.title).foregroundColor(.white).frame(width: 60, height: 60).background(Color.blue).clipShape(Circle()).shadow(radius: 5) }.padding()
            }
            .navigationTitle(arananKelime.isEmpty ? "" : "Arama").searchable(text: $arananKelime, prompt: "Ara...")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { NavigationLink(destination: IstatistikView()) { Image(systemName: "chart.pie.fill").foregroundColor(.blue) } }
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Picker("Filtrele", selection: $secilenFiltre) {
                            Text("Tümü").tag("Tümü"); Divider()
                            Text("İş").tag("İş"); Text("Okul").tag("Okul"); Text("Alışveriş").tag("Alışveriş"); Text("Spor").tag("Spor"); Text("Sağlık").tag("Sağlık"); Divider()
                            Text("Tamamlananlar").tag("Tamamlananlar"); Text("Bekleyenler").tag("Bekleyenler")
                        }
                    } label: { Image(systemName: secilenFiltre == "Tümü" ? "line.3.horizontal.decrease.circle" : "line.3.horizontal.decrease.circle.fill").foregroundColor(.blue) }
                }
            }
            .sheet(isPresented: $eklemeEkraniAcik) { GorevEkleView(duzenlenecekGorev: nil) }
            .sheet(item: $secilenGorevDuzenle) { gorev in GorevEkleView(duzenlenecekGorev: gorev) }
            .onAppear { UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { _, _ in } }
        }
    }
}
