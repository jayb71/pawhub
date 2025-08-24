class ApiEndpoints {
  ApiEndpoints._();

  static const String base = 'https://pawhub.ddns.net/api/';

  static String get login => '/users/obtain-auth-token/';
  static String get register => '/users/register/';
  static String get sightings => '/animals/sightings/nearby/';
  static String get sightingsAdd => '/animals/sightings/create/';
  static String get sightingsSelectProfile =>
      '/animals/sightings/select-profile/';
  static String get emergencies => '/animals/emergencies/nearby/';
  static String get emergencyReport => '/animals/emergencies/create/';
  static String get missionsNearby => '/organisations/missions/nearby/';
  static String get adoption => 'adoption';
  static String get registerPet => '/animals/pets/register/';
  static String get myPets => '/animals/my-pets/';
  static String get markPetAsLost => '/animals/pets/mark-as-lost/';
  static String get community => 'community';
  static String get feed => 'feed';
  static String get profile => 'profile';
  static String get gamification => 'gamification';
}
