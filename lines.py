# lines.py: a line of a test that the warning of the build tool tore in two is put together again
import re
def whole_lines(text): return re.sub(r"warning: '--build-system native' has been deprecated[^\n]*\n", "", text)
