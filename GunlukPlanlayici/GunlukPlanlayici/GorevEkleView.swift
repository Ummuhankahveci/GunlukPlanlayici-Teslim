import SwiftUI
import SwiftData
import UserNotifications

struct GorevEkleView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    var duzenlenecekGorev: Gorev? = nil
    
    @State private var baslik = ""
    @State private var aciklama = ""
    @State private var tarih = Date()
    @State private var secilenKategori = "Genel"
    let kategoriler = ["Genel", "İş", "Alışveriş", "Spor", "Sağlık", "Okul"]

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Ne Yapılacak?")) {
                    TextField("Başlık", text: $baslik)
                    TextField("Detay", text: $aciklama)
                }
                Section(header: Text("Kategori")) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(kategoriler, id: \.self) { kategori in
                                Button(action: { secilenKategori = kategori }) {
                                    Text(kategori).padding(.horizontal, 12).padding(.vertical, 6)
                                        .background(secilenKategori == kategori ? Color.blue : Color.gray.opacity(0.2))
                                        .foregroundColor(secilenKategori == kategori ? .white : .black).cornerRadius(8)
                                }.buttonStyle(PlainButtonStyle())
                            }
                        }
                    }
                }
                Section(header: Text("Zaman")) { DatePicker("Tarih ve Saat", selection: $tarih, displayedComponents: [.date, .hourAndMinute]) }
            }
            .navigationTitle(duzenlenecekGorev == nil ? "Yeni Görev" : "Görevi Düzenle")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Vazgeç") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button(duzenlenecekGorev == nil ? "Kaydet" : "Güncelle") { kaydetVeyaGuncelle() }.disabled(baslik.isEmpty) }
            }
            .onAppear {
                if let gorev = duzenlenecekGorev { baslik = gorev.baslik; aciklama = gorev.aciklama; tarih = gorev.tarih; secilenKategori = gorev.kategori }
            }
        }
    }
    
    func kaydetVeyaGuncelle() {
        if let gorev = duzenlenecekGorev {
            gorev.baslik = baslik; gorev.aciklama = aciklama; gorev.tarih = tarih; gorev.kategori = secilenKategori
        } else {
            let yeniGorev = Gorev(baslik: baslik, aciklama: aciklama, tarih: tarih, tamamlandi: false, kategori: secilenKategori)
            modelContext.insert(yeniGorev)
        }
        bildirimOlustur(baslik: baslik, tarih: tarih)
        dismiss()
    }
    
    private func bildirimOlustur(baslik: String, tarih: Date) {
        let icerik = UNMutableNotificationContent(); icerik.title = "Hatırlatıcı 🔔"; icerik.body = baslik; icerik.sound = .default
        let bilesenler = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: tarih)
        let tetikleyici = UNCalendarNotificationTrigger(dateMatching: bilesenler, repeats: false)
        let istek = UNNotificationRequest(identifier: UUID().uuidString, content: icerik, trigger: tetikleyici)
        UNUserNotificationCenter.current().add(istek)
    }
}
