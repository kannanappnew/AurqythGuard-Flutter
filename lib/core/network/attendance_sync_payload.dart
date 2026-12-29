/// Builds the payload sent when replaying one locally queued attendance event.
///
/// GPS is an evidence source, not a transport state. Preserve it whenever valid
/// coordinates and current employee consent are present so the backend repeats
/// its geofence validation. Use OfflineSync only when replay must not include
/// location evidence (for example, after the employee opts out).
Map<String, dynamic> prepareAttendanceReplayPayload(
  Map<String, dynamic> queuedPayload, {
  required bool locationConsent,
}) {
  final payload = Map<String, dynamic>.from(queuedPayload);
  final hasCompleteGpsEvidence = payload['latitude'] is num &&
      payload['longitude'] is num &&
      payload['accuracyMeters'] is num;

  if (!locationConsent || !hasCompleteGpsEvidence) {
    payload
      ..remove('latitude')
      ..remove('longitude')
      ..remove('accuracyMeters')
      ..['source'] = 'OfflineSync';
  } else {
    payload['source'] = 'Gps';
  }

  return payload;
}
