import Foundation
import SwiftData

@Model
final class Gorev {
    var id: UUID
    var baslik: String
    var aciklama: String
    var tarih: Date
    var tamamlandi: Bool
    var kategori: String
    
    init(baslik: String, aciklama: String = "", tarih: Date = Date(), tamamlandi: Bool = false, kategori: String = "Genel") {
        self.id = UUID()
        self.baslik = baslik
        self.aciklama = aciklama
        self.tarih = tarih
        self.tamamlandi = tamamlandi
        self.kategori = kategori
    }
}
