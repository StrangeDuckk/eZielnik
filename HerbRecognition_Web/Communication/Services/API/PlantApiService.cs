using HerbRecognition_Web.Communication.DTOs;
using HerbRecognition_Web.Communication.DTOs.Others;
using HerbRecognition_Web.Communication.DTOs.Plants;
using static System.Net.WebRequestMethods;

namespace HerbRecognition_Web.Communication.Services.API
{
    public class PlantApiService //komunikacja z api
    {
        private readonly HttpClient _httpClient;

        public PlantApiService(HttpClient httpClient)
        {
            _httpClient = httpClient;
        }

        public async Task<List<GetPreviewPlantDTO>> GetAllPlantsAsync()
        {
            var plants = await _httpClient.GetFromJsonAsync<List<GetPreviewPlantDTO>>(
                "api/plants");

            return plants ?? new List<GetPreviewPlantDTO>();
        }
        public async Task<GetPlantDTO> GetPlantByIdAsync(int id)
        {
            return await _httpClient.GetFromJsonAsync<GetPlantDTO>(
                    $"api/plants/{id}"
                );
        }

        public async Task<List<GetPlantDTO>> GetPlantsByNameAsync(string name)
        {
            using var plants = await _httpClient.GetAsync($"api/plants/{Uri.EscapeDataString(name)}");//dzieki uri moga byc spacje
                                                                                                      // 404 = brak zatwierdzonych roślin o tej nazwie, a nie awaria
            if (plants.StatusCode == System.Net.HttpStatusCode.NotFound)
                return new List<GetPlantDTO>();

            plants.EnsureSuccessStatusCode();

            return await plants.Content.ReadFromJsonAsync<List<GetPlantDTO>>() ?? new List<GetPlantDTO>();

        }

        public async Task<List<SimilarPlantCandidateDTO>> SearchSimilarCandidatesAsync(string name, CancellationToken cancellation = default)
        {
            var resoult = await _httpClient.GetFromJsonAsync<List<SimilarPlantCandidateDTO>>(
                    $"api/search/similarplants?name={Uri.EscapeDataString(name)}",
                    cancellation
                );

            return resoult ?? new List<SimilarPlantCandidateDTO>();
        }
        public async Task<List<SimilarPlantCandidateDTO>> GetPendingSimilarAsync(int plantId)
        {
            var result = await _httpClient.GetFromJsonAsync<List<SimilarPlantCandidateDTO>>(
                $"api/plants/{plantId}/pending-similar");

            return result ?? new List<SimilarPlantCandidateDTO>();
        }
        public async Task<List<SimilarPlantCandidateDTO>> ResolveSimilarAsync(IEnumerable<int>? plantIds, IEnumerable<int>? userInputIds) //id na nazwy dla similarplants
        {
            var parts = (plantIds ?? Enumerable.Empty<int>()).Select(id => $"plantIds={id}")
                .Concat((userInputIds ?? Enumerable.Empty<int>()).Select(id => $"userInputIds={id}"))
                .ToList();

            if (parts.Count == 0)
                return new List<SimilarPlantCandidateDTO>();

            return await _httpClient.GetFromJsonAsync<List<SimilarPlantCandidateDTO>>(
                       $"api/search/similarplants/resolve?{string.Join("&", parts)}")
                   ?? new List<SimilarPlantCandidateDTO>();
        }
        public async Task<List<PendingPlantPreviewDTO>> GetPendingPlantsAsync(string? name = null)
        {
            var url = string.IsNullOrWhiteSpace(name)
                ? "api/plants/pending"
                : $"api/plants/pending?name={Uri.EscapeDataString(name)}";

            var result = await _httpClient.GetFromJsonAsync<List<PendingPlantPreviewDTO>>(url);
            return result ?? new List<PendingPlantPreviewDTO>();
        }

        public async Task<PlantSearchResponseDTO> SearchByFormAsync(PlantSearchCriteriaDTO criteria)
        {
            using var response = await _httpClient.PostAsJsonAsync("api/search/form", criteria);

            if (!response.IsSuccessStatusCode)
            {
                var body = await response.Content.ReadAsStringAsync();
                throw new HttpRequestException($"API zwróciło {(int)response.StatusCode}: {body}");
            }

            return await response.Content.ReadFromJsonAsync<PlantSearchResponseDTO>()
                   ?? new PlantSearchResponseDTO();
        }

        public async Task<List<PictureDTO>> GetPlantPicturesAsync(int plantId)
        {
            var result = await _httpClient.GetFromJsonAsync<List<PictureDTO>>(
                $"api/plants/{plantId}/pictures");

            return result ?? new List<PictureDTO>();
        }
    }
}
