import os
import re

lib_dir = r"d:\brower agent\offline_llm_chat\lib"

# The properties in AppTheme
properties = [
    'bgDeepNavy', 'bgSurface', 'bgCard', 'bgCardHover', 'accentBlue',
    'accentBlueBright', 'accentBlueLight', 'borderColor', 'textPrimary',
    'textSecondary', 'textMuted', 'messageBubbleBg', 'userBubbleBg',
    'inputBg', 'dividerColor'
]

pattern = re.compile(r'AppTheme\.\b(' + '|'.join(properties) + r')\b')

for root, dirs, files in os.walk(lib_dir):
    for f in files:
        if f.endswith('.dart'):
            filepath = os.path.join(root, f)
            with open(filepath, 'r', encoding='utf-8') as file:
                content = file.read()

            if pattern.search(content):
                # Calculate relative path to app_colors.dart
                rel_path = os.path.relpath(os.path.join(lib_dir, 'theme', 'app_colors.dart'), root)
                rel_path = rel_path.replace('\\', '/')
                import_statement = f"import '{rel_path}';"

                # Refactor AppTheme -> context.colors
                content = pattern.sub(r'context.colors.\1', content)

                # Add import if missing
                if 'app_colors.dart' not in content:
                    last_import_match = list(re.finditer(r"^import\s+.*?;", content, re.MULTILINE))
                    if last_import_match:
                        last_import = last_import_match[-1]
                        end_idx = last_import.end()
                        content = content[:end_idx] + "\n" + import_statement + content[end_idx:]
                    else:
                        content = import_statement + "\n\n" + content

                with open(filepath, 'w', encoding='utf-8') as file:
                    file.write(content)
                print(f"Refactored: {filepath}")
