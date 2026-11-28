using HerbRecognition_Web.Components;
using HerbRecognition_Web.Communication.Services;
using Microsoft.AspNetCore.DataProtection;
using Microsoft.AspNetCore.HttpOverrides;
using HerbRecognition_Web.Communication.Services.API;
using HerbRecognition_Web.Communication.Services.Auth;
using HerbRecognition_Web.Communication.Services.State;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddRazorComponents()
    .AddInteractiveServerComponents();

// =====================================================================
//  Adres API
//  Lokalnie: appsettings.Development.json -> "ApiBaseUrl": "https://localhost:7155/"
//  Serwer:   zmienna środowiskowa ApiBaseUrl=http://api:8080/ (sieć wewnętrzna Dockera)
// =====================================================================

var apiBaseUrl = builder.Configuration["ApiBaseUrl"];

if (string.IsNullOrWhiteSpace(apiBaseUrl))
    throw new InvalidOperationException("Brak ApiBaseUrl w konfiguracji.");

builder.Services.AddHttpClient("Api", client =>
{
    client.BaseAddress = new Uri(apiBaseUrl);
});

builder.Services.AddScoped(sp =>
    sp.GetRequiredService<IHttpClientFactory>().CreateClient("Api"));

// usługi korzystające z tego samego HttpClient
builder.Services.AddScoped<PlantApiService>();
builder.Services.AddScoped<UserInputApiService>();

// autoryzacja panelu admina
builder.Services.AddScoped<AdminAuthService>();
builder.Services.AddScoped<AdminApiService>();

// zdjecia
builder.Services.AddScoped<PictureApiService>();
builder.Services.AddScoped<AdminPictureApiService>();

//produkty
builder.Services.AddScoped<ProductApiService>();
builder.Services.AddScoped<AdminProductApiService>();

// miniatury zgłoszeń na kafelkach – tylko dla zalogowanego admina
builder.Services.AddScoped<PendingPictureService>();

// rozpoznawanie ze zdjęcia + przekazanie wyniku do wyszukiwarki / zgłoszenia
builder.Services.AddScoped<RecognitionApiService>();
builder.Services.AddScoped<RecognitionHandoff>();

// =====================================================================
//  Klucze Data Protection w trwałym folderze
//  każde wdrożenie ma stare klucze, otwarte formularze
//  i połączenia użytkowników nadal dzialaja w trakcie wdrozenia.
// =====================================================================

var keysPath = builder.Configuration["DataProtection:KeysPath"];

if (!string.IsNullOrWhiteSpace(keysPath))
{
    builder.Services.AddDataProtection()
        .PersistKeysToFileSystem(new DirectoryInfo(keysPath))
        .SetApplicationName("HerbRecognition_Web");
}

// =====================================================================
//  Za serwerem proxy (Traefik w Coolify obsługuje HTTPS)
//  aplikacja wie, że użytkownik przyszedł przez https.
// =====================================================================

builder.Services.Configure<ForwardedHeadersOptions>(options =>
{
    options.ForwardedHeaders = ForwardedHeaders.XForwardedFor | ForwardedHeaders.XForwardedProto;

    // proxy działa w sieci Dockera pod zmiennym adresem
    options.KnownNetworks.Clear();
    options.KnownProxies.Clear();
});

var app = builder.Build();

app.UseForwardedHeaders();   

if (app.Environment.IsDevelopment())
{
    app.UseHttpsRedirection();   // na serwerze przekierowanie na HTTPS przez Traefik
}
else
{
    app.UseExceptionHandler("/Error", createScopeForErrors: true);
    app.UseHsts();
}


app.UseAntiforgery();

app.MapStaticAssets();

// pliki zdjęć z API -> przeglądarka (API tylko wewnetrzna siec)
app.MapGet("/media/pictures/{fileName}", async (
    string fileName, PictureApiService api, HttpContext ctx, CancellationToken ct) =>
{
    var response = await api.GetFileAsync(fileName, ct);
    if (response is null) return Results.NotFound();

    ctx.Response.RegisterForDispose(response);
    ctx.Response.Headers.CacheControl = "public, max-age=31536000, immutable";
    return Results.Stream(await response.Content.ReadAsStreamAsync(ct), "image/webp");
});

app.MapRazorComponents<App>()
    .AddInteractiveServerRenderMode();

app.Run();
