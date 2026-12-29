import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'attendance_outbox.dart';

/// App-scoped encrypted attendance outbox shared by attendance and privacy flows.
final attendanceOutboxProvider = Provider<AttendanceOutbox>(
  (ref) => AttendanceOutbox(const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  )),
);
