import re, sys
t = open(sys.argv[1]).read()
t = re.sub(r'static[^;{]*\{.*?\n\}', '', t, flags=re.S)
names = set(re.findall(r'\b([a-zA-Z_]\w*)\s*\([^()]*\);', t)) | {'dummy_method_to_enforce_bundling', 'session_get_rgba'}
print('\n'.join('void *%s(void) { return 0; }' % n for n in sorted(names)))
