import 'package:teacher/l10n/app_localizations.dart';
import 'package:teacher/src/infrastructure/notification.dart';
import 'package:teacher/src/shared/helpers/navigation_service/navigation_service.dart';
import 'package:teacher/src/shared/helpers/network_error.dart';
import 'package:teacher/src/shared/services/general_service.dart';
// import 'package:flutter/material.dart';

class ErrorLogger {
  dynamic currentContext;

  ErrorLogger() {
    currentContext = NavigationService.navigatorKey.currentContext!;
  }

  /// Entry point for uncaught errors. A lost connection gets the connection message and is not
  /// logged; anything else is logged with the general error message.
  Future<void> report(Object error, StackTrace stackTrace) async {
    if (isNetworkError(error)) {
      showConnectionError();
      return;
    }
    await logError(error.toString(), stackTrace);
  }

  Future<void> logError(String errorMessage, StackTrace stackTrace) async {
    final generalService = GeneralService();
    final notificationService = NotificationService();

    try {
      var result =
          "From Teacher Mobile App: $errorMessage$stackTrace";
      generalService.logError(result);
      notificationService
          .showError(AppLocalizations.of(currentContext)!.generalError);
    } catch (e) {
      // Handle any errors that occur while trying to log the error
      // print('Error logging failed: $e');
    }
  }
}
