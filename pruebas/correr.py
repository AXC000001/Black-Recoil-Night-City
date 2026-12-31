"""Corre prueba.lua con un LuaJIT de otro programa (CET también usa LuaJIT). Solo lee la DLL.
Uso: LUAJIT=<ruta a la DLL> python correr.py   p. ej. lua51.dll de OBS Studio o lua_shared.dll de Garry's Mod"""
import ctypes, os, sys
DLL = os.path.abspath(os.environ["LUAJIT"])
aqui = os.path.dirname(os.path.abspath(__file__))
mod = os.path.join(aqui, r"..\prototipo\bin\x64\plugins\cyber_engine_tweaks\mods\BlackRecoilNC")
mod = os.path.normpath(mod).replace("\\", "/")
os.add_dll_directory(os.path.dirname(DLL))
L = ctypes.CDLL(DLL)
P, S, I = ctypes.c_void_p, ctypes.c_char_p, ctypes.c_int
L.luaL_newstate.restype = P
L.luaL_openlibs.argtypes = [P]
L.luaL_loadbuffer.argtypes = [P, S, ctypes.c_size_t, S]
L.lua_pcall.argtypes = [P, I, I, I]
L.lua_tolstring.argtypes, L.lua_tolstring.restype = [P, I, P], S
st = L.luaL_newstate()
L.luaL_openlibs(st)
def leer(ruta):
    with open(ruta, "rb") as f: return f.read()
L.lua_setfield.argtypes = [P, I, S]
def fallo(): return (L.lua_tolstring(st, -1, None) or b"(sin mensaje)").decode("utf-8", "replace")
def cargar(ruta, nombre):
    codigo = leer(ruta)
    if L.luaL_loadbuffer(st, codigo, len(codigo), nombre): sys.exit(fallo())
GLOBALES = -10002
cargar(mod + "/init.lua", b"init"); L.lua_setfield(st, GLOBALES, b"CARGAR_INIT")
cargar(mod + "/medir.lua", b"medir"); L.lua_setfield(st, GLOBALES, b"CARGAR_MEDIR")
cargar(os.path.join(aqui, "prueba.lua"), b"prueba")
mal = L.lua_pcall(st, 0, 1, 0)
print(fallo())
sys.exit(1 if mal else 0)
