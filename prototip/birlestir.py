"""kaynak/ içindeki üç dosyayı tek index.html yapar: python prototip/birlestir.py"""
from pathlib import Path
B = Path(__file__).parent
k = lambda n: (B / "kaynak" / n).read_text(encoding="utf-8")
s = k("sayfa.html").rstrip("\n") + "\n<script>\n" + k("chibi.js") + "\n</script>\n<script>" + k("app.js") + "</script></body></html>\n"
(B / "index.html").write_text(s, encoding="utf-8", newline="\n")
