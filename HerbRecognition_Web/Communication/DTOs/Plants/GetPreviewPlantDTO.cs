namespace HerbRecognition_Web.Communication.DTOs.Plants
{
    public class GetPreviewPlantDTO
    {
        public int Id { get; set; }
        public string Name { get; set; } = string.Empty;
        public string PolishName { get; set; } = string.Empty;
        public string LatinName { get; set; } = string.Empty;
        public string? Subriquet { get; set; }
        public string? MoreInfo { get; set; }

        public GetPlantTypeDTO? PlantTypeDTO { get; set; }

        public string? PoisonabilityDescription { get; set; }
        public string? MonthOfHarvestName { get; set; }
        public string? MainThumbnailUrl { get; set; }
        public GetOccuranceDTO? Occurance { get; set; }
    }
}
