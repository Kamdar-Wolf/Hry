# Hry – Kamdar Wolf

[LDOE](https://kamdar-wolf.github.io/Hry/ldoe.html)

## World of Warcraft – LastHavens (3.3.5a)

České addony pro webový klient LastHavens. Každý ZIP se instaluje samostatně přes správce addonů. V seznamu addonů ve hře je u každého uveden jeho hlavní příkaz.

**Hlavní příkaz bez dalších parametrů vždy vypíše českou nápovědu do herního chatu.** Totéž platí pro příkaz s dodatkem `help`. Grafická okna se otevírají samostatnými příkazy. Například `/kfd` zobrazí nápovědu, `/kfd settings` otevře nastavení.

### Přehled a stažení

| Addon | Aktuální verze | Co dělá | Hlavní příkaz |
|---|---|---|---|
| Kamdar Feral Damage + Feral Advisor | [1.3.1 ZIP](KamdarFeralDamage-1.3.1.zip) | HUD poškození Rip a Ferocious Bite a doporučení další schopnosti podle souboje | `/kfd` |
| Kamdar Combat Monitor | [1.0.1 ZIP](KamdarCombatMonitor-1.0.1.zip) | Skutečné poškození, DPS, přijaté poškození, historie bojů | `/kcm` |
| Kamdar Mining Intelligence | [1.0.1 ZIP](KamdarMiningIntelligence-1.0.1.zip) | Vlastní mapa vytěžených ložisek, trasy, statistiky a ceny | `/kmi` |
| Kamdar Auction Advisor | [1.0.1 ZIP](KamdarAuctionAdvisor-1.0.1.zip) | Sledování cen aukce, porovnání rudy a slitků, výnosy | `/kaa` |
| LastHavens Addon Manager – Android | [0.3.6 – userscript](Lasthavens-Addon-Manager.user.js) | Import vlastních ZIP addonů do webového klienta | **Žádný herní příkaz**; nabídka správce userscriptů „Otevřít správce addonů“ |

### Kamdar Feral Damage + Feral Advisor

Zobrazuje průhledný HUD s ikonami Rip a Ferocious Bite, očekávaným poškozením pro 1–5 combo pointů a zvýrazněním aktuálního počtu bodů. Výpočet vychází z nejvyššího naučeného ranku a aktuálního tooltipu schopnosti ve hře. Bojový rádce využívá skutečné efektivní DPS na aktuálním cíli, průměr zásahu, odhad zbývající délky souboje, energii a dostupné naučené schopnosti. HUD lze přemístit, uzamknout a nastavit samostatně pro PC/mobil. Doporučení je pouze informativní, nic automaticky necastí.

| Příkaz | Funkce |
|---|---|
| `/kfd` nebo `/kfd help` | Zobrazí nápovědu v chatu. |
| `/kfd settings` | Otevře nebo zavře grafické nastavení. |
| `/kfd unlock` | Odemkne HUD pro přesunutí, také mimo boj. |
| `/kfd lock` | Uzamkne HUD a uloží polohu. |
| `/kfd center` | Přesune HUD do středu obrazovky. |
| `/kfd scale 1.2` | Nastaví velikost HUD (0.5–2). |
| `/kfd smaller` | Zmenší HUD o 0.1. |
| `/kfd larger` | Zvětší HUD o 0.1. |
| `/kfd fade` | Zvýší průhlednost. |
| `/kfd solid` | Sníží průhlednost. |
| `/kfd compact` | Zapne/vypne kompaktní zobrazení. |
| `/kfd advisor` | Zapne/vypne bojového rádce. |
| `/kfd stats` | Rozpis skutečných zásahů proti aktuálnímu cíli. |
| `/kfd pc` | Přepne na profil PC. |
| `/kfd mobil` | Přepne na profil mobilu. |
| `/kfd reset` | Obnoví výchozí nastavení aktuálního profilu. |

### Kamdar Combat Monitor

Zobrazuje skutečné vlastní DPS a celkové poškození, přijaté poškození, kritické zásahy, počet zaznamenaných útočníků a nejškodlivější schopnosti. Odhaduje dobu do porážky cíle a dobu vlastního přežití při současném příjmu poškození (bez léčení). Uchovává až 20 posledních bojů postavy. Nejde o aggro metr.

| Příkaz | Funkce |
|---|---|
| `/kcm` nebo `/kcm help` | Zobrazí nápovědu v chatu. |
| `/kcm unlock` | Odemkne HUD pro přesunutí, také mimo boj. |
| `/kcm lock` | Uzamkne HUD a uloží polohu. |
| `/kcm toggle` | Zobrazí/skryje HUD; záznam bojů dál běží. |
| `/kcm scale 1.2` | Nastaví velikost (0.5–2). |
| `/kcm opacity 0.7` | Nastaví krytí (0.3–1, 1 = plné krytí). |
| `/kcm reset` | Obnoví výchozí polohu, velikost, krytí a viditelnost. |
| `/kcm history` | Vypíše historii posledních až 20 bojů. |
| `/kcm detail 1` | Rozpis schopností uloženého boje, číslo dle historie. |

### Kamdar Mining Intelligence

Vytváří databázi z vlastních úspěšných těžeb, zobrazuje typ ložiska, požadovaný skill, počet těžeb, poslední těžbu a přibližnou polohu hráče na mapě. Navrhuje trasu po ověřených bodech, nabízí statistiku těžby za hodinu a pokud je instalovaný Auction Advisor, zobrazuje jeho ceny rudy a slitků. Začíná s prázdnou databází. Nezjišťuje skryté objekty serveru, aktuálně aktivní ložiska ani přesné časy jejich obnovy. Pro záznam je potřeba zavřená mapa a dostupné souřadnice.

| Příkaz | Funkce |
|---|---|
| `/kmi` nebo `/kmi help` | Zobrazí nápovědu v chatu. |
| `/kmi stats` | Počet bodů, zachycená ruda a odhad hodnoty těžby za hodinu od načtení. |
| `/kmi route` | Trasa k nejbližším ověřeným bodům; spusť se zavřenou mapou a potom ji otevři. |
| `/kmi prices` | Požadovaný skill a dostupné ceny rudy/slitku z Auction Advisor. |
| `/kmi toggle` | Zobrazí/skryje značky na mapě. |
| `/kmi mineable` | Zapne/vypne filtr podle těžební dovednosti. |
| `/kmi manual` | Zobrazí/skryje ruční a importované neověřené body. |
| `/kmi mark Copper Vein` | Ruční neověřený bod; použij anglický název ložiska, mapa zavřená. |
| `/kmi export` | Otevře textový export bodů. |
| `/kmi import` | Otevře okno pro vložení exportu; přenesené body jsou neověřené. |

### Kamdar Auction Advisor

Pasivně eviduje výsledky, které skutečně ručně otevřeš v aukci: cenu za kus, minimum, medián, velikost a stáří vzorku, do 30 změněných vzorků na předmět. Porovná výhodnost prodeje rudy nebo zpracovaného slitku s nastaveným aukčním poplatkem a náklady, upozorní na pozorované nabídky pod 80 % posledního mediánu. Eviduje ručně zadané čisté prodejní výnosy. Automaticky neprohledává celou aukci, nic nekupuje ani neprodává. Malé a zastaralé vzorky omezují spolehlivost.

| Příkaz | Funkce |
|---|---|
| `/kaa` nebo `/kaa help` | Zobrazí nápovědu v chatu. |
| `/kaa ore` | Otevře porovnání rudy a slitků a odhad zisku. |
| `/kaa bargains` | Zachycené nabídky pod 80 % předchozího mediánu. |
| `/kaa history Copper Ore` | Historie pozorovaných cen; anglický název nebo ID předmětu. |
| `/kaa sales` | Historie ručně zaznamenaných čistých výnosů. |
| `/kaa fee 5` | Nastaví aukční poplatek v procentech (0–100, výchozí 5). |
| `/kaa cost 100` | Dodatečný náklad na slitek v mědi (100 mědi = 1 stříbro). |
| `/kaa sale 10000 Copper Ore` | Záznam čistého výnosu v mědi (10000 = 1 zlato) a poznámky. |
| `/kaa close` | Zavře okno addonu. |

### Instalace, kompatibilita a starší verze

- ZIP importuj přes LastHavens Addon Manager. Nikdy neinstaluj současně dvě verze stejného addonu; používají stejný název kořenové složky.
- Čeština v rozhraní addonů; názvy herních schopností, rud a položek se řídí klientem (některé databázové názvy jsou anglické).
- Build pro Interface 30300; ověřena syntaxe Lua, simulované standardní herní API, kompletní nápovědy v chatu a integrita ZIPů. Funkčnost přímo v LastHavens zatím **neověřena**.
- Poslední změna: kompletní česká nápověda pro hlavní příkazy a všechny podřízené příkazy, oddělení nápovědy od nastavovacích oken. Funkce výpočtů nebyly změněny.

| Addon | Starší verze pro návrat |
|---|---|
| Feral Damage | [1.3.0](KamdarFeralDamage-1.3.0.zip), [1.2.2](KamdarFeralDamage-1.2.2.zip) |
| Combat Monitor | [1.0.0](KamdarCombatMonitor-1.0.0.zip) |
| Mining Intelligence | [1.0.0](KamdarMiningIntelligence-1.0.0.zip) |
| Auction Advisor | [1.0.0](KamdarAuctionAdvisor-1.0.0.zip) |

[Technická dokumentace původních verzí](KamdarAddons/2026-12-21/README.md) · [Zdrojové kódy a testy aktuálního vydání](KamdarAddons/2026-12-21-help/)
