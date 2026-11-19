#!/bin/bash
# FACEIT rozetleri: 2016/2017 Hizmet Madalyaları -> Harita Jetonları geçişi (2026-11-19). VDS'te root ile, Workshop'ta eklenti
# güncellendikten SONRA ve sunucu sahibi yeniden başlatmayı onayladıktan sonra çalıştırılır.
# Önce ycc_hud'a bakar: jeton resimleri ycc_hud paketine girdiyse rozet eklentisi bırakılır (tek eklenti, mm_extra_addons sadece
# ycc_hud). Girmediyse ycc_rozet paketine bakar (iki eklenti devam).
#   bash gecis.sh kontrol  -> sadece paketleri indirip içinde jeton resimleri var mı bakar
#   bash gecis.sh uygula   -> paketi üç sunucuya koyar, YccSkin'i yükler, veritabanı ve site kataloğunu çevirir, sunucuları yeniden başlatır
set -e
HUD=3842072928; ROZET=3840799699
ESKI=(1339 1340 1341 1342 1343 1344 1357 1358 1359 1360)
YENI=(1004 1005 1006 1007 1008 1009 1010 1016 1017 1018)
IN=/tmp/rozetindir

# $1 Workshop numarası: paketi indirir, jeton resimleri tam ve eski madalya yoksa 0 döner
paket_hazir() {
  local P=$IN/steamapps/workshop/content/730/$1
  sudo -u cs2 /home/cs2/steamcmd/steamcmd.sh +force_install_dir "$IN" +login anonymous +workshop_download_item 730 $1 validate +quit | grep -oE "Success.*bytes\)|ERROR.*"
  local LISTE J M; LISTE=$(python3 -I /tmp/vpkls.py $P/${1}_dir.vpk)
  J=$(echo "$LISTE" | grep -c "status_icons/maptoken_.*_png.vtex_c" || true)
  M=$(echo "$LISTE" | grep -c "status_icons/service_medal_" || true)
  echo "$1: pakette jeton resmi $J (20 olmalı), eski madalya resmi $M (0 olmalı)"
  [ "$J" = 20 ] && [ "$M" = 0 ]
}
rm -rf "$IN"; mkdir -p "$IN"; chown cs2:cs2 "$IN"
if paket_hazir $HUD; then KAYNAK=$HUD; echo "TEK EKLENTİ: resimler ycc_hud'da, rozet eklentisi bırakılacak"
elif paket_hazir $ROZET; then KAYNAK=$ROZET; echo "İKİ EKLENTİ: resimler ycc_rozet'te"
else echo "PAKET HAZIR DEĞİL: Workshop güncellemesi henüz inmedi ya da resimler pakete girmedi. Hiçbir şey değiştirilmedi."; exit 1; fi
[ "${1:-}" = uygula ] || { echo "Kontrol tamam. Uygulamak için: bash gecis.sh uygula"; exit 0; }

P=$IN/steamapps/workshop/content/730/$KAYNAK
systemctl stop cs2 cs2-ffa cs2-awp
for d in /home/cs2/cs2 /home/cs2/ffa/oyun /home/cs2/awp/oyun; do
  H=$d/game/bin/linuxsteamrt64/steamapps/workshop/content/730/$KAYNAK
  mkdir -p $H; install -o cs2 -g cs2 -m 755 $P/${KAYNAK}_000.vpk $P/${KAYNAK}_dir.vpk $H/
done
if [ "$KAYNAK" = "$HUD" ]; then   # rozet eklentisi artık indirilmez (AWP ana sunucunun dosyasını kullanır)
  for f in /home/cs2/cs2/game/csgo/cfg/multiaddonmanager/multiaddonmanager.cfg /home/cs2/ffa/oyun/game/csgo/cfg/multiaddonmanager/multiaddonmanager.cfg; do
    cp -p $f $f.yedek-20261119jeton; sed -i 's/mm_extra_addons\(\s*\)"3840799699,3842072928"/mm_extra_addons\1"3842072928"/' $f; grep -H "^mm_extra_addons " $f | cut -c1-90
  done
  sync; echo 2 > /proc/sys/vm/drop_caches
fi
# YccSkin (FaceitRozetleri varsayılanı yeni numaralar)
S=/home/cs2/cs2/game/csgo/addons/counterstrikesharp/plugins/YccSkin
cp -p $S/YccSkin.dll $S/YccSkin.dll.yedek-20261119jeton
install -o cs2 -g cs2 -m 600 /tmp/YccSkin.dll $S/YccSkin.dll
# Veritabanı: FACEIT rozeti takılı herkes yeni numaraya (FACEIT rozetleri elle seçilemediği için bu numaraların hepsi FACEIT)
CASE=""; for i in ${!ESKI[@]}; do CASE="$CASE WHEN ${ESKI[$i]} THEN ${YENI[$i]}"; done
mysqldump cs2 wp_player_pins > /root/wp_player_pins.yedek-20261119jeton.sql
mysql cs2 -e "UPDATE wp_player_pins SET id = CASE id $CASE END WHERE id IN ($(IFS=,; echo "${ESKI[*]}")); SELECT ROW_COUNT() AS degisen"
# Site: katalog ve rozet resimleri
K=/var/www/yccteam/skin; cp -p $K/katalog.json $K/katalog.json.yedek-20261119jeton
for i in ${!ESKI[@]}; do [ -f $K/resim/rozet/${ESKI[$i]}.png ] && cp -p $K/resim/rozet/${ESKI[$i]}.png $K/resim/rozet/${YENI[$i]}.png; done
python3 - $K/katalog.json "${ESKI[*]}" "${YENI[*]}" <<'PY'
import json, sys
p, eski, yeni = sys.argv[1], list(map(int, sys.argv[2].split())), list(map(int, sys.argv[3].split()))
es = dict(zip(eski, yeni)); k = json.load(open(p, encoding="utf-8"))
yeniler = {x["defindex"]: x for x in k["rozetler"] if x["defindex"] in es}
k["rozetler"] = [x for x in k["rozetler"] if x["defindex"] not in es.values()]   # varsa gerçek jeton kayıtları çıkar
for x in k["rozetler"]:
    if x["defindex"] in es: x["defindex"] = es[x["defindex"]]
json.dump(k, open(p, "w", encoding="utf-8"), ensure_ascii=False, separators=(",", ":"))
print("katalog: FACEIT kaydı", sum(1 for x in k["rozetler"] if x["isim"].startswith("FACEIT")))
PY
systemctl restart yccsite-api 2>/dev/null || true
systemctl start cs2 cs2-ffa cs2-awp
echo "GECIS TAMAM"
