# Oprava nápovědy – 21.12.2026

Feral Damage 1.3.1, Combat Monitor 1.0.1, Mining Intelligence 1.0.1, Auction Advisor 1.0.1.

- Hlavní slash příkaz bez argumentů a alias s `help` vypisují úplný seznam podřízených příkazů v češtině.
- Samostatné příkazy `/kfd settings` a `/kaa ore` nadále otevírají příslušná grafická okna.
- Výpočty, uložená data a ostatní funkce zůstávají beze změny.
- [Přehled addonů a kompletní příkazy](../../README.md).
- Předchozí verzované archivy zůstávají dostupné.

## Ověření
Z tohoto adresáře:
```sh
find src -name '*.lua' -exec texluac -p {} \;
texlua tests/mock.lua
```
Test výstupu všech hlavních příkazů a aliasů help, úplnosti podřízených příkazů, neotevírání panelů při nápovědě; dále předchozí testy bojového logu, aukcí a evidence ložisek. Mock API není test reálného LastHavens.
