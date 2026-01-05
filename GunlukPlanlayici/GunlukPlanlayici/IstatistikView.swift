import SwiftUI
import SwiftData
import Charts

struct IstatistikView: View {
    @Query private var gorevler: [Gorev]
    
    struct KategoriVerisi: Identifiable { var id = UUID(); var isim: String; var adet: Int; var renk: Color }
    
    var grafikVerisi: [KategoriVerisi] {
        let gruplanmis = Dictionary(grouping: gorevler, by: { $0.kategori })
        return gruplanmis.map { (kategori, gorevler) in KategoriVerisi(isim: kategori, adet: gorevler.count, renk: renkVer(kategori)) }.sorted { $0.adet > $1.adet }
    }
    
    func renkVer(_ kategori: String) -> Color {
        switch kategori { case "İş": return .blue; case "Alışveriş": return .pink; case "Spor": return .orange; case "Sağlık": return .green; case "Okul": return .purple; default: return .gray }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if gorevler.isEmpty { Text("Veri yok") } else {
                        Chart(grafikVerisi) { veri in
                            SectorMark(angle: .value("Adet", veri.adet), innerRadius: .ratio(0.5), angularInset: 1.5)
                                .foregroundStyle(veri.renk)
                                .annotation(position: .overlay) { Text("\(veri.adet)").foregroundColor(.white).fontWeight(.bold) }
                        }.frame(height: 250)
                    }
                } header: { Text("Kategori Dağılımı") }
            }.navigationTitle("İstatistikler 📊")
        }
    }
}
