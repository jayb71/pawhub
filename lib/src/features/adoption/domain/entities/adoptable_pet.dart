class AdoptablePet {
  final String id;
  final String name;
  final int age; // in years
  final String sex;
  final String breed;
  final String imageUrl;
  final bool vaccinated;
  final bool sterilized;
  final String description;

  AdoptablePet({
    required this.id,
    required this.name,
    required this.age,
    required this.sex,
    required this.breed,
    required this.imageUrl,
    this.vaccinated = false,
    this.sterilized = false,
    this.description = '',
  });
}
