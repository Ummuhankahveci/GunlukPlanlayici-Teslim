import SwiftUI

struct GorevKartiView: View {
    let gorev: Gorev
    var silmeIslemi: () -> Void
    
    func kategoriRengi(kategori: String) -> Color {
        switch kategori {
        case "İş": return .blue
        case "Alışveriş": return .pink
        case "Spor": return .orange
        case "Sağlık": return .green
        case "Okul": return .purple
        default: return .gray
        }
    }
    
    var body: some View {
        HStack(alignment: .top) {
            Button(action: {
                let generator = UIImpactFeedbackGenerator(style: .medium)
                generator.impactOccurred()
                withAnimation { gorev.tamamlandi.toggle() }
            }) {
                Image(systemName: gorev.tamamlandi ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundColor(gorev.tamamlandi ? .green : .gray.opacity(0.5))
            }
            .buttonStyle(PlainButtonStyle())
            .padding(.top, 4)
            
            VStack(alignment: .leading, spacing: 8) {
                Text(gorev.baslik).font(.headline).strikethrough(gorev.tamamlandi).foregroundColor(.black)
                if !gorev.aciklama.isEmpty { Text(gorev.aciklama).font(.subheadline).foregroundColor(.gray) }
                
                HStack {
                    Text(gorev.kategori).font(.caption).fontWeight(.bold).padding(.horizontal, 10).padding(.vertical, 4)
                        .background(kategoriRengi(kategori: gorev.kategori).opacity(0.2))
                        .foregroundColor(kategoriRengi(kategori: gorev.kategori)).cornerRadius(8)
                    Spacer()
                    HStack(spacing: 4) { Image(systemName: "clock"); Text(gorev.tarih, format: .dateTime.hour().minute()) }.font(.caption).foregroundColor(.gray)
                    Button(action: { silmeIslemi() }) { Image(systemName: "trash").foregroundColor(.red.opacity(0.7)).padding(.leading, 8) }.buttonStyle(PlainButtonStyle())
                }
            }
        }
        .padding().background(Color.white).cornerRadius(16).shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2).padding(.horizontal)
    }
}
