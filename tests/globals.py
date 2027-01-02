"""Ищет имена, которых нет: опечатки и переменные, к которым обратились раньше их local. Luau молча читает там nil.
Запуск: python3 tests/globals.py"""
import glob, os, re, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

COMPILE = os.environ.get("LUAU", "luau") + "-compile"
KNOWN = set("""game workspace script Instance Vector3 Vector2 CFrame Color3 UDim2 UDim Enum math table string task os utf8 coroutine bit32 buffer debug
print warn error assert pcall xpcall require typeof type tostring tonumber ipairs pairs next select unpack setmetatable getmetatable rawget rawset rawequal rawlen
tick time NumberSequence NumberSequenceKeypoint ColorSequence ColorSequenceKeypoint NumberRange TweenInfo Random Rect Font RaycastParams OverlapParams Ray Region3 Content
BrickColor PhysicalProperties DateTime shared _G gcinfo collectgarbage elapsedTime wait spawn delay Axes Faces PathWaypoint vector newproxy""".split())

def look(path):
    out = subprocess.run([COMPILE, "--text", "-O0", path], capture_output=True).stdout.decode("utf-8", "replace")
    names = re.findall(r"^\s*(?:\d+:\s*)?(?:GETGLOBAL|SETGLOBAL|GETIMPORT)\b[^\[\n]*\['?([A-Za-z_]\w*)", out, re.M)
    return path, len(names), sorted(set(names) - KNOWN)

files = sorted(glob.glob("src/**/*.luau", recursive=True))
bad = seen = 0
with ThreadPoolExecutor(4) as pool:
    for path, count, names in pool.map(look, files):
        seen += count
        for name in names:
            bad += 1
            print("НЕТ ТАКОГО ИМЕНИ: %s в %s" % (name, path))
assert seen > 1000, "байткод не прочитан: поменялся вывод luau-compile"
print("ОШИБКА: %d" % bad if bad else "OK: лишних глобальных имён нет, файлов %d" % len(files))
sys.exit(1 if bad else 0)
