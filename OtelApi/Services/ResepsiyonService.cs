using OtelApi.Dtos;
using OtelApi.Repositories;

namespace OtelApi.Services;

public class ResepsiyonService(ResepsiyonRepository repo)
{
    public Task<IEnumerable<GunlukIslemDto>> GunlukListe() => repo.GunlukListe();

    public Task<IEnumerable<OdaDurumDto>> OdaDurumlari() => repo.OdaDurumlari();

    public async Task<int> CheckIn(int kullaniciId, int rezervasyonId) =>
        await repo.CheckIn(kullaniciId, rezervasyonId)
            ?? throw new ArgumentException("Check-in yapılamadı: oda boş değil veya rezervasyon bugün için uygun değil.");

    public async Task TemizlikKaydet(int kullaniciId, int odaId)
    {
        if (!await repo.TemizlikKaydet(kullaniciId, odaId))
            throw new ArgumentException("Bu oda temizlik beklemiyor.");
    }
}