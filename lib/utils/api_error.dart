import 'package:flutter/material.dart';

import '../services/api_client.dart';
import '../services/token_storage.dart';
import '../theme/app_theme.dart';
import 'notifier.dart';

/// Tampilkan pesan gagal. Kalau sesi habis, pengguna dikembalikan ke login.
Future<void> handleApiError(BuildContext context, ApiException error) async {
  showAppSnackBar(context, error.message, backgroundColor: kError);
  if (!error.isUnauthorized) return;

  await TokenStorage.clear();
  if (!context.mounted) return;
  Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
}
