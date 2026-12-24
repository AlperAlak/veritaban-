using OtelApi.Dtos;
using OtelApi.Repositories;

namespace OtelApi.Services;

public class KonaklamaService(KonaklamaRepository repo)
{
    public Task<IEnumerable<AktifKonaklamaDto>> Aktifler() => repo.Aktifler();
    public Task<IEnumerable<HizmetDto>> Hizmetler() => repo.Hizmetler();
    public Task<HesapDto> Hesap(int konaklamaId) => repo.Hesap(konaklamaId);

    public async Task HizmetEkle(int kullaniciId, int konaklamaId, HizmetIstek istek)
    {
        if (istek.Adet is < 1 or > 100)
            throw new ArgumentException("Adet 1 ile 100 arasında olmalı.");
        if (!await repo.HizmetEkle(kullaniciId, konaklamaId, istek))
            throw new ArgumentException("Aktif konaklama veya hizmet bulunamadı.");
    }

    public async Task OdemeAl(int kullaniciId, int konaklamaId, OdemeIstek istek)
    {
        var hesap = await repo.Hesap(konaklamaId);
        if (istek.Tutar <= 0 || istek.Tutar > hesap.KalanBorc)
            throw new ArgumentException($"Tutar 0'dan büyük, kalan borçtan ({hesap.KalanBorc} TL) fazla olmamalı.");
        if (!await repo.OdemeAl(kullaniciId, konaklamaId, istek))
            throw new ArgumentException("Aktif konaklama bulunamadı.");
    }

    public Task CheckOut(int kullaniciId, int konaklamaId, string odemeYontemi) =>
        repo.CheckOut(kullaniciId, konaklamaId, odemeYontemi);
}