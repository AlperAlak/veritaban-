using OtelApi.Entities;
using OtelApi.Repositories;

namespace OtelApi.Services;

public class CrudService<T>(CrudRepository<T> repo)
{
    // Özel kuralı olan tablolar bu metodu değiştirir
    protected virtual Task Kontrol(T kayit, int? id) => Task.CompletedTask;

    public Task<IEnumerable<T>> Listele() => repo.Listele();

    public async Task Ekle(T kayit)
    {
        await Kontrol(kayit, null);
        await repo.Ekle(kayit);
    }

    public async Task Guncelle(int id, T kayit)
    {
        await Kontrol(kayit, id);
        if (!await repo.Guncelle(id, kayit)) throw new ArgumentException("Kayıt bulunamadı.");
    }

    public async Task Sil(int id)
    {
        if (!await repo.Sil(id)) throw new ArgumentException("Kayıt bulunamadı.");
    }
}

public class SezonFiyatiService(SezonFiyatiRepository sezonRepo) : CrudService<SezonFiyati>(sezonRepo)
{
    private readonly SezonFiyatiRepository _repo = sezonRepo;

    protected override async Task Kontrol(SezonFiyati s, int? id)
    {
        if (s.BitisTarihi < s.BaslangicTarihi)
            throw new ArgumentException("Bitiş tarihi başlangıçtan önce olamaz.");
        if (await _repo.CakisanVarMi(s, id))
            throw new ArgumentException("Bu oda tipi için bu tarihlerde zaten bir sezon fiyatı var.");
    }
}