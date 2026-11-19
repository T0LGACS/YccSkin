# FACEIT harita jetonu resimlerini ycc_hud eklentisine koyar, ycc_hud'daki eski madalya dosyalarını çıkarır (2026-11-19).
# Amaç tek eklenti: paketleyici jeton resimlerini ycc_hud'a koyarsa rozet eklentisi (3840799699) bırakılır.
# Sadece ycc_hud/ycc_rozet eklenti klasörlerine dokunur; çıkarılan dosyalar eski-madalya-20261119/ycc_hud altına taşınır.
# Kullanım: python huda_tasi.py   (sonra resourcecompiler ile ycc_hud'daki maptoken_*.vtex ve .vmat derlenir)
import glob, os, shutil

CS2 = "C:/Program Files (x86)/Steam/steamapps/common/Counter-Strike Global Offensive"
ROZET = f"{CS2}/content/csgo_addons/ycc_rozet"
HUD_ICERIK, HUD_OYUN = f"{CS2}/content/csgo_addons/ycc_hud", f"{CS2}/game/csgo_addons/ycc_hud"
YEDEK = os.path.join(os.path.dirname(os.path.abspath(__file__)), "eski-madalya-20261119", "ycc_hud")
RESIM, MALZEME = "panorama/images/econ/status_icons", "materials/ycc_rozet"

tasinan = 0
for kok, ad in ((HUD_ICERIK, "icerik"), (HUD_OYUN, "oyun")):
    for klasor in (RESIM, MALZEME):
        for yol in glob.glob(f"{kok}/{klasor}/service_medal_*"):
            hedef = os.path.join(YEDEK, ad, klasor, os.path.basename(yol))
            os.makedirs(os.path.dirname(hedef), exist_ok=True); shutil.move(yol, hedef); tasinan += 1
kopya = 0
for klasor, kalip in ((RESIM, "maptoken_*"), (MALZEME, "maptoken_*.vmat")):
    os.makedirs(f"{HUD_ICERIK}/{klasor}", exist_ok=True)
    for yol in glob.glob(f"{ROZET}/{klasor}/{kalip}"):
        shutil.copyfile(yol, f"{HUD_ICERIK}/{klasor}/{os.path.basename(yol)}"); kopya += 1
print(f"ycc_hud: {tasinan} eski madalya dosyası çıkarıldı, {kopya} jeton dosyası kopyalandı")
