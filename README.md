# Hry – Kamdar Wolf

[LDOE](https://kamdar-wolf.github.io/Hry/ldoe.html)

## World of Warcraft – LastHavens (3.3.5a)

České addony pro webový klient LastHavens. Každý ZIP se instaluje samostatně přes správce addonů. V seznamu addonů ve hře je u každého uveden jeho hlavní příkaz.

**Hlavní příkaz bez dalších parametrů vždy vypíše českou nápovědu do herního chatu.** Totéž platí pro příkaz s dodatkem `help`. Grafická okna se otevírají samostatnými příkazy. Například `/kfd` zobrazí nápovědu, `/kfd settings` otevře nastavení.

### Přehled a stažení

| Addon | Aktuální verze | Co dělá | Hlavní příkaz |
|---|---|---|---|
| Kamdar Feral Damage | [1.4.0 ZIP](KamdarFeralDamage-1.4.0.zip) | Samostatný HUD poškození Rip a Ferocious Bite, bez rádce | `/kfd` |
| Kamdar Feral Advisor | [1.0.0 ZIP](KamdarFeralAdvisor-1.0.0.zip) | Grafická ikona doporučeného spellu, stav čekání a pevná klikací tlačítka | `/kfa` |
| Kamdar Combat Monitor | [1.1.0 ZIP](KamdarCombatMonitor-1.1.0.zip) | Graf DPS, HP, podíly schopností a grafická historie bojů | `/kcm` |
| Kamdar Mining Intelligence | [1.0.1 ZIP](KamdarMiningIntelligence-1.0.1.zip) | Vlastní mapa vytěžených ložisek, trasy, statistiky a ceny | `/kmi` |
| Kamdar Auction Advisor | [1.0.1 ZIP](KamdarAuctionAdvisor-1.0.1.zip) | Sledování cen aukce, porovnání rudy a slitků, výnosy | `/kaa` |
| LastHavens Addon Manager – Android | [0.3.6 – userscript](Lasthavens-Addon-Manager.user.js) | Import vlastních ZIP addonů do webového klienta | **Žádný herní příkaz**; nabídka správce userscriptů „Otevřít správce addonů“ |

### Kamdar Feral Damage

Zobrazuje průhledný HUD s ikonami Rip a Ferocious Bite, očekávaným poškozením pro 1–5 combo pointů a zvýrazněním aktuálního počtu bodů. Výpočet vychází z nejvyššího naučeného ranku a aktuálního tooltipu schopnosti ve hře. HUD lze přemístit, uzamknout a nastavit samostatně pro PC/mobil. Výchozí zobrazení je opět čistě dvojice sloupců s energií; detailní DPS, průměr zásahu, odhad zbývající doby boje, DMG/energie, AP a kritické zásahy lze zobrazit příkazem `/kfd details`. Bojový rádce je samostatný addon a KFD jej nepotřebuje.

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
| `/kfd details` | Zapne/vypne detailní údaje. |
| `/kfd advisor` | Informace o novém samostatném addonu `/kfa`. |
| `/kfd stats` | Rozpis skutečných zásahů proti aktuálnímu cíli. |
| `/kfd pc` | Přepne na profil PC. |
| `/kfd mobil` | Přepne na profil mobilu. |
| `/kfd reset` | Obnoví výchozí nastavení aktuálního profilu. |

### Kamdar Feral Advisor

Samostatný grafický HUD s jednou velkou ikonou doporučeného spellu, zeleným zvýrazněním připravené schopnosti, červeným stavem ČEKEJ, ukazatelem energie a pěti combo pointy. Doporučení zohledňuje naučené spelly, energii, cooldown, dosah, buffy/debuffy, zbývající HP a skutečné vlastní DPS v daném boji. Není nutné mít Feral Damage.

**Omezení 3.3.5a:** během boje nelze dynamicky měnit bezpečný cast button na základě DPS, HP, energie nebo combo pointů. Proto velká ikona nemůže sesílat doporučený spell. Volitelná samostatná řada obsahuje pevná tlačítka pro ručně zvolený spell (Claw, Mangle, Rake, Rip, Ferocious Bite, Savage Roar, Tiger's Fury, Shred). Zvýrazní se doporučené tlačítko; jednotlivé spelly se přiřadí pouze mimo boj. Můžeš také použít své běžné klávesy ve spell baru nebo vytvořit jednotlivá pevná makra přes `/kfa macros`. Shred je dostupný pro ruční použití, rádce nemůže spolehlivě ověřit pozici za cílem. Při ČEKEJ žádné kouzlo nesesílá automaticky; stav ale neblokuje ruční stisk jiných spellů. Ověření v LastHavens je nutné.

| Příkaz | Funkce |
|---|---|
| `/kfa` nebo `/kfa help` | Česká nápověda v chatu. |
| `/kfa unlock` | Odemkne ikonu pro přesun. |
| `/kfa lock` | Uzamkne a uloží ikonu. |
| `/kfa center` | Vrátí ikonu do výchozí polohy. |
| `/kfa toggle` | Zobrazí/skryje grafické doporučení. |
| `/kfa scale 1.2` | Velikost ikony (0.5–2). |
| `/kfa opacity 0.7` | Krytí (0.3–1). |
| `/kfa buttons` | Zapne/vypne pevnou řadu mimo boj. |
| `/kfa barunlock` | Odemkne řadu mimo boj (táhni za okraj). |
| `/kfa barlock` | Uzamkne řadu a uloží polohu mimo boj. |
| `/kfa barscale 1.2` | Velikost řady mimo boj (0.5–2). |
| `/kfa macros` | Vypíše jednotlivá makra s pevnými kouzly pro spell bar. |
| `/kfa reset` | Výchozí nastavení mimo boj. |

### Kamdar Combat Monitor

Grafický HUD: velká čísla vlastního a příchozího DPS, barevné ukazatele vlastního zdraví a zdraví cíle, odhad zbývající doby (bez léčení a DPS ostatních), sloupcový graf posledních přibližně 20 sekund (zelená = vlastní poškození/s, červená = přijaté), procento kritických zásahů, počet zásahů a zaznamenaných útočníků. Pět nejškodlivějších schopností zobrazuje s ikonou, barevným pruhem, součtem DMG a podílem na poškození. Historie posledních až 20 bojů má vlastní grafické okno a navigaci. Starší záznamy bez měření v čase nemají graf průběhu. Nejde o aggro metr.

| Příkaz | Funkce |
|---|---|
| `/kcm` nebo `/kcm help` | Zobrazí nápovědu v chatu. |
| `/kcm settings` | Otevře grafické nastavení. |
| `/kcm unlock` | Odemkne HUD pro přesunutí, také mimo boj. |
| `/kcm lock` | Uzamkne HUD a uloží polohu. |
| `/kcm toggle` | Zobrazí/skryje HUD; záznam bojů dál běží. |
| `/kcm compact` | Skryje/zobrazí přehled jednotlivých schopností. |
| `/kcm scale 1.2` | Nastaví velikost (0.5–2). |
| `/kcm smaller` / `/kcm larger` | Zmenší/zvětší o 0.1. |
| `/kcm opacity 0.7` | Nastaví krytí (0.3–1, 1 = plné krytí). |
| `/kcm fade` / `/kcm solid` | Zvýší/sníží průhlednost. |
| `/kcm reset` | Obnoví výchozí nastavení HUD; historii nemaže. |
| `/kcm history` | Otevře grafickou historii až 20 bojů. |
| `/kcm detail 1` | Otevře konkrétní uložený boj. |
| `/kcm historychat` | Vypíše historii v chatu. |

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
- Poslední změna: Feral Damage a Feral Advisor oddělené, Combat Monitor v novém grafickém provedení. Feral Advisor má doporučení a pevná klikací tlačítka, ne dynamické automatické sesílání.

| Addon | Starší verze pro návrat |
|---|---|
| Feral Damage | [1.3.1 – původní integrovaný rádce](KamdarFeralDamage-1.3.1.zip), [1.3.0](KamdarFeralDamage-1.3.0.zip), [1.2.2](KamdarFeralDamage-1.2.2.zip) |
| Combat Monitor | [1.0.1](KamdarCombatMonitor-1.0.1.zip), [1.0.0](KamdarCombatMonitor-1.0.0.zip) |
| Mining Intelligence | [1.0.0](KamdarMiningIntelligence-1.0.0.zip) |
| Auction Advisor | [1.0.0](KamdarAuctionAdvisor-1.0.0.zip) |

[Technická dokumentace původních verzí](KamdarAddons/2026-12-21/README.md) · [Vydání s kompletními nápovědami](KamdarAddons/2026-12-21-help/) · [Grafické vydání a testy](KamdarAddons/2026-12-21-visual/)
