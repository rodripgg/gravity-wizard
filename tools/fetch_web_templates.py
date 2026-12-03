#!/usr/bin/env python3
"""Descarga solo las plantillas de exportación Web de Godot (unos 20 MB) en vez del
paquete completo de 1,2 GB, usando peticiones HTTP por rangos sobre el .tpz (zip).

Uso: python3 tools/fetch_web_templates.py [version]   (por defecto 4.6)
"""
import io
import os
import sys
import urllib.request
import zipfile

VERSION = sys.argv[1] if len(sys.argv) > 1 else "4.6"
URL = "https://github.com/godotengine/godot/releases/download/%s-stable/Godot_v%s-stable_export_templates.tpz" % (VERSION, VERSION)
FILES = ["templates/web_nothreads_release.zip", "templates/web_nothreads_debug.zip"]
DEST = os.path.expanduser("~/.local/share/godot/export_templates/%s.stable" % VERSION)


class RemoteFile(io.RawIOBase):
    def __init__(self, url):
        head = urllib.request.urlopen(urllib.request.Request(url, method="HEAD"))
        self.url, self.size, self.pos = head.url, int(head.headers["Content-Length"]), 0

    def seekable(self):
        return True

    def readable(self):
        return True

    def tell(self):
        return self.pos

    def seek(self, offset, whence=0):
        self.pos = offset if whence == 0 else (self.pos + offset if whence == 1 else self.size + offset)
        return self.pos

    def readinto(self, buf):
        n = min(len(buf), self.size - self.pos)
        if n <= 0:
            return 0
        req = urllib.request.Request(self.url, headers={"Range": "bytes=%d-%d" % (self.pos, self.pos + n - 1)})
        data = urllib.request.urlopen(req).read()
        buf[:len(data)] = data
        self.pos += len(data)
        return len(data)


os.makedirs(DEST, exist_ok=True)
archive = zipfile.ZipFile(io.BufferedReader(RemoteFile(URL), buffer_size=1 << 20))
for name in FILES:
    with open(os.path.join(DEST, os.path.basename(name)), "wb") as f:
        f.write(archive.read(name))
    print("instalado", os.path.join(DEST, os.path.basename(name)))
