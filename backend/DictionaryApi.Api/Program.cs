using DictionaryApi.Application;
using DictionaryApi.Infrastructure;

var builder = WebApplication.CreateBuilder(args);

// Katmanlar: Api → Application → Domain, Infrastructure → Application
builder.Services.AddApplication();
builder.Services.AddInfrastructure(builder.Configuration);

builder.Services.AddControllers();
builder.Services.AddProblemDetails();
builder.Services.AddOpenApi();

// Uygulamanın tarayıcıda (Flutter web) test edilebilmesi için: yalnızca geliştirmede,
// yalnızca bu bilgisayardan (localhost) gelen isteklere izin verilir.
const string LocalWebPolicy = "LocalWeb";
builder.Services.AddCors(o => o.AddPolicy(LocalWebPolicy, p => p
    .SetIsOriginAllowed(origin => Uri.TryCreate(origin, UriKind.Absolute, out var uri) && uri.IsLoopback)
    .AllowAnyHeader()
    .AllowAnyMethod()));

var app = builder.Build();

// Veritabanı yoksa oluşturulur, bekleyen migration'lar uygulanır.
await app.Services.MigrateDatabaseAsync();

app.UseExceptionHandler();
app.UseStatusCodePages();

if (app.Environment.IsDevelopment())
{
    app.UseCors(LocalWebPolicy);
    app.MapOpenApi();
    // Swagger arayüzü: http://localhost:5000/swagger
    app.UseSwaggerUI(o =>
    {
        o.SwaggerEndpoint("/openapi/v1.json", "EN-TR Sözlük API");
        o.DocumentTitle = "EN-TR Sözlük API";
    });
}

app.MapControllers();

app.Run();
