using OtelApi.Dtos;
using OtelApi.Repositories;

namespace OtelApi.Services;

public class RezervasyonService(RezervasyonRepository repo)
{
    public async Task<int> Olustur(int kullaniciId, RezervasyonIstek istek)
    {
        if (istek.Giris.Date < DateTime.Today)
            throw new ArgumentException("Giriş tarihi geçmişte olamaz.");
        if (istek.Cikis.Date <= istek.Giris.Date)
            throw new ArgumentException("Çıkış tarihi giriş tarihinden sonra olmalı.");

        return await repo.Olustur(kullaniciId, istek)
            ?? throw new ArgumentException("Bu oda rezervasyona uygun değil.");
    }

    public Task<IEnumerable<RezervasyonDto>> Listele(int kullaniciId) => repo.Listele(kullaniciId);

    public async Task IptalEt(int kullaniciId, int rezervasyonId)
    {
        if (!await repo.IptalEt(kullaniciId, rezervasyonId))
            throw new ArgumentException("Bu rezervasyon iptal edilemez.");
    }
}