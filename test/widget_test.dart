import 'package:flutter_test/flutter_test.dart';
import 'package:siskapat/core/konstanta.dart';

void main() {
  test('geofence sekolah menggunakan radius 50 meter', () {
    expect(Konstanta.radiusPresensiMeter, 50.0);
  });

  test('koordinat sekolah berada pada area Soppeng', () {
    expect(Konstanta.latitudeSekolah, closeTo(-4.3589, 0.0001));
    expect(Konstanta.longitudeSekolah, closeTo(119.8827, 0.0001));
  });
}
