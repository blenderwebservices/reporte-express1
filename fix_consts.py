import re

with open('lib/widgets/settings_dialog.dart', 'r') as f:
    content = f.read()

# Replace 'const Text(... textColor ...)' with 'Text(... textColor ...)'
content = re.sub(r'const\s+(Text\([^)]*textColor[^)]*\))', r'\1', content)
content = re.sub(r'const\s+(Text\([^)]*textSecondary[^)]*\))', r'\1', content)

# Also fix const TextStyle
content = re.sub(r'const\s+(TextStyle\([^)]*textColor[^)]*\))', r'\1', content)
content = re.sub(r'const\s+(TextStyle\([^)]*textSecondary[^)]*\))', r'\1', content)

# Check for multi-line where const is before Text and TextStyle is inside
# Example:
# const Text(
#   'abc',
#   style: TextStyle(color: textSecondary),
# )
# It's better to just do a global replace of "const Text" to "Text" and "const TextStyle" to "TextStyle" where they shouldn't be const.
# Since we know the errors are around textColor and textSecondary, we can just remove `const` from specific lines by regex on the whole file where it matches `const Text` or `const TextStyle` and has `textColor` or `textSecondary` in the following few lines, but a simple text replace is safer.

# Let's just remove all `const ` before `Text` and `TextStyle` in the file. It might remove some valid consts, but Dart allows omitting const. It might trigger a lint but won't fail compilation.
# Wait, removing all `const` might be too aggressive if they are inside a `const []` list.
# Let's do targeted replacements.
content = content.replace("const Text(\n            'Configuración Protegida',\n            style: TextStyle(\n              color: textColor,", "Text(\n            'Configuración Protegida',\n            style: TextStyle(\n              color: textColor,")

content = content.replace("const TextStyle(\n              color: textColor,\n              fontSize: 24,", "TextStyle(\n              color: textColor,\n              fontSize: 24,")

content = content.replace("const Text(\n                    'Configuración',\n                    style: TextStyle(\n                      color: textColor,", "Text(\n                    'Configuración',\n                    style: TextStyle(\n                      color: textColor,")

content = content.replace("const Text(\n                'Número Celular de Destino',\n                style: TextStyle(\n                  color: textSecondary,", "Text(\n                'Número Celular de Destino',\n                style: TextStyle(\n                  color: textSecondary,")

content = content.replace("const Text(\n                'Tema de la Aplicación',\n                style: TextStyle(\n                  color: textSecondary,", "Text(\n                'Tema de la Aplicación',\n                style: TextStyle(\n                  color: textSecondary,")

content = content.replace("const Text(\n                'Estado de Permisos de Hardware',\n                style: TextStyle(\n                  color: textSecondary,", "Text(\n                'Estado de Permisos de Hardware',\n                style: TextStyle(\n                  color: textSecondary,")

content = content.replace("const Text(\n                'Cambiar PIN de Acceso',\n                style: TextStyle(\n                  color: textSecondary,", "Text(\n                'Cambiar PIN de Acceso',\n                style: TextStyle(\n                  color: textSecondary,")

with open('lib/widgets/settings_dialog.dart', 'w') as f:
    f.write(content)
