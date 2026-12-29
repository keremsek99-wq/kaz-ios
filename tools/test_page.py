"""Test sayfasındaki motoru Shared/engine.js ile günceller. Kullanım: python3 tools/test_page.py <test.html>"""
import pathlib, sys
kok = pathlib.Path(__file__).parent.parent
motor = (kok / "Shared/engine.js").read_text(encoding="utf-8").split("/*ENGINE*/")[1].split("/*END*/")[0]
sayfa = pathlib.Path(sys.argv[1])
bas, kalan = sayfa.read_text(encoding="utf-8").split("/*ENGINE*/", 1)
son = kalan.split("/*END*/", 1)[1]
sayfa.write_text(bas + "/*ENGINE*/" + motor + "/*END*/" + son, encoding="utf-8")
