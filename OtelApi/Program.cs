using System.Text;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.IdentityModel.Tokens;
using OtelApi.Infrastructure;
using OtelApi.Repositories;
using OtelApi.Services;
using OtelApi.Entities;
using OtelApi.Dtos;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers();
builder.Services.AddOpenApi();

builder.Services.AddSingleton<SqlConnectionFactory>();
builder.Services.AddScoped<OdaRepository>();
builder.Services.AddScoped<OdaService>();
builder.Services.AddScoped<KullaniciRepository>();
builder.Services.AddScoped<AuthService>();
builder.Services.AddScoped<RezervasyonRepository>();
builder.Services.AddScoped<RezervasyonService>();
builder.Services.AddScoped<ResepsiyonRepository>();
builder.Services.AddScoped<ResepsiyonService>();
builder.Services.AddScoped<KonaklamaRepository>();
builder.Services.AddScoped<KonaklamaService>();
builder.Services.AddScoped<CrudRepository<OdaTipi>, OdaTipiRepository>();
builder.Services.AddScoped<CrudRepository<Oda>, OdaYonetimRepository>();
builder.Services.AddScoped<CrudRepository<EkHizmet>, EkHizmetRepository>();
builder.Services.AddScoped<SezonFiyatiRepository>();
builder.Services.AddScoped<CrudService<OdaTipi>>();
builder.Services.AddScoped<CrudService<Oda>>();
builder.Services.AddScoped<CrudService<EkHizmet>>();
builder.Services.AddScoped<CrudService<SezonFiyati>, SezonFiyatiService>();
builder.Services.AddScoped<CrudRepository<PersonelDto>, PersonelRepository>();
builder.Services.AddScoped<CrudService<PersonelDto>, PersonelService>();
builder.Services.AddScoped<RaporRepository>();
builder.Services.AddScoped<RaporService>();

// Gelen token'ların bizim anahtarımızla imzalandığını kontrol eder
var anahtar = builder.Configuration["Jwt:Anahtar"]
    ?? throw new InvalidOperationException("Jwt:Anahtar bulunamadı.");
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(o => o.TokenValidationParameters = new TokenValidationParameters
    {
        ValidateIssuer = false,
        ValidateAudience = false,
        IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(anahtar))
    });
builder.Services.AddAuthorization();

var app = builder.Build();

if (app.Environment.IsDevelopment())
    app.MapOpenApi();

app.UseHttpsRedirection();
app.UseStaticFiles();      // wwwroot içindeki sayfaları açar
app.UseAuthentication();   // Kimsin?
app.UseAuthorization();    // Buna iznin var mı?
app.MapControllers();
app.Run();