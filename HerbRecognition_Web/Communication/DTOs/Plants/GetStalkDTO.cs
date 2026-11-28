namespace HerbRecognition_Web.Communication.DTOs.Plants
{
    public class GetStalkDTO
    {
        public string StalkShapeName { get; set; } = null!;
        public string StalkColorName { get; set; } = null!;
        public string StalkSurfaceName { get; set; } = null!;
        public bool StalkIsHollow { get; set; }
        public string? StalkMoreInfo { get; set; }
        public string? StalkMonthOfHarvestName { get; set; }
    }
}