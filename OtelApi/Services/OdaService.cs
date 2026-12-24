using OtelApi.Dtos;
using OtelApi.Repositories;

namespace OtelApi.Services;

public class OdaService(OdaRepository repo)
{
    public Task<IEnumerable<BosOdaDto>> BosOdalariGetir(DateTime giris, DateTime cikis, int? odaTipiId)
    {
        if (giris.Date < DateTime.Today)
            throw new ArgumentException("Giriş tarihi geçmişte olamaz.");
        if (cikis.Date <= giris.Date)
            throw new ArgumentException("Çıkış tarihi giriş tarihinden sonra olmalı.");

        return repo.BosOdalariGetir(giris.Date, cikis.Date, odaTipiId);
    }
}