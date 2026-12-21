# Grafické vydání – 21.12.2026
- Kamdar Feral Damage 1.4.0: samostatné dva sloupce, detailní statistiky na přání.
- Kamdar Feral Advisor 1.0.0: grafické doporučení, čekání, energie, combo pointy, pevná tlačítka. Bez automatického měnění spellu v boji.
- Kamdar Combat Monitor 1.1.0: graf vlastního/přijatého DPS, živé HP, podíl schopností, grafická historie.
- [Aktuální popisy, stažení a všechny příkazy](../../README.md).
- Verze 1.3.1 a 1.2.2 KFD, 1.0.1 KCM ponechány.
- Tři addony nezávislé, sdílejí pasivní Combat.lua, který se inicializuje pouze jednou.

## Testy
Z tohoto adresáře:
```sh
find src -name '*.lua' -exec texluac -p {} \;
texlua tests/mock.lua
```
Simulované API: DPS a graf, historie, stav ČEKEJ při nízké energii, pevné bezpečné atributy mimo boj, žádné přepisování v boji, nápověda, oddělený KFD. Testy nenahrazují skutečné načtení, vykreslení a klikací sesílání na LastHavens.
