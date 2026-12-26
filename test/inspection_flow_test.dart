import 'package:automobile/core/utils/validators.dart';
import 'package:automobile/models/checklist_item.dart';
import 'package:automobile/models/vehicle_info.dart';
import 'package:automobile/services/auth/auth_service.dart';
import 'package:automobile/services/storage/in_memory_db_repository.dart';
import 'package:automobile/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Creates inspection with uninspected defaults and updates completion', () async {
    final appState = AppState(
      repository: InMemoryDbRepository(),
      authService: LocalAuthService(),
    );

    const vehicle = VehicleInfo(
      id: 'v1',
      brand: 'Hyundai',
      model: 'i20',
      year: 2021,
      regNumber: 'KA01AB1234',
      vin: 'MALBM51BLMM123456',
      fuelType: 'Petrol',
      transmission: 'Manual',
      odometerKm: 32500,
      sellerName: 'Amit',
      sellerPhone: '9876543210',
      askingPrice: 650000,
    );

    final record = await appState.createInspection(vehicle);
    expect(record.checklistItems, isNotEmpty);
    expect(
      record.checklistItems.every((i) => i.rating == ItemRating.uninspected),
      isTrue,
    );
    expect(record.calculatedCompletion, 0.0);

    final firstItem = record.checklistItems.first;
    await appState.updateChecklistItem(
      record.id,
      firstItem.id,
      rating: ItemRating.good,
      notes: 'Aligned cleanly',
    );

    final updated = appState.activeInspection!;
    expect(updated.calculatedCompletion, greaterThan(0.0));
    expect(updated.checklistItems.first.notes, 'Aligned cleanly');
  });

  test('Validates VIN and manufacturing year rules', () {
    expect(Validators.isValidVin('MALBM51BLMM123456'), isTrue);
    expect(Validators.isValidVin('INVALIDVIN'), isFalse);
    expect(Validators.isValidYear(2020), isTrue);
    expect(Validators.isValidYear(1950), isFalse);
  });
}
