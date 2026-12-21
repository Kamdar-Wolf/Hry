# Kamdar – addony pro WoW 3.3.5a / LastHavens
21.12.2026 • nové verzované ZIPy; původní KamdarFeralDamage.zip (1.2.2) zůstává beze změny.

## Instalace a návrat
Každý ZIP obsahuje jednu kořenovou složku s .toc a .lua soubory (Interface 30300). Importuj přes správce addonů.
Starou a novou verzi KamdarFeralDamage neinstaluj současně (stejný název složky). Při problému odstraň 1.3.0 a znovu importuj původní ZIP. Staré nastavení zůstává v kořenových proměnných, nové profily PC/Mobil jsou oddělené.

### Kamdar Feral Damage 1.3.0 – /kfd
- Zachovává živý tooltip a naučený rank Rip/Ferocious Bite z předchozí verze; český HUD, aktivní combo point, ikony hry.
- V boji se čte vlastní skutečné efektivní poškození (bez overkill) na aktuálním cíli. Po alespoň 3 zásazích a 2 sekundách: DPS, průměr zásahu a odhad zbývající doby = HP / DPS. Z toho vychází volba Rip/Bite a teoreticky využité ticky Rip.
- Bite: nákup energie, odhad čekání (výchozí 10 energie/s, částečně přizpůsobený pozorovaným přírůstkům), srovnání poškození na energii, AP a krit. Kalibrace Bite z nekritických ne-overkill zásahů v daném boji na daném cíli; zelená není jistota zabití. Čísla ve sloupci jsou tooltipové odhady před mitigací, ne skutečné budoucí zásahy. DPS a kalibrace se resetují s bojem.
- Integrovaný Feral Advisor se znalostí dostupných spellů, vlastních buffů/debuffů a energie; jednoduché priority pro leveling, ne simulační optimizer. Rake, Mangle/Claw, Rip/Bite, Savage Roar, Tiger's Fury, až když jsou naučené a dostupné. Nic automaticky necastí.
- /kfd (nápověda i grafické nastavení), /kfd unlock, lock, center, scale 0.5-2, reset, compact, advisor, stats, pc, mobil, settings.

### Kamdar Combat Monitor 1.0.0 – /kcm
- Skutečné celkové DPS, příchozí poškození, kritické zásahy, počet zaznamenaných útočníků, 5 nejškodlivějších schopností a odhady času podle vlastního pozorovaného DPS/příchozího poškození. Nezapočítává léčení ani DPS spoluhráčů; není aggro metr.
- Vlastní přemístitelný HUD a historie posledních 20 bojů na postavě. /kcm history, detail 1, unlock, lock, toggle, scale 0.5-2, opacity 0.3-1, reset.
- KFD a KCM sdílejí jediný pasivní odběr combat logu, lze používat i samostatně.

### Kamdar Mining Intelligence 1.0.0 – /kmi
- Záznam úspěšného castu Mining s rozpoznaným názvem ložiska a dostupnou pozicí. Mapové značky jsou přibližná pozice hráče při těžbě, nikoli souřadnice objektu. Žádné předvyplněné GatherMate body. Začíná s prázdnou databází, neprohledává skryté objekty serveru. Mapa musí být při záznamu uzavřená, v některých instancích nejsou souřadnice dostupné.
- Těžební level (standardní WotLK), vizuální filtr skillu, počty úspěšných těžeb, poslední těžba, nejbližší vlastní ověřené body v dané mapě, cena rudy a slitku z KAA (pokud nainstalovaný), množství a přibližná hodnota zachycené rudy/h od reloadu. Záznam skutečně vybraného lootu závisí na událostech klienta.
- /kmi route (zavři mapu, poté ji znovu otevři pro číslované body), stats, prices, mineable, toggle, manual, mark <anglický název>, import, export. Ruční/importované body jsou výchozím nastavením skryté a neověřené.
- Nezjišťuje právě aktivní rudu ani respawn. Export/import KMI1 – přenesené body se vždy považují za neověřené, dokud je sám nevytěžíš.

### Kamdar Auction Advisor 1.0.0 – /kaa
- Pasivní záznam aktuálně ručně prohlížených výsledků v AH: buyout za kus, minimum, medián a velikost vzorku, do 30 změněných vzorků na předmět. Celou aukci automaticky neskenuje; zašedlé/označené nejisté srovnání, pokud vzorek malý nebo starší než den.
- Porovnání čistého výnosu ruda vs. slitek (recepty standardní WotLK) a odhad nákup–tavba–prodej dle vzorku cen. Poplatek výchozí 5 % nastavitelný, dodatečné náklady/slitek nastav ručně. Nezapočítává neprodané nabídky bez ručně zadávaných nákladů.
- Kandidáti nabídek pod 80 % posledního mediánu z max. 24 h, minimálně 3 dřívější nabídky. Pouze informace, žádný automatický nákup ani prodej. Ruční historie skutečných čistých výnosů (max. 200 záznamů).
- /kaa ore, bargains, history <název/ID>, sales, fee <procenta>, cost <měď/slitek>, sale <měď> <poznámka>.

## Ověření
Lua syntax všech souborů + lokální automatizovaný mock API (Combat Log 3.3.5a, DPS, krit, kalibrace, historie, aukční medián, potvrzené a ruční těžební body a deduplikace). ZIPy: CRC, přesná složka a shoda zdrojů. Skutečné načtení a kompatibilita s webovým klientem LastHavens nebyly ověřeny; těžební a aukční API mohou v jeho implementaci chybět nebo fungovat odlišně. Doporučený první test: importovat jeden addon, odehrát souboj nebo vytěžit ložisko a zkontrolovat chyby. AggroGuard nezměněn.
