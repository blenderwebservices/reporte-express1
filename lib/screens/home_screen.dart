import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/storage_service.dart';
import '../services/location_service.dart';
import '../services/sms_service.dart';
import '../widgets/settings_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final StorageService _storage = StorageService();
  final LocationService _locationService = LocationService();

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _detailsController = TextEditingController();

  String _selectedCategory = 'Falla Eléctrica';
  Position? _currentPosition;
  bool _isLoadingLocation = false;

  // Incident categories
  final List<Map<String, dynamic>> _categories = [
    {'name': 'Falla Eléctrica', 'icon': Icons.flash_on, 'color': Colors.amber},
    {'name': 'Fuga de Agua', 'icon': Icons.water_drop, 'color': Colors.blue},
    {'name': 'Red / Internet', 'icon': Icons.wifi, 'color': Colors.purple},
    {'name': 'Mobiliario', 'icon': Icons.chair, 'color': Colors.brown},
    {'name': 'Otro', 'icon': Icons.build, 'color': Colors.teal},
  ];

  @override
  void initState() {
    super.initState();
    _fetchLocation();
  }

  @override
  void dispose() {
    _descController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  // Fetch current GPS coordinates
  Future<void> _fetchLocation() async {
    setState(() {
      _isLoadingLocation = true;
    });

    final position = await _locationService.getCurrentLocation();
    
    if (mounted) {
      setState(() {
        _currentPosition = position;
        _isLoadingLocation = false;
      });
    }
  }

  // Action to send the report
  void _submitReport() async {
    // 1. Validate fields
    if (!_formKey.currentState!.validate()) return;

    // 2. Validate configuration
    final destNumber = _storage.getDestinationNumber();
    if (destNumber.isEmpty) {
      _showErrorDialog(
        'Configuración Faltante',
        'El número telefónico de destino para los SMS no está configurado. Por favor ingresa al menú de configuración arriba a la derecha y configúralo.',
      );
      return;
    }

    // Show step-by-step custom loading overlay
    _showSendingOverlay(destNumber);
  }

  // Show customized step-by-step sending dialog
  void _showSendingOverlay(String destinationNumber) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.85),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) {
        return SendingOverlayContent(
          category: _selectedCategory,
          description: _descController.text,
          locationDetails: _detailsController.text,
          position: _currentPosition,
          destinationNumber: destinationNumber,
          onFinish: (bool success, String? error, bool isFallback) {
            Navigator.of(context).pop(); // Close overlay
            if (success) {
              _descController.clear();
              _detailsController.clear();
              _fetchLocation(); // Refresh location for next ticket
              _showSuccessDialog(isFallback);
            } else {
              _showErrorDialog('Fallo al Enviar', error ?? 'Error desconocido');
            }
          },
          onRefreshLocation: () async {
            final pos = await _locationService.getCurrentLocation();
            if (mounted) {
              setState(() {
                _currentPosition = pos;
              });
            }
            return pos;
          },
        );
      },
    );
  }

  void _showErrorDialog(String title, String message) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E1F29) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 28),
            const SizedBox(width: 12),
            Text(title, style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
          ],
        ),
        content: Text(message, style: TextStyle(color: isDark ? Colors.white70 : Colors.black54)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Entendido', style: TextStyle(color: Color(0xFFFF7043))),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog(bool isFallback) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E1F29) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: Color(0xFF00E676), size: 28),
            const SizedBox(width: 12),
            Text('Reporte Enviado', style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
          ],
        ),
        content: Text(
          isFallback
              ? 'Se abrió el compositor de SMS nativo con el reporte redactado. Presiona enviar en la app de mensajes para completarlo.'
              : 'El reporte de incidencia se envió correctamente a la central por hardware SMS directo.',
          style: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Aceptar', style: TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _openSettings() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => const SettingsDialog(),
    );
    if (result == true) {
      _fetchLocation(); // Recheck permissions if settings saved
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryBgColor = Theme.of(context).scaffoldBackgroundColor;
    final cardBgColor = isDark ? const Color(0xFF181922) : Colors.white;
    final accentColor = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: primaryBgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reporte Express',
              style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold, fontSize: 22),
            ),
            Text(
              'Mantenimiento y Soporte Técnico',
              style: TextStyle(color: isDark ? const Color(0xFF8E909B) : Colors.black54, fontSize: 12, fontWeight: FontWeight.w400),
            )
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.settings, color: isDark ? Colors.white70 : Colors.black87),
            onPressed: _openSettings,
            tooltip: 'Configuración de Destino',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Ticket Card representing Physical Support Ticket
                _buildTicketCard(cardBgColor, accentColor, isDark),
                const SizedBox(height: 24),
                // Location Details section
                _buildLocationWidget(cardBgColor, accentColor, isDark),
                const SizedBox(height: 32),
                // Send button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _submitReport,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: Colors.white,
                      elevation: 4,
                      shadowColor: accentColor.withOpacity(0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.send, size: 18),
                        SizedBox(width: 12),
                        Text(
                          'Enviar Reporte por SMS',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // The Glassmorphic Ticket Widget
  Widget _buildTicketCard(Color bgColor, Color accentColor, bool isDark) {
    final textColor = isDark ? Colors.white : Colors.black87;
    final textSecondary = isDark ? Colors.white70 : Colors.black54;
    final borderColor = isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.06);
    final borderLight = isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.04);
    final inputFill = isDark ? Colors.white.withOpacity(0.02) : Colors.black.withOpacity(0.02);
    final shadowColor = isDark ? Colors.black.withOpacity(0.4) : Colors.black.withOpacity(0.05);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: 20,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Column(
        children: [
          // Ticket Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: inputFill,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border(bottom: BorderSide(color: borderLight)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.confirmation_number_outlined, color: Color(0xFFFF7043), size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'TICKET DE INCIDENCIA',
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: borderColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'NUEVO',
                    style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),

          // Ticket Body
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category Chips Selector
                Text(
                  'Categoría del Problema',
                  style: TextStyle(color: textSecondary, fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 48,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final cat = _categories[index];
                      final isSelected = cat['name'] == _selectedCategory;
                      final catColor = cat['color'] as Color;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedCategory = cat['name'];
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: isSelected ? catColor.withOpacity(0.15) : inputFill,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected ? catColor.withOpacity(0.8) : borderColor,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                cat['icon'],
                                size: 16,
                                color: isSelected ? catColor : textSecondary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                cat['name'],
                                style: TextStyle(
                                  color: isSelected ? textColor : textSecondary,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),

                // Description Input
                Text(
                  'Descripción de la Falla',
                  style: TextStyle(color: textSecondary, fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _descController,
                  maxLines: 4,
                  maxLength: 200,
                  style: TextStyle(color: textColor, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Describe el problema con claridad (ej: El aire acondicionado del pasillo central gotea agua constantemente y el piso está resbaloso).',
                    hintStyle: TextStyle(color: isDark ? Colors.white.withOpacity(0.25) : Colors.black38, fontSize: 13),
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
                      borderSide: BorderSide(color: accentColor.withOpacity(0.6)),
                    ),
                    errorStyle: const TextStyle(color: Colors.redAccent),
                    contentPadding: const EdgeInsets.all(16),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Por favor ingresa una descripción del problema';
                    }
                    if (value.trim().length < 10) {
                      return 'La descripción debe tener al menos 10 caracteres';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),

          // Ticket Ticket Tear Effect Spacer
          Row(
            children: List.generate(
              30,
              (index) => Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  height: 4,
                  decoration: BoxDecoration(
                    color: index.isEven ? Colors.transparent : (isDark ? const Color(0xFF0F1015) : const Color(0xFFF5F5F5)),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ),
          
          // Location Details input (Sub-ticket footer)
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ubicación Específica / Detalles de Acceso',
                  style: TextStyle(color: textSecondary, fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _detailsController,
                  style: TextStyle(color: textColor, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'ej. Edificio B, Planta Alta, Oficina 302',
                    hintStyle: TextStyle(color: isDark ? Colors.white.withOpacity(0.25) : Colors.black38, fontSize: 13),
                    prefixIcon: Icon(Icons.location_city, color: isDark ? Colors.white30 : Colors.black38, size: 20),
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
                      borderSide: BorderSide(color: accentColor.withOpacity(0.6)),
                    ),
                    errorStyle: const TextStyle(color: Colors.redAccent),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Ingresa los detalles de ubicación';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Location Monitor Widget
  Widget _buildLocationWidget(Color bgColor, Color accentColor, bool isDark) {
    final statusColor = _currentPosition != null ? const Color(0xFF00E676) : Colors.amber;
    final textColor = isDark ? Colors.white : Colors.black87;
    final textSecondary = isDark ? Colors.white70 : Colors.black54;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.04)),
      ),
      child: Row(
        children: [
          // Indicator icon
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: _isLoadingLocation
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.amber),
                    ),
                  )
                : Icon(
                    _currentPosition != null ? Icons.gps_fixed : Icons.gps_off,
                    color: statusColor,
                    size: 22,
                  ),
          ),
          const SizedBox(width: 16),
          
          // Coordinate Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Ubicación del Dispositivo',
                      style: TextStyle(color: textColor, fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 6),
                    // Blink animation representation
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _isLoadingLocation
                      ? 'Adquiriendo señal GPS...'
                      : _currentPosition != null
                          ? 'Lat: ${_currentPosition!.latitude.toStringAsFixed(5)}, Long: ${_currentPosition!.longitude.toStringAsFixed(5)}'
                          : 'Ubicación desactivada o sin señal',
                  style: TextStyle(
                    color: _currentPosition != null ? textSecondary : (isDark ? Colors.white30 : Colors.black38),
                    fontSize: 12,
                    fontFamily: _currentPosition != null ? 'monospace' : null,
                  ),
                ),
              ],
            ),
          ),

          // Refresh button
          IconButton(
            onPressed: _isLoadingLocation ? null : _fetchLocation,
            icon: Icon(Icons.refresh, color: isDark ? Colors.white60 : Colors.black54),
            tooltip: 'Actualizar GPS',
          ),
        ],
      ),
    );
  }
}

// Stateful Widget for Step-by-Step SMS Sending flow inside Overlay
class SendingOverlayContent extends StatefulWidget {
  final String category;
  final String description;
  final String locationDetails;
  final Position? position;
  final String destinationNumber;
  final Function(bool success, String? error, bool isFallback) onFinish;
  final Future<Position?> Function() onRefreshLocation;

  const SendingOverlayContent({
    Key? key,
    required this.category,
    required this.description,
    required this.locationDetails,
    required this.position,
    required this.destinationNumber,
    required this.onFinish,
    required this.onRefreshLocation,
  }) : super(key: key);

  @override
  _SendingOverlayContentState createState() => _SendingOverlayContentState();
}

class _SendingOverlayContentState extends State<SendingOverlayContent> {
  int _currentStep = 0;
  String? _errorMessage;

  // Status variables
  bool _step1Passed = false;
  bool _step2Passed = false;
  bool _step3Passed = false;
  bool _step4Passed = false;

  @override
  void initState() {
    super.initState();
    _startSendingProcess();
  }

  void _startSendingProcess() async {
    final SmsService smsService = SmsService();

    // STEP 1: Validando configuración
    setState(() => _currentStep = 1);
    await Future.delayed(const Duration(milliseconds: 800));
    if (widget.destinationNumber.isEmpty) {
      _fail('El número de destino no está configurado.');
      return;
    }
    setState(() => _step1Passed = true);

    // STEP 2: Detectando ubicación GPS
    setState(() => _currentStep = 2);
    Position? pos = widget.position;
    if (pos == null) {
      // If not fetched, try to fetch it now
      pos = await widget.onRefreshLocation();
    }
    await Future.delayed(const Duration(milliseconds: 800));
    setState(() => _step2Passed = true);

    // STEP 3: Generando mensaje SMS
    setState(() => _currentStep = 3);
    await Future.delayed(const Duration(milliseconds: 800));
    final String latLongStr = pos != null
        ? '${pos.latitude.toStringAsFixed(5)},${pos.longitude.toStringAsFixed(5)}'
        : 'No disp.';
    final String messageBody =
        '[ReporteExpress]\nCat: ${widget.category}\nDesc: ${widget.description}\nUbic: $latLongStr\nDetalles: ${widget.locationDetails}';
    setState(() => _step3Passed = true);

    // STEP 4: Enviando SMS por hardware
    setState(() => _currentStep = 4);
    await Future.delayed(const Duration(milliseconds: 500));
    
    final result = await smsService.sendSms(
      to: widget.destinationNumber,
      message: messageBody,
    );

    if (result.success) {
      setState(() => _step4Passed = true);
      await Future.delayed(const Duration(milliseconds: 500));
      widget.onFinish(true, null, result.isFallbackLauncher);
    } else {
      _fail(result.error ?? 'Error desconocido de hardware de red móvil.');
    }
  }

  void _fail(String error) {
    setState(() {
      _errorMessage = error;
    });
    // Let user see the error for 2 seconds before returning
    Future.delayed(const Duration(seconds: 2), () {
      widget.onFinish(false, error, false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = Theme.of(context).primaryColor;
    const successColor = Color(0xFF00E676);
    final inactiveColor = isDark ? const Color(0xFF333547) : Colors.black12;

    return WillPopScope(
      onWillPop: () async => false, // Prevent dismissal
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(28),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF16171E) : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.08)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(activeColor),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    'Enviando Incidencia...',
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              // Step 1
              _buildStepRow(
                text: 'Validando configuración de destino',
                isActive: _currentStep == 1,
                isCompleted: _step1Passed,
                activeColor: activeColor,
                successColor: successColor,
                inactiveColor: inactiveColor,
              ),
              const SizedBox(height: 12),
              
              // Step 2
              _buildStepRow(
                text: 'Obteniendo coordenadas GPS',
                isActive: _currentStep == 2,
                isCompleted: _step2Passed,
                activeColor: activeColor,
                successColor: successColor,
                inactiveColor: inactiveColor,
              ),
              const SizedBox(height: 12),

              // Step 3
              _buildStepRow(
                text: 'Generando formato del reporte',
                isActive: _currentStep == 3,
                isCompleted: _step3Passed,
                activeColor: activeColor,
                successColor: successColor,
                inactiveColor: inactiveColor,
              ),
              const SizedBox(height: 12),

              // Step 4
              _buildStepRow(
                text: 'Enviando mensaje vía hardware SMS',
                isActive: _currentStep == 4,
                isCompleted: _step4Passed,
                activeColor: activeColor,
                successColor: successColor,
                inactiveColor: inactiveColor,
              ),
              
              if (_errorMessage != null) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error, color: Colors.redAccent, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 12,
                            decoration: TextDecoration.none,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepRow({
    required String text,
    required bool isActive,
    required bool isCompleted,
    required Color activeColor,
    required Color successColor,
    required Color inactiveColor,
  }) {
    Color iconBgColor = inactiveColor;
    Widget iconWidget = const SizedBox(width: 16, height: 16);
    TextStyle textStyle = const TextStyle(
      color: Colors.white30,
      fontSize: 14,
      fontWeight: FontWeight.normal,
      decoration: TextDecoration.none,
    );

    if (isCompleted) {
      iconBgColor = successColor.withOpacity(0.15);
      iconWidget = Icon(Icons.check, color: successColor, size: 14);
      textStyle = const TextStyle(
        color: Colors.white70,
        fontSize: 14,
        fontWeight: FontWeight.normal,
        decoration: TextDecoration.none,
      );
    } else if (isActive) {
      iconBgColor = activeColor.withOpacity(0.15);
      iconWidget = Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: activeColor,
          shape: BoxShape.circle,
        ),
      );
      textStyle = const TextStyle(
        color: Colors.white,
        fontSize: 14,
        fontWeight: FontWeight.bold,
        decoration: TextDecoration.none,
      );
    }

    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: iconBgColor,
            shape: BoxShape.circle,
          ),
          child: Center(child: iconWidget),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: textStyle,
          ),
        ),
      ],
    );
  }
}
