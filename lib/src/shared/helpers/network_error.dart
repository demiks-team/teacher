import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:teacher/l10n/app_localizations.dart';
import 'package:teacher/src/infrastructure/notification.dart';
import 'package:teacher/src/shared/helpers/navigation_service/navigation_service.dart';

/// True when [error] means the device couldn't reach the server (no network, DNS lookup failed,
/// connection dropped or timed out) rather than a bug or a server error. These are never logged:
/// there is nothing to fix on our side, and the teacher gets a "check your connection" message.
bool isNetworkError(Object? error) {
  if (error is DioException) {
    if (error.response != null) {
      return false;
    }
    switch (error.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return true;
      case DioExceptionType.unknown:
        return isNetworkError(error.error);
      default:
        return false;
    }
  }
  return error is SocketException ||
      error is HttpException ||
      error is HandshakeException ||
      error is TimeoutException;
}

DateTime? _lastShownAt;

/// Shows the connection message, at most once every few seconds: when the network drops, every
/// request on the screen fails at once and would otherwise stack one snackbar per request.
void showConnectionError() {
  final now = DateTime.now();
  if (_lastShownAt != null &&
      now.difference(_lastShownAt!) < const Duration(seconds: 5)) {
    return;
  }
  _lastShownAt = now;

  try {
    final context = NavigationService.navigatorKey.currentContext;
    if (context == null) {
      return;
    }
    NotificationService()
        .showError(AppLocalizations.of(context)!.connectionError);
  } catch (_) {
    // No screen to show it on yet; nothing else to do.
  }
}
