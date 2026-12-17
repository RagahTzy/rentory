import 'package:flutter_test/flutter_test.dart';
import 'package:rentory/data/models/api_models.dart';

void main() {
  test('profile response accepts a null profile', () {
    final data = ProfileData.fromJson({
      'user': {
        'id': 42,
        'name': 'Penyewa Baru',
        'email': 'penyewa@example.com',
      },
      'profile': null,
    });

    expect(data.user.name, 'Penyewa Baru');
    expect(data.profile, isNull);
  });
}
