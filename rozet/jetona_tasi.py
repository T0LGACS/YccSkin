# FACEIT rozetlerini 2016/2017 Hizmet Madalyalarından Harita Jetonlarına taşır (2026-11-19, sunucu sahibi onayladı).
# Sebep: oyun eklentiyi sunucudan çıkınca bırakmıyor; madalyası olan oyuncular ana menüde kendi madalyasını FACEIT resmiyle
# görüyordu. Harita jetonları sadece operasyon haritası yapanlara verildi, neredeyse kimsede yok.
# Sadece ycc_rozet eklenti klasörlerine dokunur; eski madalya dosyaları silinmez, eski-madalya-20261119/ klasörüne taşınır.
# Kullanım: python jetona_tasi.py   (sonra resourcecompiler ile derlenir)
import os, shutil

CS2 = "C:/Program Files (x86)/Steam/steamapps/common/Counter-Strike Global Offensive"
ICERIK = f"{CS2}/content/csgo_addons/ycc_rozet"
OYUN = f"{CS2}/game/csgo_addons/ycc_rozet"
YEDEK = os.path.join(os.path.dirname(os.path.abspath(__file__)), "eski-madalya-20261119")

# FACEIT seviye 1..10 -> eski madalya -> yeni harita jetonu (defindex YccSkin ayarında)
ESLEME = [
    ("service_medal_2016_lvl1", "maptoken_museum", 1004), ("service_medal_2016_lvl2", "maptoken_downtown", 1005),
    ("service_medal_2016_lvl3", "maptoken_thunder", 1006), ("service_medal_2016_lvl4", "maptoken_favela", 1007),
    ("service_medal_2016_lvl5", "maptoken_motel", 1008), ("service_medal_2016_lvl6", "maptoken_seaside", 1009),
    ("service_medal_2017_lvl1", "maptoken_library", 1010), ("service_medal_2017_lvl2", "maptoken_agency", 1016),
    ("service_medal_2017_lvl3", "maptoken_ali", 1017), ("service_medal_2017_lvl4", "maptoken_cache", 1018),
]
RESIM = "panorama/images/econ/status_icons"
MALZEME = "materials/ycc_rozet"

def tasi(yol, kok):
    if not os.path.exists(yol): return
    hedef = os.path.join(YEDEK, os.path.relpath(yol, kok if kok == ICERIK else os.path.dirname(kok)))
    os.makedirs(os.path.dirname(hedef), exist_ok=True)
    shutil.move(yol, hedef)

for eski, yeni, _ in ESLEME:
    for ek in ("", "_small"):
        # kaynak resim + doku tanımı + malzeme (yeni adla, içindeki yollar da yeni adla)
        shutil.copyfile(f"{ICERIK}/{RESIM}/{eski}{ek}.png", f"{ICERIK}/{RESIM}/{yeni}{ek}.png")
        for klasor, dosya in ((RESIM, f"{{}}{ek}_png.vtex"), (MALZEME, f"{{}}{ek}_png.vmat")):
            t = open(f"{ICERIK}/{klasor}/{dosya.format(eski)}", encoding="utf-8").read().replace(eski, yeni)
            open(f"{ICERIK}/{klasor}/{dosya.format(yeni)}", "w", encoding="utf-8", newline="\n").write(t)
        # eskiler eklentiden çıkar (madalyalar oyunun kendi resmine döner)
        for yol in (f"{ICERIK}/{RESIM}/{eski}{ek}.png", f"{ICERIK}/{RESIM}/{eski}{ek}_png.vtex", f"{ICERIK}/{MALZEME}/{eski}{ek}_png.vmat"):
            tasi(yol, ICERIK)
        for yol in (f"{OYUN}/{RESIM}/{eski}{ek}_png.vtex_c", f"{OYUN}/{MALZEME}/{eski}{ek}_png.vmat_c"):
            tasi(yol, OYUN)
print("tamam:", ", ".join(f"{e[1]}({e[2]})" for e in ESLEME))
print("FaceitRozetleri:", [e[2] for e in ESLEME])
