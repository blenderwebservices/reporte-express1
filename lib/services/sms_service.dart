import 'dart:async';
import 'dart:io';
import 'package:another_telephony/telephony.dart';
import 'package:url_launcher/url_launcher.dart';

class SmsService {
  static final SmsService _instance = SmsService._internal();
  final Telephony _telephony = Telephony.instance;

  factory SmsService() {
    return _instance;
  }

  SmsService._internal();

  // Check if direct SMS sending is supported on current platform
  bool isDirectSmsSupported() {
    return Platform.isAndroid;
  }

  // Request SMS permission on Android
  Future<bool> requestSmsPermission() async {
    if (!Platform.isAndroid) return false;
    try {
      bool? granted = await _telephony.requestSmsPermissions;
      return granted ?? false;
    } catch (e) {
      print("Error requesting SMS permission: $e");
      return false;
    }
  }

  // Check SMS permission status on Android
  Future<bool> isSmsPermissionGranted() async {
    if (!Platform.isAndroid) return false;
    try {
      bool? granted = await _telephony.requestSmsPermissions;
      return granted ?? false;
    } catch (e) {
      print("Error checking SMS permission: $e");
      return false;
    }
  }

  // Send SMS using device hardware (Android direct, iOS intent)
  Future<SmsSendResult> sendSms({
    required String to,
    required String message,
  }) async {
    if (to.isEmpty) {
      return SmsSendResult(
        success: false,
        error: "El número de destino no está configurado.",
      );
    }

    if (Platform.isAndroid) {
      try {
        // Double check permissions
        bool hasPermission = await requestSmsPermission();
        if (!hasPermission) {
          return SmsSendResult(
            success: false,
            error: "Permiso de SMS denegado.",
          );
        }

        // Send direct SMS using hardware
        final SendStatusResult statusResult = await _sendAndroidSmsDirectly(to, message);
        if (statusResult.isSent) {
          return SmsSendResult(success: true);
        } else {
          return SmsSendResult(
            success: false,
            error: statusResult.errorMessage ?? "Error al enviar el SMS.",
          );
        }
      } catch (e) {
        return SmsSendResult(
          success: false,
          error: "Excepción al enviar SMS: $e",
        );
      }
    } else {
      // iOS / macOS / Fallback: open system SMS composer using url_launcher
      try {
        final String separator = Platform.isAndroid ? '?' : '&';
        final Uri smsUri = Uri.parse("sms:$to${separator}body=${Uri.encodeComponent(message)}");

        if (await canLaunchUrl(smsUri)) {
          final bool launched = await launchUrl(smsUri);
          if (launched) {
            return SmsSendResult(
              success: true,
              isFallbackLauncher: true,
            );
          } else {
            return SmsSendResult(
              success: false,
              error: "No se pudo abrir el compositor de SMS.",
            );
          }
        } else {
          return SmsSendResult(
            success: false,
            error: "El sistema no admite el envío de SMS (esquema sms:).",
          );
        }
      } catch (e) {
        return SmsSendResult(
          success: false,
          error: "Error al abrir la app de SMS: $e",
        );
      }
    }
  }

  // Helper method for Android Telephony sendSms callback wrapping using Completer
  Future<SendStatusResult> _sendAndroidSmsDirectly(String to, String message) {
    final Completer<SendStatusResult> completer = Completer<SendStatusResult>();

    try {
      _telephony.sendSms(
        to: to,
        message: message,
        statusListener: (SendStatus status) {
          if (!completer.isCompleted) {
            if (status == SendStatus.SENT) {
              completer.complete(SendStatusResult(isSent: true));
            } else {
              completer.complete(SendStatusResult(
                isSent: false,
                errorMessage: "Fallo en el canal de red móvil al enviar el SMS.",
              ));
            }
          }
        },
      );
    } catch (e) {
      if (!completer.isCompleted) {
        completer.complete(SendStatusResult(
          isSent: false,
          errorMessage: "Error en hardware de telefonía: $e",
        ));
      }
    }

    // Set a timeout of 15 seconds for SMS sending
    return completer.future.timeout(
      const Duration(seconds: 15),
      onTimeout: () => SendStatusResult(
        isSent: false,
        errorMessage: "Tiempo de espera agotado al enviar el SMS. Verifica la señal móvil.",
      ),
    );
  }
}

class SendStatusResult {
  final bool isSent;
  final String? errorMessage;
  SendStatusResult({required this.isSent, this.errorMessage});
}

class SmsSendResult {
  final bool success;
  final bool isFallbackLauncher;
  final String? error;

  SmsSendResult({
    required this.success,
    this.isFallbackLauncher = false,
    this.error,
  });
}
