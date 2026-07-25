import re

with open('lib/screens/home_screen.dart', 'r') as f:
    content = f.read()

# _showErrorDialog
content = content.replace(
'''  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1F29),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 28),
            const SizedBox(width: 12),
            Text(title, style: const TextStyle(color: Colors.white)),
          ],
        ),
        content: Text(message, style: const TextStyle(color: Colors.white70)),''',
'''  void _showErrorDialog(String title, String message) {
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
        content: Text(message, style: TextStyle(color: isDark ? Colors.white70 : Colors.black54)),'''
)

# _showSuccessDialog
content = content.replace(
'''  void _showSuccessDialog(bool isFallback) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1F29),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.check_circle_outline, color: Color(0xFF00E676), size: 28),
            const SizedBox(width: 12),
            Text('Reporte Enviado', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: Text(
          isFallback
              ? 'Se abrió el compositor de SMS nativo con el reporte redactado. Presiona enviar en la app de mensajes para completarlo.'
              : 'El reporte de incidencia se envió correctamente a la central por hardware SMS directo.',
          style: const TextStyle(color: Colors.white70),
        ),''',
'''  void _showSuccessDialog(bool isFallback) {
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
        ),'''
)


# SendingOverlayContent
content = content.replace(
'''  @override
  Widget build(BuildContext context) {
    const activeColor = Color(0xFFFF7043);
    const successColor = Color(0xFF00E676);
    const inactiveColor = Color(0xFF333547);

    return WillPopScope(
      onWillPop: () async => false, // Prevent dismissal
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(28),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF16171E),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(activeColor),
                    ),
                  ),
                  SizedBox(width: 14),
                  Text(
                    'Enviando Incidencia...',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ),''',
'''  @override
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
              ),'''
)


content = content.replace(
'''  Widget _buildStepRow({
    required String text,
    required bool isActive,
    required bool isCompleted,
    required Color activeColor,
    required Color successColor,
    required Color inactiveColor,
  }) {
    Color iconColor;
    IconData icon;
    
    if (isCompleted) {
      iconColor = successColor;
      icon = Icons.check_circle;
    } else if (isActive) {
      iconColor = activeColor;
      icon = Icons.radio_button_checked;
    } else {
      iconColor = inactiveColor;
      icon = Icons.radio_button_unchecked;
    }

    return Row(
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: isActive || isCompleted ? Colors.white : Colors.white30,
              fontSize: 14,
              decoration: TextDecoration.none,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }''',
'''  Widget _buildStepRow({
    required String text,
    required bool isActive,
    required bool isCompleted,
    required Color activeColor,
    required Color successColor,
    required Color inactiveColor,
  }) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    Color iconColor;
    IconData icon;
    
    if (isCompleted) {
      iconColor = successColor;
      icon = Icons.check_circle;
    } else if (isActive) {
      iconColor = activeColor;
      icon = Icons.radio_button_checked;
    } else {
      iconColor = inactiveColor;
      icon = Icons.radio_button_unchecked;
    }

    return Row(
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: isActive || isCompleted ? (isDark ? Colors.white : Colors.black87) : (isDark ? Colors.white30 : Colors.black38),
              fontSize: 14,
              decoration: TextDecoration.none,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }'''
)

with open('lib/screens/home_screen.dart', 'w') as f:
    f.write(content)
