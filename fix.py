import re

path = '/home/racewon/example-app/resources/views/components/app/sidebar.blade.php'
with open(path, 'r') as f:
    text = f.read()

# Replace ANY literal backslash in the class names, or \\' with '
text = text.replace(r"\'", "'")
text = text.replace(r"\!", "!")

with open(path, 'w') as f:
    f.write(text)

print('Escaped single quotes removed correctly.')
