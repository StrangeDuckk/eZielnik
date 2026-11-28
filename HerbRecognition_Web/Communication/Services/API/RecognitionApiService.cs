using System.Net;
using System.Net.Http.Headers;
using HerbRecognition_Web.Communication.DTOs.Others;
using HerbRecognition_Web.Communication.DTOs.Recognition;

namespace HerbRecognition_Web.Communication.Services.API
{
    public class RecognitionApiException(string message) : Exception(message);

    /// <summary>Rozpoznawanie rośliny ze zdjęcia (API -> serwis ml).</summary>
    public class RecognitionApiService(HttpClient http)
    {
        public Task<RecognitionResultDTO> RecognizeAsync(PhotoUpload photo, CancellationToken ct = default) =>
            PostPhotoAsync<RecognitionResultDTO>("api/recognize", photo,
                "Nie udało się rozpoznać rośliny. Spróbuj ponownie.", ct);

        /// <summary>Cechy rośliny odczytane ze zdjęcia – do wypełnienia formularza dodawania rośliny.</summary>
        public Task<FormFillResultDTO> FillFormAsync(PhotoUpload photo, CancellationToken ct = default) =>
            PostPhotoAsync<FormFillResultDTO>("api/recognize/form", photo,
                "Nie udało się odczytać cech ze zdjęcia. Spróbuj ponownie.", ct);

        private async Task<T> PostPhotoAsync<T>(string url, PhotoUpload photo, string fallbackError, CancellationToken ct)
        {
            using var content = new MultipartFormDataContent();

            var file = new ByteArrayContent(photo.Data);
            file.Headers.ContentType = new MediaTypeHeaderValue("image/jpeg");
            content.Add(file, "photo", photo.FileName);

            HttpResponseMessage response;
            try
            {
                response = await http.PostAsync(url, content, ct);
            }
            catch (TaskCanceledException) when (!ct.IsCancellationRequested)
            {
                throw new RecognitionApiException("Rozpoznawanie trwało za długo. Spróbuj ponownie za chwilę.");
            }
            catch (HttpRequestException)
            {
                throw new RecognitionApiException("Nie udało się połączyć z serwerem. Spróbuj ponownie.");
            }

            using (response)
            {
                if (response.IsSuccessStatusCode)
                {
                    return await response.Content.ReadFromJsonAsync<T>(ct)
                           ?? throw new RecognitionApiException("Serwer zwrócił pusty wynik.");
                }

                if (response.StatusCode == HttpStatusCode.TooManyRequests)
                    throw new RecognitionApiException("Dużo osób rozpoznaje teraz rośliny. Spróbuj ponownie za minutę.");

                var body = (await response.Content.ReadAsStringAsync(ct)).Trim().Trim('"');

                // API zwraca czytelny komunikat (400/503); długie treści to błędy techniczne
                throw new RecognitionApiException(
                    body.Length is > 0 and <= 300 ? body : fallbackError);
            }
        }
    }
}
