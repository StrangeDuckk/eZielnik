using System.ComponentModel.DataAnnotations;

namespace HerbRecognition_Web.Communication.DTOs.Plants
{
    public class CreateFlowerDTO
    {
        [Required]
        public decimal FlowerSizeInCm { get; set; }
        [Required]
        public int FlowerColorId { get; set; }
        [Required]
        public int FlowerShapeId { get; set; }
        public int? FlowerFlavourId { get; set; }
        [Required]
        [Range(0,5)]
        public int FlowerScentPower { get; set; }
        
        [StringLength(200, MinimumLength = 2)]
        public string? FlowerMoreInfo { get; set; }

        [Range(1, 12)] 
        public int? FlowerMonthOfHarvestId { get; set; }
    }
}