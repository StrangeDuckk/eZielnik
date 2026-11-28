namespace HerbRecognition_Web.Communication.DTOs.Plants
{
    public class GetSapDTO
    {
        public string SapColor { get; set; } = null!;
        public bool SapLeavesStains { get; set; }
        public bool SapSticky { get; set; }
        public string? SapMoreInfo { get; set; }
        public string? SapMonthOfHarvestName { get; set; }
    }
}