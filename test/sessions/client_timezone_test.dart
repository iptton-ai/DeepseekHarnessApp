import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/sessions/client_timezone.dart';

void main() {
  test('prefers valid IANA TZ env var', () {
    expect(
      detectClientTimeZone(
        envTz: 'America/Los_Angeles',
        timeZoneName: 'CST',
        offset: const Duration(hours: 8),
      ),
      'America/Los_Angeles',
    );
  });

  test('uses IANA timeZoneName directly when present', () {
    expect(
      detectClientTimeZone(
        envTz: '',
        timeZoneName: 'Asia/Tokyo',
        offset: const Duration(hours: 9),
      ),
      'Asia/Tokyo',
    );
  });

  test('maps +08:00 CST to Asia/Shanghai', () {
    expect(
      detectClientTimeZone(
        envTz: '',
        timeZoneName: 'CST',
        offset: const Duration(hours: 8),
      ),
      'Asia/Shanghai',
    );
  });

  test('does not mis-map -06:00 CST to Asia/Shanghai', () {
    expect(
      detectClientTimeZone(
        envTz: '',
        timeZoneName: 'CST',
        offset: const Duration(hours: -6),
      ),
      'America/Chicago',
    );
  });

  test('falls back to Etc/GMT for unmapped whole-hour offsets', () {
    expect(
      detectClientTimeZone(
        envTz: '',
        timeZoneName: 'XYZ',
        offset: const Duration(hours: 6),
      ),
      'Etc/GMT-6',
    );
  });

  test('handles half-hour India offset', () {
    expect(
      detectClientTimeZone(
        envTz: '',
        timeZoneName: 'XYZ',
        offset: const Duration(hours: 5, minutes: 30),
      ),
      'Asia/Kolkata',
    );
  });
}
