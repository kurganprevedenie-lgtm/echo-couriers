# Слои окон.
import os,re
C="src/client/"
# Окно, где меняют ZIndex, обязано раскладывать слои по-новому (Sibling), иначе рамка закрывает собственный текст.
FLAT={"Travel.luau":"подпись без вложенных надписей","UiPhoto.luau":"вспышка без вложенных надписей"}
wrong=[]
for n in sorted(os.listdir(C)):
    s=open(C+n).read()
    if 'ScreenGui"' in s and re.search(r"\bZIndex\b[^\n]*=",s) and "ZIndexBehavior.Sibling" not in s and n not in FLAT and re.search(r'(Instance\.new\(|new\()"ScreenGui"',s): wrong.append(n)
assert not wrong, "нет ZIndexBehavior.Sibling: "+", ".join(wrong)
print("OK: слои окон")
