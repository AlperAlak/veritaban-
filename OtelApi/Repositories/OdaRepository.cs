using System.Data;
using Dapper;
using OtelApi.Dtos;
using OtelApi.Infrastructure;

namespace OtelApi.Repositories;

public class OdaRepository(SqlConnectionFactory db)
{
    // Oğuzhan'ın yazdığı prosedürü çağırır
    public async Task<IEnumerable<BosOdaDto>> BosOdalariGetir(DateTime giris, DateTime cikis, int? odaTipiId)
    {
        using var baglanti = db.CreateConnection();
        return await baglanti.QueryAsync<BosOdaDto>(
            "dbo.usp_BosOdalariGetir",
            new { GirisTarihi = giris, CikisTarihi = cikis, OdaTipiId = odaTipiId },
            commandType: CommandType.StoredProcedure);
    }
}