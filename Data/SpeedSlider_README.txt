Speed Slider 1.0.4
Author: ibexinlowlands
Game: The Elder Scrolls V: Skyrim Special Edition / Anniversary Edition

=====================================================================
ENGLISH
=====================================================================

WHAT IT DOES
Press a hotkey in game and a Wait menu style window opens. Drag the bar
to choose your running speed (SpeedMult), then apply it. It does the same
thing as the console command "player.setav speedmult <value>", without
opening the console.

LANGUAGES
The mod is available in English (default) and Turkish. Switch in the MCM;
the window and the settings page change instantly.

REQUIREMENTS
- SKSE64
- SkyUI (for the Mod Configuration menu)
- No SKSE DLL: works on any game version your SKSE and SkyUI support.
  Tested on 1.7.104.

INSTALLATION
Install with Vortex or Mod Organizer 2, or copy the files into your Data
folder. SpeedSlider.esp is ESL flagged and does not use a plugin slot.
Safe to add to an existing save.

CONTROLS (inside the window)
- Mouse: drag the bar, or click the hints at the bottom
- A / D or Left / Right arrow: move by one step
- E: apply   R: reset to 100 and close   Tab: cancel
- Hotkey again: close
The window only opens while you move around freely. It does not open in
menus, in dialogue, at crafting stations or other furniture, or when the
game has disabled your controls, so other mods can share the same key there.
- Gamepad: Left / Right to adjust, A apply, X reset, B cancel
  (the window itself is opened with the keyboard hotkey)

SETTINGS: Esc > System > Mod Configuration > Speed Slider
- Language: English (default) / Turkish
- Open window key (default X)
- Minimum and maximum speed (default 100 and 500)
- Step type: fixed Unit (default) or Percent of the range
- Step value (default 50 units; used by keys and mouse dragging)
- Current running speed and "Reset speed (100)"

UNINSTALL
Use "Reset speed (100)" in the MCM first. Otherwise your character keeps
the last speed you set, because it is stored in your save.

KNOWN LIMITS
- The speed is set as a base value. Effects from other mods or spells
  that change SpeedMult still stack on top of it.
- Tab is also Skyrim's menu key; in rare cases the game's own menu may
  open after you cancel with Tab.

SOURCE
Papyrus and ActionScript sources are in the Source folder.

CREDITS
- SKSE team (custom menu and UI functions)
- schlangster and the SkyUI team (MCM API)
- Caprica Papyrus compiler (MIT) and JPEXS Free Flash Decompiler,
  used as build tools

AI DISCLOSURE
The scripts, the window and the plugin were generated with an AI
assistant (Claude by Anthropic), directed and tested in game by the
author.

=====================================================================
TURKCE
=====================================================================

NE YAPAR
Oyunda bir tusa basinca bekleme penceresine benzeyen bir pencere acilir.
Bari surukleyerek kosma hizini (SpeedMult) secer ve uygularsin. Konsoldaki
"player.setav speedmult <deger>" komutuyla ayni isi, konsolu acmadan yapar.

DILLER
Mod Ingilizce (varsayilan) ve Turkce dil secenegine sahiptir. Dili MCM'den
degistirebilirsin; pencere ve ayarlar sayfasi aninda degisir.

GEREKSINIMLER
- SKSE64
- SkyUI (Mod Configuration menusu icin)
- SKSE DLL'i yok: SKSE ve SkyUI'nin destekledigi her oyun surumunde
  calisir. 1.7.104'te test edildi.

KURULUM
Vortex ya da Mod Organizer 2 ile kur, ya da dosyalari Data klasorune
kopyala. SpeedSlider.esp ESL isaretli, eklenti limitini doldurmaz.
Devam eden bir kayda eklenebilir.

TUSLAR (pencere acikken)
- Fare: bari surukle ya da alttaki yazilara tikla
- A / D ya da sol / sag ok: bir adim
- E: uygula   R: 100'e sifirla ve kapat   Tab: iptal
- Kisayol tusu tekrar: kapat
Pencere sadece serbestce gezinirken acilir. Menulerde, diyalogda, zanaat
masalarinda ve diger mobilyalarda ya da oyun kontrolleri kapattiginda
acilmaz; boylece baska modlar oralarda ayni tusu kullanabilir.
- Gamepad: sol / sag ile ayarla, A uygula, X sifirla, B iptal
  (pencere klavyedeki kisayol tusuyla acilir)

AYARLAR: Esc > System > Mod Configuration > Speed Slider
- Dil: English (varsayilan) / Turkce
- Pencereyi acma tusu (varsayilan X)
- Minimum ve maksimum hiz (varsayilan 100 ve 500)
- Adim tipi: sabit birim (varsayilan) ya da araligin yuzdesi
- Adim degeri (varsayilan 50 birim; tuslar ve fare surukleme bunu kullanir)
- Su anki kosma hizi ve "Hizi sifirla (100)"

KALDIRMA
Once MCM'den "Hizi sifirla (100)" secenegine bas. Yoksa karakterin son
ayarladigin hizda kalir, cunku hiz kayit dosyasinda tutulur.

KAYNAK KODU
Papyrus ve ActionScript kaynaklari Source klasorundedir.

YAPAY ZEKA BEYANI
Script'ler, pencere ve eklenti bir yapay zeka asistaniyla (Anthropic'in
Claude'u) uretildi; yonlendirme ve oyun ici test mod yazarina aittir.

=====================================================================
CHANGELOG
1.0.4  New defaults: hotkey X, step 50 units. Existing saves keep their
       current settings.
1.0.3  The window only opens while moving around freely: not in menus,
       dialogue, crafting stations or other furniture (avoids hotkey clashes
       with mods like Alchemist's Codex).
1.0.2  Default language is now English (Turkish still available in the MCM).
1.0.1  A / Left arrow / gamepad Left now decrease the value (they
       increased it in 1.0.0).
1.0.0  First release.
