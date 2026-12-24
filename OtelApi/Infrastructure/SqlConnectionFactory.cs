using Microsoft.Data.SqlClient;
using Dapper;

namespace OtelApi.Infrastructure;

public class SqlConnectionFactory
{
    private readonly string _connectionString;

    public SqlConnectionFactory(IConfiguration configuration)
    {
        _connectionString = configuration
            .GetConnectionString("OtelDatabase")
            ?? throw new InvalidOperationException(
                "Database connection string not found.");
    }

        // Bağlantıyı açar ve log trigger'ına işlemi kimin yaptığını bildirir
    public async Task<SqlConnection> KullaniciIleAc(int kullaniciId)
    {
        var baglanti = CreateConnection();
        await baglanti.OpenAsync();
        await baglanti.ExecuteAsync(
            "EXEC sys.sp_set_session_context @key = N'KullaniciId', @value = @kullaniciId",
            new { kullaniciId });
        return baglanti;
    }
    public SqlConnection CreateConnection()
    {
        return new SqlConnection(_connectionString);
    }
}