using System.Data;
using Dapper;
using OtelApi.Dtos;
using OtelApi.Infrastructure;

namespace OtelApi.Repositories;

public class RaporRepository(SqlConnectionFactory db)
{
    public async Task<IEnumerable<RaporSatiriDto>> Aylik(int yil, int ay)
    {
        using var baglanti = db.CreateConnection();
        return await baglanti.QueryAsync<RaporSatiriDto>(
            "dbo.usp_AylikDolulukGelirRaporu",
            new { Yil = yil, Ay = ay },
            commandType: CommandType.StoredProcedure);
    }
}