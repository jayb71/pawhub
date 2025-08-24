import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/adoptable_pet.dart';

final animalProfileProvider =
    FutureProvider.family<AdoptablePet?, String>((ref, id) async {
  await Future.delayed(const Duration(milliseconds: 600));
  return AdoptablePet(
    id: id,
    name: 'Buddy $id',
    age: 3,
    sex: 'Male',
    breed: 'Mixed',
    imageUrl: 'https://picsum.photos/id/200/800/600',
    vaccinated: true,
    sterilized: true,
    description:
        'Loves walks, good with kids, house-trained and playful. Looking for a loving home.',
  );
});
