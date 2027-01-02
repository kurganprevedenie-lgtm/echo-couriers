"""Стенд: запускает всю игру без Studio. Из папки проекта:
  python3 tests/stand/run.py drive             бот проезжает все карты и переходит на следующую
  python3 tests/stand/run.py drive mine aul    только эти карты
  python3 tests/stand/run.py boss              сразу битва с боссом каждой карты: проиграть, повторить, победить
  python3 tests/stand/run.py guest             трещина перед боссом и босс-друг на каждой карте
  python3 tests/stand/run.py people            жители гуляют, получатель выходит навстречу, вечереет
  python3 tests/stand/run.py weather           погода по ходу смены, зонтики и радуга
  python3 tests/stand/run.py wet               лужи, колея, сугробы, мотыльки, фары у эхо
  python3 tests/stand/run.py party             украшенные дома, большое событие, занятия жителей
  python3 tests/stand/run.py car               все машины и водитель: снег, удар, радость
  python3 tests/stand/run.py far               что видно за краем карты
  python3 tests/stand/run.py water             рыбы, волны, круги, уточки, лава, трещины на льду
  python3 tests/stand/run.py ocean             рельеф за краем, волны, частицы в воздухе
  python3 tests/stand/run.py nature            деревья, трава и звери из сеток: нет копий, прежнее возвращается
  python3 tests/stand/run.py surface           материалы деталей, износ земли, мелочи у стен, тени
  python3 tests/stand/run.py echo              флажки, поклон, обводка и рябь у эхо
  python3 tests/stand/run.py door              крыльцо, сосед в окне, ящик, питомец, радость
  python3 tests/stand/run.py cell              кружок, полёт секунд, бусты и помехи
  python3 tests/stand/run.py scene             сцена после доставки со всеми персонажами
  python3 tests/stand/run.py travel            переезд с карты на следующую
  python3 tests/stand/run.py decor             мелочи пола и стен, окошки с жильцами
  python3 tests/stand/run.py wild              звери и птицы: живут, пугаются, далёкие убраны
  python3 tests/stand/run.py traffic           транспорт за краем карты ездит по расписанию
  python3 tests/stand/run.py pets              все питомцы у машины: дождь, снег, стоянка, вечер
  python3 tests/stand/run.py chests            комнаты сундуков: ожидание, выход питомцев, закрытие
  python3 tests/stand/run.py garage            гараж курьера: новичок и полная коллекция
  python3 tests/stand/run.py menu              меню: созвездие, прохожие, витрина, карточки, облака на старте
  python3 tests/stand/run.py holiday           праздники и сезоны: мелочи карты и шапки жителей
  python3 tests/stand/run.py chase             «Облава»: тревога, болельщики, рывок, поимка, салют
  python3 tests/stand/run.py race              гонка: ворота, трибуны, обгон, лента, пьедестал
  python3 tests/stand/run.py parade            парад и фото: дорожка, оркестр, шары, рамки, задник
  python3 tests/stand/run.py parcel            посылки, открытки, стрелка и чек
  python3 tests/stand/run.py power             машина прокачивается за смену: прилёт деталей, огонь, крылья, золото
  python3 tests/stand/run.py giants            гиганты после доставки: прыжок над машиной, хвост, брызги
  python3 tests/stand/run.py road              живая дорога: плитки за машиной, предметы по бокам, удар, меню
  python3 tests/stand/run.py comics            комиксы: слова при ударе, рывке и трюке, взрыв
  python3 tests/stand/run.py last              последняя поездка: пятна, прожекторы, шары, подарки
  python3 tests/stand/run.py eyes              дома с глазами: следят, пугаются, радуются, засыпают
  python3 tests/stand/run.py dash              рывок: трюки машины, волна, огонь, копии, стая зверей
  python3 tests/stand/run.py monuments         золотые памятники на месте доставок
  python3 tests/stand/run.py glow              волна света по кристаллам и окнам после доставки
  python3 tests/stand/run.py lamps             фонарики у дорог: вечер, эхо, точка, волна, удар
  python3 tests/stand/run.py wind              вертушки, флажки и порывы ветра
  python3 tests/stand/run.py shade             тени облаков и гости с неба
  python3 tests/stand/run.py heaps             кучки у обочин и кто в них прячется
  python3 tests/stand/run.py streak            значки вокруг машины за езду без ударов
  python3 tests/stand/run.py guards            регулировщики на перекрёстках
  python3 tests/stand/run.py start             стартовые ворота каждой поездки
  python3 tests/stand/run.py leak              не копятся ли детали и память при смене карт
  python3 tests/stand/run.py inspect           висящие предметы, мигающие плоскости, видно ли эхо
  python3 tests/stand/run.py weight            сколько у карт деталей и теней
Нужен luau (или путь к нему в переменной LUAU). Картинку, звук и настоящую скорость стенд не проверяет: Play в Studio всё равно нужен.
"""
import os, re, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
LUAU = os.environ.get("LUAU", "luau")
LIMIT = 280  # секунд на карту

def ids():
    level = open("src/shared/Level.luau", encoding="utf-8").read()
    return re.findall(r'"(\w+)"', re.search(r"ids = \{([^}]*)\}", level).group(1))

def run(what, name, folder):
    read = lambda f: open(os.path.join(HERE, f), encoding="utf-8").read()
    boot = read("boot.luau")
    cut = boot.index("local pn=mk(")
    models = subprocess.run([sys.executable, os.path.join(HERE, "models.py"), "."], capture_output=True, text=True, check=True).stdout
    if what in ("drive", "boss"):
        models += "\n" + read("bossbot.luau")
    driver, out = os.path.join(folder, name + "_in.luau"), os.path.join(folder, name + ".luau")
    ru = 'do local l=R.service("LocalizationService") l.__p.RobloxLocaleId="ru-ru" l.__p.SystemLocaleId="ru-ru" end\n'
    open(driver, "w", encoding="utf-8").write(ru + boot[:cut] + models + boot[cut:] + "\n" + read(what + ".luau"))
    subprocess.run([sys.executable, os.path.join(HERE, "build.py"), ".", driver, out], check=True)
    code = open(out, encoding="utf-8").read()
    # Меню пропускаем, батареи хватает на всю смену: бот ездит не так ловко, как человек.
    menu = "wantsRace, level, twist = started.Event:Wait()"
    assert menu in code, "в UiMenu поменялся выбор карты: поправь tests/stand/run.py"
    wait = "do local got started.Event:Connect(function(...) got = got or table.pack(...) end) while not got do task.wait() end wantsRace, level, twist = got[1], got[2], got[3] end"
    code = code.replace(menu, wait if what == "menu" else "wantsRace, level, twist = false, R.pick, nil")
    code = re.sub(r"^return Level$", "Level.batteryOf=function() return 900 end Level.battery=900 return Level", code, flags=re.M)
    code = code.replace("Battery = 30,", "Battery = 900,", 1)
    open(out, "w", encoding="utf-8").write('PICK="%s" ' % name + code)
    try:
        r = subprocess.run([LUAU, "-O1", out], capture_output=True, text=True, timeout=LIMIT)
        return name, r.stdout + r.stderr
    except subprocess.TimeoutExpired as e:
        return name, (e.stdout or b"").decode() + "\nне успел за %d секунд" % LIMIT

def main():
    what = sys.argv[1] if len(sys.argv) > 1 else "drive"
    assert what in ("drive", "weight", "boss", "guest", "people", "weather", "wet", "party", "car", "far", "water", "echo", "door", "cell", "scene", "travel", "decor", "wild", "traffic", "pets", "chests", "garage", "menu", "holiday", "chase", "race", "parade", "parcel", "lamps", "wind", "shade", "heaps", "streak", "guards", "start", "glow", "power", "giants", "road", "comics", "last", "eyes", "dash", "monuments", "ocean", "surface", "nature", "leak", "inspect"), __doc__
    names, bad = sys.argv[2:] or (["dock"] if what == "chase" else ids()), 0
    with tempfile.TemporaryDirectory() as folder, ThreadPoolExecutor(int(os.environ.get("STAND_JOBS") or min(5, os.cpu_count() or 2))) as pool:
        for name, text in pool.map(lambda n: run(what, n, folder), names):
            broken = re.findall(r"^(?:HANG|BOOT\t\S+\tERR).*", text, re.M)
            if what == "menu":  # игра ждёт, пока выберут карту: так и надо
                broken = [b for b in broken if not re.match(r"HANG\t(Main|.*EchoCouriersWorld)", b)]
            if what != "drive":
                line = re.search(r"^%s DONE.*" % what.upper(), text, re.M)
                ok, note = bool(line) and not broken, line.group(0)[len(what) + 6:] if line else ""
            else:
                done, now = re.search(r"^DONE\t(\d+)", text, re.M), re.search(r"^LEVEL NOW\t(\w+)", text, re.M)
                ok = bool(done and now and now.group(1) != name) and not broken
                note = "поездок %s, потом %s" % (done.group(1) if done else "?", now.group(1) if now else "ошибка")
            print(name, "OK" if ok else "ОШИБКА", note, flush=True)
            if not ok:
                bad += 1
                trace = re.search(r"^.*\n?stacktrace:(?:\n.*){0,3}", text, re.M)
                print("\n".join(broken[:3]) or (trace.group(0) if trace else text[-400:]))
    sys.exit(1 if bad else 0)

main()
