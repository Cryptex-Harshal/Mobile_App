import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:contest_app/services/api_service.dart';
//import 'package:contest_app/pages/server_maintenance_page.dart';
import 'package:contest_app/pages/not_found_page.dart';

/// Mixin to check server availability. Uses a lightweight ping and
/// debounces navigation so only one replacement happens app-wide.
mixin ServerHealthMixin {
  static bool _maintenanceShownGlobally = false;

  Future<bool> checkServerHealth(
    BuildContext context, {
    int timeoutSeconds = 5,
    String pingPath = 'health',
  }) async {
    try {
      final ok = await ApiService.pingServer(
        timeoutSeconds: timeoutSeconds,
        path: pingPath,
      );
      if (ok) return true;
      final tcpOk = await ApiService.pingTcp(
        timeout: Duration(seconds: timeoutSeconds),
      );
      if (tcpOk) return true;
      _navigateToMaintenanceOnce(context);
      return false;
    } on SocketException catch (e) {
      debugPrint('ServerHealthMixin: SocketException: $e');
      _navigateToMaintenanceOnce(context);
      return false;
    } on http.ClientException catch (e) {
      debugPrint('ServerHealthMixin: ClientException: $e');
      _navigateToMaintenanceOnce(context);
      return false;
    } on TimeoutException catch (e) {
      debugPrint('ServerHealthMixin: TimeoutException: $e');
      _navigateToMaintenanceOnce(context);
      return false;
    } on ServerMaintenanceException catch (e) {
      debugPrint('ServerHealthMixin: ServerMaintenanceException: $e');
      _navigateToMaintenanceOnce(context);
      return false;
    } catch (e) {
      final s = e.toString().toLowerCase();
      if (s.contains('connection refused') ||
          s.contains('failed host lookup')) {
        _navigateToMaintenanceOnce(context);
        return false;
      }
      debugPrint('ServerHealthMixin: unexpected error: $e');
      try {
        final tcpOk = await ApiService.pingTcp(
          timeout: Duration(seconds: timeoutSeconds),
        );
        if (tcpOk) return true;
      } catch (_) {}
      _navigateToMaintenanceOnce(context);
      return false;
    }
  }

  void _navigateToMaintenanceOnce(BuildContext context) {
    if (_maintenanceShownGlobally) return;
    _maintenanceShownGlobally = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const NotFoundPage()),
      );
    });
  }
}
