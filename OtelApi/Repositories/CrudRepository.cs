using Dapper;
using OtelApi.Infrastructure;

namespace OtelApi.Repositories;

// T: hangi tabloyla çalışıyorsak onun entity'si
public abstract class CrudRepository<T>(
    SqlConnectionFactory db, string listeSql, string ekleSql, string guncelleSql, string silSql)
{
    protected readonly SqlConnectionFactory Db = db;

    public async Task<IEnumerable<T>> Listele()
    {
        using var baglanti = Db.CreateConnection();
        return await baglanti.QueryAsync<T>(listeSql);
    }

    public async Task Ekle(T kayit)
    {
        using var baglanti = Db.CreateConnection();
        await baglanti.ExecuteAsync(ekleSql, kayit);
    }

    public async Task<bool> Guncelle(int id, T kayit)
    {
        var degerler = new DynamicParameters(kayit);
        degerler.Add("Id", id);
        using var baglanti = Db.CreateConnection();
        return await baglanti.ExecuteAsync(guncelleSql, degerler) > 0;
    }

    public async Task<bool> Sil(int id)
    {
        using var baglanti = Db.CreateConnection();
        return await baglanti.ExecuteAsync(silSql, new { Id = id }) > 0;
    }
}