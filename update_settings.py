import re

with open('lib/widgets/settings_dialog.dart', 'r') as f:
    content = f.read()

# build method
content = content.replace(
'''  @override
  Widget build(BuildContext context) {
    // Premium dark design elements
    const darkBackgroundColor = Color(0xFF16171E);
    const surfaceColor = Color(0xFF21232D);
    const accentColor = Color(0xFFFF7043); // Neon Orange
    const textSecondaryColor = Color(0xFF8E909B);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: !_isUnlocked ? _buildPinScreen(darkBackgroundColor, accentColor, textSecondaryColor) : _buildSettingsForm(darkBackgroundColor, surfaceColor, accentColor, textSecondaryColor),
      ),
    );
  }''',
'''  @override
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
  }'''
)


content = content.replace(
'''  Widget _buildPinScreen(Color bgColor, Color accentColor, Color textSecondary) {''',
'''  Widget _buildPinScreen(Color bgColor, Color accentColor, Color textSecondary, bool isDark) {
    final textColor = isDark ? Colors.white : Colors.black87;
    final borderColor = isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.08);
    final inputFill = isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.04);
    final borderLight = isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05);'''
)

# pin screen replacements
content = content.replace('''        border: Border.all(color: Colors.white.withOpacity(0.08)),''', '''        border: Border.all(color: borderColor),''')
content = content.replace('''            color: Colors.black.withOpacity(0.5),''', '''            color: isDark ? Colors.black.withOpacity(0.5) : Colors.black.withOpacity(0.05),''')
content = content.replace('''              color: Colors.white,''', '''              color: textColor,''')
content = content.replace('''              fillColor: Colors.white.withOpacity(0.04),''', '''              fillColor: inputFill,''')
content = content.replace('''                borderSide: BorderSide(color: Colors.white.withOpacity(0.05)),''', '''                borderSide: BorderSide(color: borderLight),''')
content = content.replace('''                    foregroundColor: Colors.white70,''', '''                    foregroundColor: isDark ? Colors.white70 : Colors.black54,''')

# Settings form
content = content.replace(
'''  Widget _buildSettingsForm(Color bgColor, Color surfaceColor, Color accentColor, Color textSecondary) {''',
'''  Widget _buildSettingsForm(Color bgColor, Color surfaceColor, Color accentColor, Color textSecondary, bool isDark) {
    final textColor = isDark ? Colors.white : Colors.black87;
    final borderColor = isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.08);
    final inputFill = isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.04);
    final borderLight = isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05);'''
)

# settings form replacements
content = content.replace('''        border: Border.all(color: Colors.white.withOpacity(0.08)),''', '''        border: Border.all(color: borderColor),''')
content = content.replace('''            color: Colors.black.withOpacity(0.6),''', '''            color: isDark ? Colors.black.withOpacity(0.6) : Colors.black.withOpacity(0.05),''')
content = content.replace('''                      color: Colors.white,''', '''                      color: textColor,''')
content = content.replace('''                  color: Colors.white70,''', '''                  color: textSecondary,''')
content = content.replace('''                style: const TextStyle(color: Colors.white),''', '''                style: TextStyle(color: textColor),''')
content = content.replace('''                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.2)),''', '''                  hintStyle: TextStyle(color: isDark ? Colors.white.withOpacity(0.2) : Colors.black26),''')
content = content.replace('''                  fillColor: Colors.white.withOpacity(0.04),''', '''                  fillColor: inputFill,''')
content = content.replace('''                    borderSide: BorderSide(color: Colors.white.withOpacity(0.05)),''', '''                    borderSide: BorderSide(color: borderLight),''')
content = content.replace('''                  color: Colors.white.withOpacity(0.04),''', '''                  color: inputFill,''')
content = content.replace('''                    dropdownColor: const Color(0xFF21232D),''', '''                    dropdownColor: surfaceColor,''')
content = content.replace('''                    icon: const Icon(Icons.arrow_drop_down, color: Colors.white54),''', '''                    icon: Icon(Icons.arrow_drop_down, color: isDark ? Colors.white54 : Colors.black54),''')
content = content.replace('''                    style: const TextStyle(color: Colors.white, fontSize: 16),''', '''                    style: TextStyle(color: textColor, fontSize: 16),''')

content = content.replace(
'''              _buildPermissionTile(
                title: 'Hardware de SMS (Red Móvil)',
                isGranted: _smsPermissionGranted,
                onRequest: _requestSmsPermission,
                accentColor: accentColor,
              ),
              const SizedBox(height: 8),
              _buildPermissionTile(
                title: 'Hardware de Ubicación (GPS)',
                isGranted: _locationPermissionGranted,
                onRequest: _requestLocationPermission,
                accentColor: accentColor,
              ),''',
'''              _buildPermissionTile(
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
              ),'''
)

content = content.replace('''              const Divider(color: Colors.white10),''', '''              Divider(color: isDark ? Colors.white10 : Colors.black12),''')
content = content.replace('''                style: const TextStyle(color: Colors.white, letterSpacing: 2),''', '''                style: TextStyle(color: textColor, letterSpacing: 2),''')
content = content.replace('''                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.2), letterSpacing: 0),''', '''                  hintStyle: TextStyle(color: isDark ? Colors.white.withOpacity(0.2) : Colors.black26, letterSpacing: 0),''')
content = content.replace('''                  prefixIcon: Icon(Icons.pin, color: Colors.white24, size: 20),''', '''                  prefixIcon: Icon(Icons.pin, color: isDark ? Colors.white24 : Colors.black26, size: 20),''')
content = content.replace('''                    foregroundColor: Colors.white60,''', '''                    foregroundColor: isDark ? Colors.white60 : Colors.black54,''')

content = content.replace(
'''  Widget _buildPermissionTile({
    required String title,
    required bool isGranted,
    required VoidCallback onRequest,
    required Color accentColor,
  }) {''',
'''  Widget _buildPermissionTile({
    required String title,
    required bool isGranted,
    required VoidCallback onRequest,
    required Color accentColor,
    required bool isDark,
  }) {
    final textColor = isDark ? Colors.white : Colors.black87;
    final borderColor = isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.04);
    final inputFill = isDark ? Colors.white.withOpacity(0.02) : Colors.black.withOpacity(0.02);'''
)

content = content.replace('''      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.04)),
      ),''', '''      decoration: BoxDecoration(
        color: inputFill,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),''')

content = content.replace('''                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),''', '''                  style: TextStyle(color: textColor, fontSize: 13, fontWeight: FontWeight.w500),''')

with open('lib/widgets/settings_dialog.dart', 'w') as f:
    f.write(content)
