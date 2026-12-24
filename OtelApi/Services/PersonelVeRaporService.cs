using OtelApi.Dtos;
using OtelApi.Repositories;

namespace OtelApi.Services;

public class PersonelService(CrudRepository<PersonelDto> repo) : CrudService<PersonelDto>(repo)
{
    protected override Task Kontrol(PersonelDto p, int? id)
    {
        if (p.Rol is not ("Resepsiyon" or "Yonetici"))
            throw new ArgumentException("Rol Resepsiyon veya Yonetici olmalı.");

        // Yeni kayıtta şifre zorunlu, düzenlemede boş bırakılırsa eskisi kalır
        if (id is null || !string.IsNullOrEmpty(p.Sifre))
        {
            if ((p.Sifre?.Length ?? 0) < 8)
                throw new ArgumentException("Şifre en az 8 karakter olmalı.");
            p.SifreHash = BCrypt.Net.BCrypt.HashPassword(p.Sifre);
        }
        return Task.CompletedTask;
    }
}

public class RaporService(RaporRepository repo)
{
    public Task<IEnumerable<RaporSatiriDto>> Aylik(int yil, int ay)
    {
        if (yil is < 2000 or > 2100 || ay is < 1 or > 12)
            throw new ArgumentException("Geçersiz yıl veya ay.");
        return repo.Aylik(yil, ay);
    }
}