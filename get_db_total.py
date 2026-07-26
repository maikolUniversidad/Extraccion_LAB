import sqlite3, sys
DB = r"C:\Users\MAIKOL\Documents\Desarrollos\Extraccion_Lab\data\extraccion_lab.db"
try:
    c = sqlite3.connect(DB, timeout=5)
    n = c.execute("SELECT COUNT(*) FROM registros_detalle").fetchone()[0]
    c.close()
    print(n)
except Exception as e:
    print(0)
