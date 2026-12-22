/*
CtrlToolTip
-----------
Adds a standard Windows tooltip to a Gui control.
version: 1.4
author: Mesut Akcan
date: 2026-08-16
GitHub repository: https://github.com/mesutakcan/CtrlToolTip
-----------
Usage:
1. Include this file in your AutoHotkey v2 script with:
   #Include CtrlToolTip.ahk

2. Call CtrlToolTip(ctrl, text) for the target Gui.Control.

3. The optional third parameter controls the tooltip display duration:
   CtrlToolTip(ctrl, text, autoPop)

   autoPop = 0:
      Use the Windows default duration.

   autoPop > 0:
      Use the specified duration in milliseconds.

   autoPop = -1:
      Calculate the duration automatically from the text length.

4. Call CtrlToolTip.EnableAll(guiObj, enable) to show or hide
   every tooltip of a Gui window at once, without removing them.
-----------
Examples:
    CtrlToolTip(myControl, "Tooltip text")
    CtrlToolTip(myControl, "Tooltip text", 5000)
    CtrlToolTip(myControl, "A longer tooltip text...", -1)

    CtrlToolTip.EnableAll(myGui, false) ; Hide all tooltips of myGui
    CtrlToolTip.EnableAll(myGui, true)  ; Show them again
-----------
Note on tooltip windows:
    Controls using the default duration (autoPop = 0) share a single
    tooltip window per Gui. Controls that request a custom duration
    get their own dedicated window instead, since the Windows AUTOPOP
    delay applies to a whole tooltip window rather than a single tool.
*/

#Requires AutoHotkey v2.0

class CtrlToolTip {
	static tipHandles := Map() ; ctrl.Hwnd -> tooltip window HWND (shared or dedicated)
	static sharedTipHandles := Map() ; guiHwnd -> shared tooltip window HWND
	static controlOwnsWindow := Map() ; ctrl.Hwnd -> true if the control has a dedicated window
	static targetHwnds := Map() ; ctrl.Hwnd -> HWND registered as the tool (uId)
	static textBuffers := Map() ; ctrl.Hwnd -> text buffer
	static guiControls := Map() ; guiHwnd -> Map(ctrl.Hwnd, true)
	static destroyHooked := false

	static GWL_STYLE := -16
	static SS_NOTIFY := 0x0100

	static TTM_ADDTOOLW := 0x0432
	static TTM_DELTOOLW := 0x0433
	static TTM_UPDATETIPTEXTW := 0x0439
	static TTM_SETMAXTIPWIDTH := 0x0418
	static TTM_ACTIVATE := 0x0401
	static TTM_SETDELAYTIME := 0x0403
	static TTDT_AUTOPOP := 2
	static TOOLINFO_FLAGS := 0x11 ; TTF_IDISHWND | TTF_SUBCLASS

	static WM_DESTROY := 0x0002

	static MIN_AUTOPOP := 3000
	static MAX_AUTOPOP := 15000
	static AUTOPOP_PER_CHARACTER := 35
	static MAX_CUSTOM_AUTOPOP := 3600000 ; Upper limit for custom autoPop values (1 hour)

	static MAX_TIP_WIDTH := 400 ; Pixels. Text wraps to multiple lines beyond this width.

	; ctrl: Target Gui.Control that should display the tooltip.
	; text: Tooltip text to show when the mouse hovers the control. If empty (""), the tooltip for the control is removed.
	; autoPop: 0 = Windows default duration, >0 = duration in milliseconds, -1 = calculate automatically from text length.
	static Call(ctrl, text := "", autoPop := 0) {
		if !(ctrl is Gui.Control)
			throw TypeError("CtrlToolTip: Gui.Control expected.", -1)

		this.ValidateAutoPop(autoPop)

		guiHwnd := ctrl.Gui.Hwnd

		if (text = "") {
			this.Remove(ctrl.Hwnd, guiHwnd)
			return
		}

		; Clean up automatically when a Gui window is destroyed.
		if !this.destroyHooked {
			OnMessage(this.WM_DESTROY, ObjBindMethod(this, "OnDestroy"))
			this.destroyHooked := true
		}

		; Text controls need SS_NOTIFY to receive tooltip notification messages.
		if (ctrl.Type = "Text") {
			gwlFunc := (A_PtrSize = 8) ? "GetWindowLongPtr" : "GetWindowLong"
			swlFunc := (A_PtrSize = 8) ? "SetWindowLongPtr" : "SetWindowLong"

			style := DllCall(gwlFunc, "Ptr", ctrl.Hwnd, "Int", this.GWL_STYLE, "Ptr")
			if !(style & this.SS_NOTIFY)
				DllCall(swlFunc, "Ptr", ctrl.Hwnd, "Int", this.GWL_STYLE, "Ptr", style | this.SS_NOTIFY, "Ptr")
		}

		; ComboBox: target its Edit child window so hovering the text area
		; (not just the dropdown arrow) shows the tooltip.
		targetHwnd := ctrl.Hwnd
		if (ctrl.Type = "ComboBox") {
			editHwnd := DllCall("FindWindowExW", "Ptr", ctrl.Hwnd, "Ptr", 0, "Str", "Edit", "Ptr", 0, "Ptr")
			if editHwnd
				targetHwnd := editHwnd
		}

		wantsOwnWindow := (autoPop != 0)

		isRegistered := this.tipHandles.Has(ctrl.Hwnd) && DllCall("IsWindow", "Ptr", this.tipHandles[ctrl.Hwnd], "Int")
		hasOwnWindow := this.controlOwnsWindow.Has(ctrl.Hwnd) && this.controlOwnsWindow[ctrl.Hwnd]

		; Switch tooltip window type if the requested duration mode changed.
		if isRegistered && (hasOwnWindow != wantsOwnWindow) {
			this.Remove(ctrl.Hwnd, guiHwnd)
			isRegistered := false
		}

		isNewTool := !isRegistered

		if wantsOwnWindow {
			if isNewTool {
				hTip := this.CreateTipWindow(guiHwnd)
				this.tipHandles[ctrl.Hwnd] := hTip
				this.controlOwnsWindow[ctrl.Hwnd] := true
				this.TrackControl(guiHwnd, ctrl.Hwnd)
			}

			hTip := this.tipHandles[ctrl.Hwnd]

			; This window is dedicated to this control, so the delay applies only to it.
			SendMessage(this.TTM_SETDELAYTIME, this.TTDT_AUTOPOP, this.CalculateAutoPop(text, autoPop), hTip)
		}
		else {
			if !this.sharedTipHandles.Has(guiHwnd) || !DllCall("IsWindow", "Ptr", this.sharedTipHandles[guiHwnd], "Int")
				this.sharedTipHandles[guiHwnd] := this.CreateTipWindow(guiHwnd)

			hTip := this.sharedTipHandles[guiHwnd]
			this.tipHandles[ctrl.Hwnd] := hTip
			if this.controlOwnsWindow.Has(ctrl.Hwnd)
				this.controlOwnsWindow.Delete(ctrl.Hwnd)

			if isNewTool
				this.TrackControl(guiHwnd, ctrl.Hwnd)
		}

		this.targetHwnds[ctrl.Hwnd] := targetHwnd

		textBuf := Buffer(StrPut(text, "UTF-16") * 2, 0)
		StrPut(text, textBuf, "UTF-16")

		ti := this.MakeToolInfo(guiHwnd, targetHwnd, textBuf.Ptr)

		if isNewTool
			SendMessage(this.TTM_ADDTOOLW, 0, ti.Ptr, hTip)
		else
			SendMessage(this.TTM_UPDATETIPTEXTW, 0, ti.Ptr, hTip)

		this.textBuffers[ctrl.Hwnd] := textBuf ; Keep the buffer alive so the tooltip text remains valid.
	}

	; guiObj: Target Gui window whose tooltips should be shown or hidden.
	; enable: True to show all tooltips of guiObj, false to hide them.
	static EnableAll(guiObj, enable := true) {
		if !(guiObj is Gui)
			throw TypeError("CtrlToolTip.EnableAll: Gui object expected.", -1)

		guiHwnd := guiObj.Hwnd
		if !this.guiControls.Has(guiHwnd)
			return

		processed := Map()

		for ctrlHwnd, _ in this.guiControls[guiHwnd] {
			if !this.tipHandles.Has(ctrlHwnd)
				continue

			hTip := this.tipHandles[ctrlHwnd]
			if processed.Has(hTip)
				continue
			processed[hTip] := true

			if DllCall("IsWindow", "Ptr", hTip, "Int")
				SendMessage(this.TTM_ACTIVATE, enable, 0, hTip)
		}
	}

	static Remove(ctrlHwnd, guiHwnd) {
		if !this.tipHandles.Has(ctrlHwnd)
			return

		hTip := this.tipHandles[ctrlHwnd]
		isOwnWindow := this.controlOwnsWindow.Has(ctrlHwnd) && this.controlOwnsWindow[ctrlHwnd]

		if !DllCall("IsWindow", "Ptr", hTip, "Int") {
			; Already destroyed (e.g. its Gui was destroyed); nothing to undo on the window itself.
		}
		else if isOwnWindow {
			DllCall("DestroyWindow", "Ptr", hTip)
		}
		else if this.targetHwnds.Has(ctrlHwnd) {
			; Shared window: remove only this control's tool, keep the window for the rest.
			ti := this.MakeToolInfo(guiHwnd, this.targetHwnds[ctrlHwnd])
			SendMessage(this.TTM_DELTOOLW, 0, ti.Ptr, hTip)
		}

		this.tipHandles.Delete(ctrlHwnd)

		if this.textBuffers.Has(ctrlHwnd)
			this.textBuffers.Delete(ctrlHwnd)

		if this.targetHwnds.Has(ctrlHwnd)
			this.targetHwnds.Delete(ctrlHwnd)

		if this.controlOwnsWindow.Has(ctrlHwnd)
			this.controlOwnsWindow.Delete(ctrlHwnd)

		if this.guiControls.Has(guiHwnd) {
			this.guiControls[guiHwnd].Delete(ctrlHwnd)

			if (this.guiControls[guiHwnd].Count = 0) {
				this.guiControls.Delete(guiHwnd)

				if this.sharedTipHandles.Has(guiHwnd) {
					sharedHTip := this.sharedTipHandles[guiHwnd]
					if DllCall("IsWindow", "Ptr", sharedHTip, "Int")
						DllCall("DestroyWindow", "Ptr", sharedHTip)
					this.sharedTipHandles.Delete(guiHwnd)
				}
			}
		}
	}

	static OnDestroy(wParam, lParam, msg, hwnd) {
		if !this.guiControls.Has(hwnd)
			return

		for ctrlHwnd, _ in this.guiControls[hwnd].Clone()
			this.Remove(ctrlHwnd, hwnd)
	}

	static CreateTipWindow(guiHwnd) {
		hTip := DllCall(
			"CreateWindowEx"
			, "UInt", 0
			, "Str", "tooltips_class32"
			, "Ptr", 0
			, "UInt", 0x80000003
			, "Int", 0x80000000
			, "Int", 0x80000000
			, "Int", 0x80000000
			, "Int", 0x80000000
			, "Ptr", guiHwnd
			, "Ptr", 0
			, "Ptr", 0
			, "Ptr", 0
			, "Ptr"
		)

		if !hTip
			throw Error("CtrlToolTip: Failed to create tooltip control.", -1)

		SendMessage(this.TTM_SETMAXTIPWIDTH, 0, this.MAX_TIP_WIDTH, hTip) ; Wrap long text to multiple lines.

		return hTip
	}

	static TrackControl(guiHwnd, ctrlHwnd) {
		if !this.guiControls.Has(guiHwnd)
			this.guiControls[guiHwnd] := Map()

		this.guiControls[guiHwnd][ctrlHwnd] := true
	}

	; Builds a TOOLINFO structure. textPtr is optional; pass 0 to leave lpszText unset (e.g. for TTM_DELTOOLW).
	static MakeToolInfo(guiHwnd, targetHwnd, textPtr := 0) {
		ti := Buffer(24 + (A_PtrSize * 6), 0)

		NumPut("UInt", ti.Size, ti)                  ; cbSize
		NumPut("UInt", this.TOOLINFO_FLAGS, ti, 4)   ; uFlags
		NumPut("Ptr", guiHwnd, ti, 8)                ; hwnd
		NumPut("Ptr", targetHwnd, ti, 8 + A_PtrSize) ; uId

		if textPtr
			NumPut("Ptr", textPtr, ti, 24 + (A_PtrSize * 3)) ; lpszText

		return ti
	}

	static CalculateAutoPop(text, autoPop) {
		if (autoPop = 0)
			return -1 ; Windows default duration

		if (autoPop = -1) {
			autoPop := this.MIN_AUTOPOP + (StrLen(text) * this.AUTOPOP_PER_CHARACTER)
			return (autoPop > this.MAX_AUTOPOP) ? this.MAX_AUTOPOP : autoPop
		}

		return autoPop
	}

	static ValidateAutoPop(autoPop) {
		if !IsInteger(autoPop)
			throw TypeError("CtrlToolTip: autoPop must be an integer.", -1)

		if (autoPop = 0 || autoPop = -1)
			return

		if (autoPop < 0)
			throw ValueError("CtrlToolTip: autoPop must be 0, -1, or a positive integer.", -1)

		if (autoPop > this.MAX_CUSTOM_AUTOPOP)
			throw ValueError("CtrlToolTip: autoPop cannot exceed " . this.MAX_CUSTOM_AUTOPOP . " ms.", -1)
	}
}
