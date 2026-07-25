import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/storage_service.dart';
import '../services/sms_service.dart';
import '../services/location_service.dart';
import '../main.dart';
import 'package:geolocator/geolocator.dart';

class SettingsDialog extends StatefulWidget {
  const SettingsDialog({Key? key}) : super(key: key);

  @override
  _SettingsDialogState createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog> {
  final StorageService _storage = StorageService();
  final SmsService _smsService = SmsService();
  final LocationService _locationService = LocationService();

  bool _isUnlocked = false;
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _newPinController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String? _pinError;
  bool _smsPermissionGranted = false;
  bool _locationPermissionGranted = false;
  int _themeMode = 1;

  @override
  void initState() {
    super.initState();
    _phoneController.text = _storage.getDestinationNumber();
    _themeMode = _storage.getThemeMode();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final smsGranted = await _smsService.isSmsPermissionGranted();
    final locationStatus = await _locationService.checkPermission();
    final locationGranted = locationStatus == LocationPermission.whileInUse ||
        locationStatus == LocationPermission.always;

    setState(() {
      _smsPermissionGranted = smsGranted;
      _locationPermissionGranted = locationGranted;
    });
  }

  @override
  void dispose() {
    _pinController.dispose();
    _phoneController.dispose();
    _newPinController.dispose();
    super.dispose();
  }

  void _verifyPin() {
    if (_storage.verifyPassword(_pinController.text)) {
      setState(() {
        _isUnlocked = true;
        _pinError = null;
      });
    } else {
      setState(() {
        _pinError = 'PIN incorrecto. Reintente.';
        _pinController.clear();
      });
    }
  }

  Future<void> _requestSmsPermission() async {
    final granted = await _smsService.requestSmsPermission();
    setState(() {
      _smsPermissionGranted = granted;
    });
    _checkPermissions();
  }

  Future<void> _requestLocationPermission() async {
    final status = await _locationService.requestPermission();
    setState(() {
      _locationPermissionGranted = status == LocationPermission.whileInUse ||
          status == LocationPermission.always;
    });
    _checkPermissions();
  }

  void _saveSettings() async {
    if (_formKey.currentState!.validate()) {
      await _storage.setDestinationNumber(_phoneController.text);
      if (_newPinController.text.isNotEmpty) {
        await _storage.setAdminPassword(_newPinController.text);
      }
      Navigator.of(context).pop(true); // Return true to indicate settings saved
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Configuración guardada correctamente.'),
          backgroundColor: Color(0xFF00E676),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF16171E) : Colors.white;
    final surfaceColor = isDark ? const Color(0xFF21232D) : const Color(0xFFF5F5F5);
    final accentColor = Theme.of(context).primaryColor;
    final textSecondaryColor = isDark ? const Color(0xFF8E909B) : Colors.black54;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: !_isUnlocked ? _buildPinScreen(backgroundColor, accentColor, textSecondaryColor, isDark) : _buildSettingsForm(backgroundColor, surfaceColor, accentColor, textSecondaryColor, isDark),
      ),
    );
  }

  // Widget for PIN entry screen
  Widget _buildPinScreen(Color bgColor, Color accentColor, Color textSecondary, bool isDark) {
    final textColor = isDark ? Colors.white : Colors.black87;
    final borderColor = isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.08);
    final inputFill = isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.04);
    final borderLight = isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05);
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 400),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withOpacity(0.5) : Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.lock_outline, color: accentColor, size: 32),
          ),
          const SizedBox(height: 16),
          Text(
            'Configuración Protegida',
            style: TextStyle(
              color: textColor,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Introduce el PIN de administrador para desbloquear.',
            textAlign: TextAlign.center,
            style: TextStyle(color: textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _pinController,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 6,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textColor,
              fontSize: 24,
              letterSpacing: 8,
              fontWeight: FontWeight.bold,
            ),
            decoration: InputDecoration(
              counterText: '',
              errorText: _pinError,
              errorStyle: const TextStyle(color: Colors.redAccent),
              filled: true,
              fillColor: inputFill,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: borderLight),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: accentColor.withOpacity(0.5)),
              ),
            ),
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onSubmitted: (_) => _verifyPin(),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    foregroundColor: isDark ? Colors.white70 : Colors.black54,
                  ),
                  child: const Text('Cancelar'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _verifyPin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: const Text('Acceder', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  // Widget for settings configurations form
  Widget _buildSettingsForm(Color bgColor, Color surfaceColor, Color accentColor, Color textSecondary, bool isDark) {
    final textColor = isDark ? Colors.white : Colors.black87;
    final borderColor = isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.08);
    final inputFill = isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.04);
    final borderLight = isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05);
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 450),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withOpacity(0.6) : Colors.black.withOpacity(0.05),
            blurRadius: 30,
            offset: const Offset(0, 15),
          )
        ],
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.settings, color: accentColor, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Configuración',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Número Celular de Destino',
                style: TextStyle(
                  color: textSecondary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  hintText: 'ej. +521234567890',
                  hintStyle: TextStyle(color: isDark ? Colors.white.withOpacity(0.2) : Colors.black26),
                  prefixIcon: Icon(Icons.phone, color: accentColor.withOpacity(0.7), size: 20),
                  filled: true,
                  fillColor: inputFill,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: borderLight),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: accentColor),
                  ),
                  errorStyle: const TextStyle(color: Colors.redAccent),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Introduce un número de teléfono';
                  }
                  // Basic international phone regex
                  final regex = RegExp(r'^\+?[1-9]\d{1,14}$');
                  if (!regex.hasMatch(value.replaceAll(' ', ''))) {
                    return 'Introduce un número telefónico válido (ej. +521234567890)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              Text(
                'Tema de la Aplicación',
                style: TextStyle(
                  color: textSecondary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: inputFill,
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: _themeMode,
                    isExpanded: true,
                    dropdownColor: surfaceColor,
                    icon: Icon(Icons.arrow_drop_down, color: isDark ? Colors.white54 : Colors.black54),
                    style: TextStyle(color: textColor, fontSize: 16),
                    items: const [
                      DropdownMenuItem(value: 1, child: Text('Claro (Predeterminado)')),
                      DropdownMenuItem(value: 2, child: Text('Oscuro')),
                      DropdownMenuItem(value: 0, child: Text('Sistema')),
                    ],
                    onChanged: (int? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _themeMode = newValue;
                        });
                        ThemeMode mode = ThemeMode.light;
                        if (newValue == 0) mode = ThemeMode.system;
                        if (newValue == 2) mode = ThemeMode.dark;
                        ReporteExpressApp.setThemeMode(context, mode);
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Estado de Permisos de Hardware',
                style: TextStyle(
                  color: textSecondary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 10),
              _buildPermissionTile(
                title: 'Hardware de SMS (Red Móvil)',
                isGranted: _smsPermissionGranted,
                onRequest: _requestSmsPermission,
                accentColor: accentColor,
                isDark: isDark,
              ),
              const SizedBox(height: 8),
              _buildPermissionTile(
                title: 'Hardware de Ubicación (GPS)',
                isGranted: _locationPermissionGranted,
                onRequest: _requestLocationPermission,
                accentColor: accentColor,
                isDark: isDark,
              ),
              const SizedBox(height: 20),
              Divider(color: isDark ? Colors.white10 : Colors.black12),
              const SizedBox(height: 12),
              Text(
                'Cambiar PIN de Acceso',
                style: TextStyle(
                  color: textSecondary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _newPinController,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 6,
                style: TextStyle(color: textColor, letterSpacing: 2),
                decoration: InputDecoration(
                  hintText: 'Nuevo PIN (deja vacío para no cambiar)',
                  hintStyle: TextStyle(color: isDark ? Colors.white.withOpacity(0.2) : Colors.black26, letterSpacing: 0),
                  prefixIcon: Icon(Icons.pin, color: isDark ? Colors.white24 : Colors.black26, size: 20),
                  filled: true,
                  fillColor: inputFill,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: borderLight),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: accentColor),
                  ),
                  counterText: '',
                ),
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        foregroundColor: isDark ? Colors.white60 : Colors.black54,
                      ),
                      child: const Text('Cancelar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _saveSettings,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      child: const Text('Guardar', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPermissionTile({
    required String title,
    required bool isGranted,
    required VoidCallback onRequest,
    required Color accentColor,
    required bool isDark,
  }) {
    final textColor = isDark ? Colors.white : Colors.black87;
    final borderColor = isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.04);
    final inputFill = isDark ? Colors.white.withOpacity(0.02) : Colors.black.withOpacity(0.02);
    final statusColor = isGranted ? const Color(0xFF00E676) : const Color(0xFFFF5252);
    final statusText = isGranted ? 'Otorgado' : 'Requerido';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: inputFill,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(color: textColor, fontSize: 13, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      statusText,
                      style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (!isGranted)
            ElevatedButton(
              onPressed: onRequest,
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor.withOpacity(0.15),
                foregroundColor: accentColor,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: accentColor.withOpacity(0.3)),
                ),
              ),
              child: const Text('Permitir', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }
}
