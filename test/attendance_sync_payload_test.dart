import 'package:aurqythguard/core/network/attendance_sync_payload.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('attendance offline replay payload', () {
    final gpsEvent = <String, dynamic>{
      'eventType': 'CheckIn',
      'occurredAt': '2026-12-30T09:15:00Z',
      'idempotencyKey': 'attendance-event-1',
      'source': 'Gps',
      'latitude': 11.8724,
      'longitude': 75.3716,
      'accuracyMeters': 8.5,
    };

    test('preserves GPS evidence so backend rechecks branch geofence', () {
      final payload = prepareAttendanceReplayPayload(
        gpsEvent,
        locationConsent: true,
      );

      expect(payload['source'], 'Gps');
      expect(payload['latitude'], gpsEvent['latitude']);
      expect(payload['longitude'], gpsEvent['longitude']);
      expect(payload['accuracyMeters'], gpsEvent['accuracyMeters']);
      expect(payload['idempotencyKey'], gpsEvent['idempotencyKey']);
    });

    test('strips queued coordinates after the employee opts out', () {
      final payload = prepareAttendanceReplayPayload(
        gpsEvent,
        locationConsent: false,
      );

      expect(payload['source'], 'OfflineSync');
      expect(payload.containsKey('latitude'), isFalse);
      expect(payload.containsKey('longitude'), isFalse);
      expect(payload.containsKey('accuracyMeters'), isFalse);
      expect(payload['idempotencyKey'], gpsEvent['idempotencyKey']);
    });

    test('repairs legacy OfflineSync events that still contain GPS evidence', () {
      final legacy = <String, dynamic>{...gpsEvent, 'source': 'OfflineSync'};

      final payload = prepareAttendanceReplayPayload(
        legacy,
        locationConsent: true,
      );

      expect(payload['source'], 'Gps');
      expect(payload['latitude'], gpsEvent['latitude']);
    });

    test('uses OfflineSync when no complete GPS evidence exists', () {
      final payload = prepareAttendanceReplayPayload({
        'eventType': 'CheckOut',
        'occurredAt': '2026-12-30T18:00:00Z',
        'idempotencyKey': 'attendance-event-2',
        'source': 'Gps',
        'latitude': 11.8724,
      }, locationConsent: true);

      expect(payload['source'], 'OfflineSync');
      expect(payload.containsKey('latitude'), isFalse);
      expect(payload.containsKey('longitude'), isFalse);
      expect(payload.containsKey('accuracyMeters'), isFalse);
    });
  });
}
