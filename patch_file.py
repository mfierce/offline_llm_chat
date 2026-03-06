import re, os

analyze_file = r"d:\brower agent\offline_llm_chat\analyze_out4.txt"
base_dir = r"d:\brower agent\offline_llm_chat"

with open(analyze_file, "r") as f:
    lines = f.readlines()

for line in lines:
    # Look for invalid_constant
    if 'invalid_constant' in line:
        # e.g. error - Invalid constant value - lib\screens\chat_screen.dart:432:32 - invalid_constant
        m = re.search(r'lib\\(.*?\.dart):(\d+):', line)
        if m:
            filepath = os.path.join(base_dir, 'lib', m.group(1))
            line_idx = int(m.group(2)) - 1
            if os.path.exists(filepath):
                with open(filepath, 'r', encoding='utf-8') as file:
                    content_lines = file.read().split('\n')
                
                # We need to remove 'const' from that line
                # Sometimes const is a few lines above if it's a multiline widget
                # Let's search upwards from line_idx for the closest 'const ' and remove it
                for idx in range(line_idx, max(-1, line_idx - 10), -1):
                    if 'const ' in content_lines[idx]:
                        # Only replace the last 'const ' or just remove it
                        content_lines[idx] = re.sub(r'\bconst\s+', '', content_lines[idx], count=1)
                        with open(filepath, 'w', encoding='utf-8') as file:
                            file.write('\n'.join(content_lines))
                        break

    # Look for undefined_identifier
    if "Undefined name 'context'" in line:
        m = re.search(r'lib\\(.*?\.dart):(\d+):', line)
        if m:
            filepath = os.path.join(base_dir, 'lib', m.group(1))
            line_idx = int(m.group(2)) - 1
            if os.path.exists(filepath):
                with open(filepath, 'r', encoding='utf-8') as file:
                    content_lines = file.read().split('\n')
                # For chat_screen.dart, it's inside _actionItem (maybe?)
                # We just need to find the function signature above and insert 'BuildContext context, '
                for idx in range(line_idx, max(-1, line_idx - 30), -1):
                    # We look for a method definition: Widget _something(... ) or List<Widget> _something(
                    match = re.search(r'(Widget|List<Widget>|IconData|void)\s+_[a-zA-Z0-9]+\(', content_lines[idx])
                    if match:
                        if 'BuildContext context' not in content_lines[idx]:
                            content_lines[idx] = content_lines[idx].replace('(', '(BuildContext context, ')
                            content_lines[idx] = content_lines[idx].replace('(BuildContext context, )', '(BuildContext context)')
                            with open(filepath, 'w', encoding='utf-8') as file:
                                file.write('\n'.join(content_lines))
                        break
