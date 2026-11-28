using System.ComponentModel.DataAnnotations;

namespace HerbRecognition_Web.Communication.DTOs.Plants
{
    public class CreateLeafDTO
    {
        [Required]
        public bool LeafStripes { get; set; }
        [Required]
        public bool LeafSpots { get; set; }
        [Required]
        public bool LeafHoles { get; set; }
        [Required]
        public int LeafShapeId { get; set; }
        [Required]
        public int LeafColorId { get; set; }
        [Required]
        public int LeafSurfaceId { get; set; }
        [Required]
        public decimal LeafLength { get; set; }
        [Required]
        public int LeafThicknessId { get; set; }
        public int? LeafFlavourId { get; set; }
        
        [StringLength(200, MinimumLength = 2)]
        public string? LeafMoreInfo { get; set; }

        [Range(1, 12)] 
        public int? LeafMonthOfHarvestId { get; set; }
    }
}