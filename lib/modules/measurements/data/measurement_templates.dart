class MeasurementTemplates {
  static const Map<String, List<String>> fields = {
    'Shirt': ['Chest','Waist','Shoulder','Sleeve length','Shirt length','Neck','Armhole','Cuff'],
    'Pant': ['Waist','Hip','Thigh','Knee','Bottom','Inseam','Outseam','Rise'],
    'Kurta': ['Chest','Waist','Hip','Shoulder','Sleeve length','Kurta length','Neck','Armhole'],
    'Suit': ['Chest','Waist','Hip','Shoulder','Sleeve length','Jacket length','Trouser waist','Inseam'],
    'Blouse': ['Bust','Under bust','Waist','Shoulder','Sleeve length','Blouse length','Armhole','Front neck'],
    'Dress': ['Bust','Waist','Hip','Shoulder','Sleeve length','Dress length','Armhole'],
    'Skirt': ['Waist','Hip','Length','Hem width'],
    'Other': ['Length','Chest','Waist','Hip','Shoulder','Sleeve length'],
  };

  static const Map<String, String> descriptions = {
    'Shirt':'Everyday and formal shirt measurements',
    'Pant':'Trouser and bottom-wear measurements',
    'Kurta':'Traditional kurta measurements',
    'Suit':'Jacket and trouser measurements',
    'Blouse':'Blouse fitting measurements',
    'Dress':'Dress and gown measurements',
    'Skirt':'Skirt fitting measurements',
    'Other':'Create a flexible custom garment profile',
  };
}
