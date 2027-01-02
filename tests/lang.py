"""Проверка перевода: у каждой русской надписи из src есть английская в LangEn.luau. Запуск: python3 tests/lang.py"""
import os,re,sys

# Это видят только разработчики, или это не надпись.
SKIP={"ВЫВЕСКА","СТАРТ","ЭХО","нет такой карты: ","у железной дороги нет путей","нет модели питомца: ","нет модели машины: ","в модели нет деталей","Персонаж {} не загрузился: {}","SoundFx: нет звука ",
      "Персонаж {}: такого имени нет, список в Characters/README.md","товар записан дважды: ","Покупка не выдана: ","Сбой у одного игрока: ","%.1f с"}
# Имена деталей деревни: по ним находят прежние фигурки.
PARTS={"Голова курицы","Гребень","Клюв","Корова","Корова — туловище","Курица","Лапка","Береста","Хвойная"}
# Склонения подставляются к числу: в словаре «{} авария».
COUNTED={"посылка","посылки","посылок","авария","аварии","аварий","трюк","трюка","трюков"}
def scan(path):
    s=open(path).read(); i=0; n=len(s); out=[]
    def template(i):  # после `
        buf=""
        while s[i]!="`":
            if s[i]=="\\": buf+="\n" if s[i+1]=="n" else s[i+1]; i+=2
            elif s[i]=="{":
                d=1; j=i+1; 
                while d:
                    c=s[j]
                    if c in "\"'":
                        k=j+1
                        while s[k]!=c: k+=2 if s[k]=="\\" else 1
                        out.append(s[j+1:k]); j=k+1; continue
                    if c=="`": j=template(j+1)+1; continue
                    d+=(c=="{")-(c=="}"); j+=1
                buf+="{}"; i=j
            else: buf+=s[i]; i+=1
        out.append(buf); return i
    while i<n:
        c=s[i]
        if s.startswith("--[[",i): i=s.find("]]",i)+2
        elif s.startswith("--",i):
            i=s.find("\n",i); i=n if i<0 else i
        elif c in "\"'":
            j=i+1; b=""
            while s[j]!=c:
                if s[j]=="\\": b+="\n" if s[j+1]=="n" else s[j+1]; j+=2
                else: b+=s[j]; j+=1
            out.append(b); i=j+1
        elif c=="`": i=template(i+1)+1
        else: i+=1
    return [o for o in out if re.search("[А-Яа-яЁё]",o)]

def main():
    en=open("src/shared/LangEn.luau").read()
    keys=set(); values={}
    for m in re.finditer(r'\["((?:[^"\\]|\\.)*)"\] = "((?:[^"\\]|\\.)*)"',en):
        k,v=(x.replace("\\n","\n") for x in m.groups()); assert k not in keys,"перевод записан дважды: "+k; keys.add(k); values[k]=v
    missing=[]
    for d,_,fs in os.walk("src"):
        if d=="src/first": continue # заставка держит оба языка у себя
        for f in sorted(fs):
            if not f.endswith(".luau") or f.startswith("Lang"): continue
            for o in scan(os.path.join(d,f)):
                # В деревне русские имена деталей, надписи там только ЗАГЛАВНЫМИ.
                if f.startswith("Village") and o!=o.upper(): continue
                if f in ("CloakView.client.luau","Grove.luau") and o in PARTS: continue
                if o in SKIP or o in COUNTED or f=="Pets.server.luau" and o in ("Знак",): continue
                s=o.strip("\n")
                if not ({o,s,s.strip(),s.strip(" ,·")}&keys): missing.append(f+": "+o)
    for k,v in values.items():
        assert k.count("{}")==v.count("{}"),"разное число подстановок: "+k
        assert not re.search("[А-Яа-яЁё]",v),"в переводе русские буквы: "+v
    if missing: print("\n".join(sorted(set(missing)))); sys.exit("Нет перевода: %d"%len(set(missing)))
    print("OK: переведено строк: %d"%len(keys))
main()
