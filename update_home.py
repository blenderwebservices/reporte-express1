import re
import sys

with open('lib/screens/home_screen.dart', 'r') as f:
    content = f.read()

# build method
content = content.replace(
'''  @override
  Widget build(BuildContext context) {
    const primaryBgColor = Color(0xFF0F1015);
    const cardBgColor = Color(0xFF181922);
    const accentColor = Color(0xFFFF7043); // Premium Neon Orange

    return Scaffold(
      backgroundColor: primaryBgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reporte Express',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22),
            ),
            Text(
              'Mantenimiento y Soporte Técnico',
              style: TextStyle(color: Color(0xFF8E909B), fontSize: 12, fontWeight: FontWeight.w400),
            )
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white70),''',
'''  @override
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
            icon: Icon(Icons.settings, color: isDark ? Colors.white70 : Colors.black87),'''
)

content = content.replace('_buildTicketCard(cardBgColor, accentColor),', '_buildTicketCard(cardBgColor, accentColor, isDark),')
content = content.replace('_buildLocationWidget(cardBgColor, accentColor),', '_buildLocationWidget(cardBgColor, accentColor, isDark),')

# _buildTicketCard signature
content = content.replace(
'''  Widget _buildTicketCard(Color bgColor, Color accentColor) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),''',
'''  Widget _buildTicketCard(Color bgColor, Color accentColor, bool isDark) {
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
            color: shadowColor,'''
)

# Replace in ticket card header
content = content.replace(
'''            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.02),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.04))),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.confirmation_number_outlined, color: Color(0xFFFF7043), size: 20),
                    SizedBox(width: 8),
                    Text(
                      'TICKET DE INCIDENCIA',
                      style: TextStyle(
                        color: Colors.white,''',
'''            decoration: BoxDecoration(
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
                        color: textColor,'''
)

content = content.replace(
'''                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'NUEVO',
                    style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),''',
'''                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: borderColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'NUEVO',
                    style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),'''
)

# Ticket body
content = content.replace('''const Text(
                  'Categoría del Problema',
                  style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold),
                ),''',
'''Text(
                  'Categoría del Problema',
                  style: TextStyle(color: textSecondary, fontSize: 13, fontWeight: FontWeight.bold),
                ),''')

content = content.replace('''                          decoration: BoxDecoration(
                            color: isSelected ? catColor.withOpacity(0.15) : Colors.white.withOpacity(0.03),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected ? catColor.withOpacity(0.8) : Colors.white.withOpacity(0.06),
                              width: 1.5,
                            ),
                          ),''',
'''                          decoration: BoxDecoration(
                            color: isSelected ? catColor.withOpacity(0.15) : inputFill,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected ? catColor.withOpacity(0.8) : borderColor,
                              width: 1.5,
                            ),
                          ),''')

content = content.replace('''                              Icon(
                                cat['icon'],
                                size: 16,
                                color: isSelected ? catColor : Colors.white60,
                              ),''',
'''                              Icon(
                                cat['icon'],
                                size: 16,
                                color: isSelected ? catColor : textSecondary,
                              ),''')

content = content.replace('''                              Text(
                                cat['name'],
                                style: TextStyle(
                                  color: isSelected ? Colors.white : Colors.white70,''',
'''                              Text(
                                cat['name'],
                                style: TextStyle(
                                  color: isSelected ? textColor : textSecondary,''')

# Description Input
content = content.replace('''                const Text(
                  'Descripción de la Falla',
                  style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold),
                ),''',
'''                Text(
                  'Descripción de la Falla',
                  style: TextStyle(color: textSecondary, fontSize: 13, fontWeight: FontWeight.bold),
                ),''')

content = content.replace('''                TextFormField(
                  controller: _descController,
                  maxLines: 4,
                  maxLength: 200,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Describe el problema con claridad (ej: El aire acondicionado del pasillo central gotea agua constantemente y el piso está resbaloso).',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.25), fontSize: 13),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.02),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: Colors.white.withOpacity(0.04)),
                    ),''',
'''                TextFormField(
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
                    ),''')

content = content.replace('''                    color: index.isEven ? Colors.transparent : const Color(0xFF0F1015),''',
'''                    color: index.isEven ? Colors.transparent : (isDark ? const Color(0xFF0F1015) : const Color(0xFFF5F5F5)),''')

# Details
content = content.replace('''                const Text(
                  'Ubicación Específica / Detalles de Acceso',
                  style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold),
                ),''',
'''                Text(
                  'Ubicación Específica / Detalles de Acceso',
                  style: TextStyle(color: textSecondary, fontSize: 13, fontWeight: FontWeight.bold),
                ),''')

content = content.replace('''                TextFormField(
                  controller: _detailsController,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'ej. Edificio B, Planta Alta, Oficina 302',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.25), fontSize: 13),
                    prefixIcon: Icon(Icons.location_city, color: Colors.white30, size: 20),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.02),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: Colors.white.withOpacity(0.04)),
                    ),''',
'''                TextFormField(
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
                    ),''')


# Location widget
content = content.replace('''  Widget _buildLocationWidget(Color bgColor, Color accentColor) {
    final statusColor = _currentPosition != null ? const Color(0xFF00E676) : Colors.amber;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.04)),
      ),''',
'''  Widget _buildLocationWidget(Color bgColor, Color accentColor, bool isDark) {
    final statusColor = _currentPosition != null ? const Color(0xFF00E676) : Colors.amber;
    final textColor = isDark ? Colors.white : Colors.black87;
    final textSecondary = isDark ? Colors.white70 : Colors.black54;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.04)),
      ),''')

content = content.replace('''                    Text(
                      'Ubicación del Dispositivo',
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                    ),''',
'''                    Text(
                      'Ubicación del Dispositivo',
                      style: TextStyle(color: textColor, fontSize: 13, fontWeight: FontWeight.bold),
                    ),''')

content = content.replace('''                  style: TextStyle(
                    color: _currentPosition != null ? Colors.white70 : Colors.white30,''',
'''                  style: TextStyle(
                    color: _currentPosition != null ? textSecondary : (isDark ? Colors.white30 : Colors.black38),''')

content = content.replace('''          IconButton(
            onPressed: _isLoadingLocation ? null : _fetchLocation,
            icon: const Icon(Icons.refresh, color: Colors.white60),''',
'''          IconButton(
            onPressed: _isLoadingLocation ? null : _fetchLocation,
            icon: Icon(Icons.refresh, color: isDark ? Colors.white60 : Colors.black54),''')


with open('lib/screens/home_screen.dart', 'w') as f:
    f.write(content)
