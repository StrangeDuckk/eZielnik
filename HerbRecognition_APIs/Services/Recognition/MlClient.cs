using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using HerbRecognition_APIs.DTOs.Recognition;

namespace HerbRecognition_APIs.Services.Recognition
{
    /// <summary>Rozpoznawanie chwilowo niedostępne (serwis ml wyłączony albo jeszcze się uruchamia).</summary>
    public class RecognitionUnavailableException(string message) : Exception(message);

    /// <summary>
    /// Połączenie z serwisem rozpoznawania HerbRecognition_ML (sieć wewnętrzna Dockera).
    /// Adres: Recognition:MlBaseUrl (na serwerze http://ml:8000/).
    /// </summary>
    public class MlClient(HttpClient http, ILogger<MlClient> logger)
    {
        /// <summary>Pełna analiza: rozpoznanie gatunku (BioCLIP, PlantCLEF) + formularz cech.</summary>
        public Task<MlAnalyzeResponse> AnalyzeAsync(byte[] image, object request, CancellationToken ct) =>
            PostAsync<MlAnalyzeResponse>("analyze", image, request, ct);

        /// <summary>Sam formularz cech ze zdjęcia (szybciej – bez rozpoznawania gatunku).</summary>
        public Task<MlForm> FillFormAsync(byte[] image, object request, CancellationToken ct) =>
            PostAsync<MlForm>("form", image, request, ct);

        private async Task<T> PostAsync<T>(string path, byte[] image, object request, CancellationToken ct) where T : class
        {
            if (http.BaseAddress is null)
                throw new RecognitionUnavailableException("Rozpoznawanie ze zdjęcia nie jest skonfigurowane.");

            using var content = new MultipartFormDataContent();

            var file = new ByteArrayContent(image);
            file.Headers.ContentType = new MediaTypeHeaderValue("image/jpeg");
            content.Add(file, "image", "photo.jpg");
            content.Add(new StringContent(JsonSerializer.Serialize(request, JsonOptions)), "request");

            HttpResponseMessage response;
            try
            {
                response = await http.PostAsync(path, content, ct);
            }
            catch (Exception ex) when (ex is HttpRequestException or TaskCanceledException && !ct.IsCancellationRequested)
            {
                logger.LogWarning(ex, "Serwis ml nie odpowiada");
                throw new RecognitionUnavailableException(
                    "Rozpoznawanie ze zdjęcia jest chwilowo niedostępne. Spróbuj ponownie za kilka minut.");
            }

            using (response)
            {
                if (response.StatusCode == HttpStatusCode.ServiceUnavailable)
                    throw new RecognitionUnavailableException(
                        "Modele rozpoznawania właśnie się uruchamiają (po wdrożeniu trwa to do kilku minut). " +
                        "Spróbuj ponownie za chwilę.");

                if (response.StatusCode == HttpStatusCode.BadRequest)
                    throw new ArgumentException("Nie udało się odczytać zdjęcia. Wybierz plik JPEG, PNG lub WebP.");

                if (!response.IsSuccessStatusCode)
                {
                    var body = await response.Content.ReadAsStringAsync(ct);
                    logger.LogError("Serwis ml zwrócił {Status}: {Body}", (int)response.StatusCode, body);
                    throw new RecognitionUnavailableException("Rozpoznawanie się nie powiodło. Spróbuj ponownie.");
                }

                return await response.Content.ReadFromJsonAsync<T>(JsonOptions, ct)
                       ?? throw new RecognitionUnavailableException("Serwis rozpoznawania zwrócił pustą odpowiedź.");
            }
        }

        private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);
    }
}
