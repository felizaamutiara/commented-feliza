
import 'package:flutter_test/flutter_test.dart';
import 'package:commented/services/api_service.dart';

void main() {
  test('Token tidak valid harus ditolak oleh API', () async {
    try {
      await ApiService.get(
        '/auth/me',
        token: 'token_palsu_untuk_pengujian',
      );

      fail('Seharusnya API menolak token tidak valid.');
    } catch (e) {
      expect(e.toString(), contains('HTTP 401'));
    }
  });
}
