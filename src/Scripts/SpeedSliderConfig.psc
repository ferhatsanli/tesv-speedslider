Scriptname SpeedSliderConfig extends SKI_ConfigBase
{Speed Slider: opens a Wait-menu style slider window to set the player's SpeedMult.}

; ----------------------------------------------------------------------------
; Settings (saved in the save game)
; ----------------------------------------------------------------------------
float fMin = 100.0
float fMax = 500.0
int iStepMode = 1        ; 0 = percent of range, 1 = units (default)
float fStepPercent = 5.0
float fStepUnits = 50.0
int iHotkey = 45         ; X
int iLang = 1            ; 0 = Turkish, 1 = English (default)

; ----------------------------------------------------------------------------
; Runtime state
; ----------------------------------------------------------------------------
bool bOpening = false
bool bOpen = false
bool bSetupSent = false

; MCM option ids
int oLang
int oHotkey
int oMin
int oMax
int oStepMode
int oStepValue
int oCurrent
int oReset

; DirectX scan codes used while the window is open
int KEY_E = 18
int KEY_R = 19
int KEY_TAB = 15
int KEY_A = 30
int KEY_D = 32
int KEY_LEFT = 203
int KEY_RIGHT = 205
; SKSE gamepad codes
int PAD_LEFT = 268
int PAD_RIGHT = 269
int PAD_A = 276
int PAD_B = 277
int PAD_X = 278

string MENU = "CustomMenu"
string SWF = "SpeedSlider/speedslider"

; ----------------------------------------------------------------------------
; Helpers
; ----------------------------------------------------------------------------
string Function T(string tr, string en)
	if iLang == 1
		return en
	endIf
	return tr
EndFunction

float Function CurrentSpeed()
	return Game.GetPlayer().GetBaseActorValue("SpeedMult")
EndFunction

Function ApplySpeed(float value)
	Actor player = Game.GetPlayer()
	; Same effect as the console command: player.setav speedmult <value>
	player.SetActorValue("SpeedMult", value)
	; Movement speed only refreshes when carry weight changes
	player.ModActorValue("CarryWeight", 1.0)
	player.ModActorValue("CarryWeight", -1.0)
	Debug.Notification(T("Kosma hizi: ", "Running speed: ") + Math.Floor(value + 0.5))
EndFunction

Function RegisterEvents()
	UnregisterForAllKeys()
	if iHotkey > 0
		RegisterForKey(iHotkey)
	endIf
	RegisterForMenu(MENU)
	RegisterForModEvent("SpeedSlider_Ready", "OnSliderReady")
	RegisterForModEvent("SpeedSlider_Value", "OnSliderValue")
	bOpening = false
	bOpen = false
EndFunction

Function RegisterWindowKeys(bool enable)
	int[] keys = new int[12]
	keys[0] = KEY_E
	keys[1] = KEY_R
	keys[2] = KEY_TAB
	keys[3] = KEY_A
	keys[4] = KEY_D
	keys[5] = KEY_LEFT
	keys[6] = KEY_RIGHT
	keys[7] = PAD_LEFT
	keys[8] = PAD_RIGHT
	keys[9] = PAD_A
	keys[10] = PAD_B
	keys[11] = PAD_X
	int i = 0
	while i < keys.Length
		if keys[i] != iHotkey
			if enable
				RegisterForKey(keys[i])
			else
				UnregisterForKey(keys[i])
			endIf
		endIf
		i += 1
	endWhile
EndFunction

Function SendSetup()
	float[] args = new float[7]
	args[0] = CurrentSpeed()
	args[1] = fMin
	args[2] = fMax
	args[3] = iStepMode as float
	if iStepMode == 0
		args[4] = fStepPercent
	else
		args[4] = fStepUnits
	endIf
	args[5] = iLang as float
	if Game.UsingGamepad()
		args[6] = 1.0
	else
		args[6] = 0.0
	endIf
	UI.InvokeFloatA(MENU, "_root.ssSetup", args)
	bSetupSent = true
EndFunction

; True only while the player is freely moving around: no menu, no dialogue,
; not using furniture (crafting stations, chairs, beds) and controls enabled.
bool Function CanOpenWindow()
	if Utility.IsInMenuMode() || UI.IsTextInputEnabled()
		return false
	endIf
	if UI.IsMenuOpen("Dialogue Menu") || UI.IsMenuOpen("Crafting Menu") || UI.IsMenuOpen("Console")
		return false
	endIf
	Actor player = Game.GetPlayer()
	; Riding a horse also counts as "sitting", so allow it explicitly
	if player.GetSitState() != 0 && !player.IsOnMount()
		return false
	endIf
	if !Game.IsMovementControlsEnabled() || !Game.IsLookingControlsEnabled()
		return false
	endIf
	return true
EndFunction

Function OpenWindow()
	if bOpen || bOpening
		return
	endIf
	if !CanOpenWindow()
		return
	endIf
	; Another mod may use the same key and open its own menu at the same moment.
	; Wait a moment (this wait also runs while menus are open) and check again.
	Utility.WaitMenuMode(0.15)
	if bOpen || bOpening || !CanOpenWindow()
		return
	endIf
	bOpening = true
	bSetupSent = false
	UI.OpenCustomMenu(SWF)
EndFunction

Function CloseWindow()
	UI.CloseCustomMenu()
EndFunction

; ----------------------------------------------------------------------------
; Lifecycle
; ----------------------------------------------------------------------------
int Function GetVersion()
	return 1
EndFunction

Event OnConfigInit()
	ModName = "Speed Slider"
EndEvent

Event OnGameReload()
	parent.OnGameReload()
	RegisterEvents()
EndEvent

; ----------------------------------------------------------------------------
; Window events
; ----------------------------------------------------------------------------
Event OnMenuOpen(string menuName)
	if menuName == MENU && bOpening
		bOpening = false
		bOpen = true
		RegisterWindowKeys(true)
		; The SWF also asks for its data when it is ready; this is a backup.
		Utility.WaitMenuMode(0.2)
		if bOpen && !bSetupSent
			SendSetup()
		endIf
	endIf
EndEvent

Event OnMenuClose(string menuName)
	if menuName == MENU && bOpen
		bOpen = false
		RegisterWindowKeys(false)
	endIf
EndEvent

Event OnSliderReady(string eventName, string strArg, float numArg, Form sender)
	if bOpen || bOpening
		SendSetup()
	endIf
EndEvent

; Sent by the window when one of its buttons is clicked with the mouse.
; numArg = value to apply, or -1 to cancel.
Event OnSliderValue(string eventName, string strArg, float numArg, Form sender)
	if bOpen
		CloseWindow()
		if numArg > 0.0
			ApplySpeed(numArg)
		endIf
	endIf
EndEvent

Event OnKeyDown(int keyCode)
	if !bOpen
		if keyCode == iHotkey && !bOpening
			OpenWindow()
		endIf
		return
	endIf

	if keyCode == KEY_E || keyCode == PAD_A
		float value = UI.GetFloat(MENU, "_root.ssValue")
		CloseWindow()
		if value > 0.0
			ApplySpeed(value)
		endIf
	elseIf keyCode == KEY_R || keyCode == PAD_X
		CloseWindow()
		ApplySpeed(100.0)
	elseIf keyCode == KEY_TAB || keyCode == PAD_B || keyCode == iHotkey
		CloseWindow()
	elseIf keyCode == KEY_A || keyCode == KEY_LEFT || keyCode == PAD_LEFT
		; InvokeFloat, not InvokeInt: SKSE sends InvokeInt values unsigned, so -1 would arrive as a huge positive number
		UI.InvokeFloat(MENU, "_root.ssStep", -1.0)
	elseIf keyCode == KEY_D || keyCode == KEY_RIGHT || keyCode == PAD_RIGHT
		UI.InvokeFloat(MENU, "_root.ssStep", 1.0)
	endIf
EndEvent

; ----------------------------------------------------------------------------
; MCM
; ----------------------------------------------------------------------------
string Function StepModeName(int mode)
	if mode == 0
		return T("Yuzde (%)", "Percent (%)")
	endIf
	return T("Birim", "Unit")
EndFunction

string Function StepFormat()
	if iStepMode == 0
		return "{1}%"
	endIf
	return "{0}"
EndFunction

float Function StepValue()
	if iStepMode == 0
		return fStepPercent
	endIf
	return fStepUnits
EndFunction

Event OnPageReset(string page)
	SetCursorFillMode(TOP_TO_BOTTOM)

	SetCursorPosition(0)
	AddHeaderOption(T("Genel", "General"))
	string langName = "Turkce"
	if iLang == 1
		langName = "English"
	endIf
	oLang = AddMenuOption(T("Dil", "Language"), langName)
	oHotkey = AddKeyMapOption(T("Pencereyi acma tusu", "Open window key"), iHotkey)
	AddEmptyOption()
	AddHeaderOption(T("Hiz araligi", "Speed range"))
	oMin = AddSliderOption(T("Minimum hiz", "Minimum speed"), fMin, "{0}")
	oMax = AddSliderOption(T("Maksimum hiz", "Maximum speed"), fMax, "{0}")

	SetCursorPosition(1)
	AddHeaderOption(T("Adim", "Step"))
	oStepMode = AddMenuOption(T("Adim tipi", "Step type"), StepModeName(iStepMode))
	oStepValue = AddSliderOption(T("Adim degeri", "Step value"), StepValue(), StepFormat())
	AddEmptyOption()
	AddHeaderOption(T("Su anki durum", "Current status"))
	oCurrent = AddTextOption(T("Su anki kosma hizi", "Current running speed"), Math.Floor(CurrentSpeed() + 0.5) as string)
	oReset = AddTextOption(T("Hizi sifirla (100)", "Reset speed (100)"), "")
EndEvent

Event OnOptionHighlight(int option)
	if option == oLang
		SetInfoText(T("Modun dili: English ya da Turkce. Pencere ve bu sayfa bu dilde gosterilir.", "Language of the mod: English or Turkish. The window and this page use this language."))
	elseIf option == oHotkey
		SetInfoText(T("Oyun sirasinda hiz penceresini acan tus.", "Key that opens the speed window during play."))
	elseIf option == oMin
		SetInfoText(T("Bardaki en dusuk deger. Normal hiz 100.", "Lowest value on the bar. Normal speed is 100."))
	elseIf option == oMax
		SetInfoText(T("Bardaki en yuksek deger.", "Highest value on the bar."))
	elseIf option == oStepMode
		SetInfoText(T("Yuzde: adim, min ile max arasindaki araligin yuzdesidir. Birim: adim sabit bir sayidir.", "Percent: the step is a percentage of the range between min and max. Unit: the step is a fixed number."))
	elseIf option == oStepValue
		SetInfoText(T("A/D, ok tuslari ve fare surukleme bu adimla ilerler.", "A/D, arrow keys and mouse dragging move by this step."))
	elseIf option == oCurrent
		SetInfoText(T("Karakterinin su anki kosma hizi (SpeedMult).", "Your character's current running speed (SpeedMult)."))
	elseIf option == oReset
		SetInfoText(T("Kosma hizini normal degere (100) dondurur. Modu kaldirmadan once kullan.", "Sets running speed back to normal (100). Use before uninstalling the mod."))
	endIf
EndEvent

Event OnOptionSelect(int option)
	if option == oReset
		ApplySpeed(100.0)
		SetTextOptionValue(oCurrent, "100")
	endIf
EndEvent

Event OnOptionMenuOpen(int option)
	string[] items = new string[2]
	if option == oLang
		items[0] = "Turkce"
		items[1] = "English"
		SetMenuDialogOptions(items)
		SetMenuDialogStartIndex(iLang)
		SetMenuDialogDefaultIndex(1)
	elseIf option == oStepMode
		items[0] = StepModeName(0)
		items[1] = StepModeName(1)
		SetMenuDialogOptions(items)
		SetMenuDialogStartIndex(iStepMode)
		SetMenuDialogDefaultIndex(1)
	endIf
EndEvent

Event OnOptionMenuAccept(int option, int index)
	if index < 0
		return
	endIf
	if option == oLang
		iLang = index
		ForcePageReset()
	elseIf option == oStepMode
		iStepMode = index
		ForcePageReset()
	endIf
EndEvent

Event OnOptionSliderOpen(int option)
	if option == oMin
		SetSliderDialogStartValue(fMin)
		SetSliderDialogDefaultValue(100.0)
		SetSliderDialogRange(1.0, 5000.0)
		SetSliderDialogInterval(1.0)
	elseIf option == oMax
		SetSliderDialogStartValue(fMax)
		SetSliderDialogDefaultValue(500.0)
		SetSliderDialogRange(2.0, 10000.0)
		SetSliderDialogInterval(1.0)
	elseIf option == oStepValue
		if iStepMode == 0
			SetSliderDialogStartValue(fStepPercent)
			SetSliderDialogDefaultValue(5.0)
			SetSliderDialogRange(0.5, 50.0)
			SetSliderDialogInterval(0.5)
		else
			SetSliderDialogStartValue(fStepUnits)
			SetSliderDialogDefaultValue(50.0)
			SetSliderDialogRange(1.0, 1000.0)
			SetSliderDialogInterval(1.0)
		endIf
	endIf
EndEvent

Function FixRange()
	if fMin > fMax
		float tmp = fMin
		fMin = fMax
		fMax = tmp
	endIf
	if fMax <= fMin
		fMax = fMin + 1.0
	endIf
EndFunction

Event OnOptionSliderAccept(int option, float value)
	if option == oMin
		fMin = value
		FixRange()
		ForcePageReset()
	elseIf option == oMax
		fMax = value
		FixRange()
		ForcePageReset()
	elseIf option == oStepValue
		if iStepMode == 0
			fStepPercent = value
		else
			fStepUnits = value
		endIf
		SetSliderOptionValue(oStepValue, value, StepFormat())
	endIf
EndEvent

Event OnOptionDefault(int option)
	if option == oLang
		iLang = 1
		ForcePageReset()
	elseIf option == oHotkey
		ChangeHotkey(45)
		SetKeyMapOptionValue(oHotkey, 45)
	elseIf option == oMin
		fMin = 100.0
		FixRange()
		ForcePageReset()
	elseIf option == oMax
		fMax = 500.0
		FixRange()
		ForcePageReset()
	elseIf option == oStepMode
		iStepMode = 1
		ForcePageReset()
	elseIf option == oStepValue
		if iStepMode == 0
			fStepPercent = 5.0
		else
			fStepUnits = 50.0
		endIf
		SetSliderOptionValue(oStepValue, StepValue(), StepFormat())
	endIf
EndEvent

Function ChangeHotkey(int newKey)
	if iHotkey > 0
		UnregisterForKey(iHotkey)
	endIf
	iHotkey = newKey
	if iHotkey > 0
		RegisterForKey(iHotkey)
	endIf
EndFunction

Event OnOptionKeyMapChange(int option, int keyCode, string conflictControl, string conflictName)
	if option == oHotkey
		if conflictControl != ""
			string msg
			if conflictName != ""
				msg = T("Bu tus zaten su islem icin kullaniliyor: ", "This key is already used for: ") + conflictControl + " (" + conflictName + ")\n\n" + T("Yine de atansin mi?", "Assign it anyway?")
			else
				msg = T("Bu tus zaten su islem icin kullaniliyor: ", "This key is already used for: ") + conflictControl + "\n\n" + T("Yine de atansin mi?", "Assign it anyway?")
			endIf
			if !ShowMessage(msg, true, T("Evet", "Yes"), T("Hayir", "No"))
				return
			endIf
		endIf
		ChangeHotkey(keyCode)
		SetKeyMapOptionValue(oHotkey, keyCode)
	endIf
EndEvent
