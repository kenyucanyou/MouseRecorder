#Region ;**** Directives created by AutoIt3Wrapper_GUI ****
#AutoIt3Wrapper_Icon=..\Downloads\ico_mouse_128_28636.ico
#AutoIt3Wrapper_UseX64=y
#EndRegion ;**** Directives created by AutoIt3Wrapper_GUI ****
#include <GUIConstantsEx.au3>
#include <WindowsConstants.au3>
#include <Array.au3>
#include <GuiListView.au3>
#include <GuiStatusBar.au3>
#include <File.au3>
#include <Misc.au3>
#include <ButtonConstants.au3>
#include <FontConstants.au3>



; 语言常量定义
Global $g_sLang = "CN" ; 默认中文: CN / 英文: EN
Global $chkRecordMove, $btnInsertDelay

; 双语文本映射表
Global $g_aLangText = [ _
		["Title", "鼠标键盘宏录制器", "Mouse & Keyboard Macro Recorder"], _
		["MainLabel", "鼠标 & 键盘 宏录制工具", "Mouse & Keyboard Macro Recorder"], _
		["BtnRecord", "开始录制 (F2)", "Start Record(F2)"], _
		["BtnStop", "停止录制 (F3)", "Stop Record (F3)"], _
		["BtnPlay", "播放宏 (F4)", "Play Macro (F4)"], _
		["BtnSave", "保存", "Save"], _
		["BtnLoad", "加载", "Load"], _
		["BtnLang", "中文/EN", "中文/EN"], _
		["LblLoop", "循环次数：", "Loop Count:"], _
		["MenuDelete", "删除选中行 (Del)", "Delete Selected Row (Del)"], _
		["MenuMoveUp", "上移 (Ctrl+↑)", "Move Up (Ctrl+↑)"], _
		["MenuMoveDown", "下移 (Ctrl+↓)", "Move Down (Ctrl+↓)"], _
		["MenuClearAll", "清空全部动作", "Clear All Actions"], _
		["StatusReady", " 就绪", " Ready"], _
		["StatusActionCount", " 动作数：", " Action Count:"], _
		["StatusRecording", " 正在录制... (按 F3 或停止按钮结束)", " Recording... (Press F3 or Stop Button to End)"], _
		["StatusStopRecord", " 已停止录制  共 ", " Recording Stopped  Total "], _
		["StatusStopRecord2", " 条动作", " actions"], _
		["StatusPlaying", " 正在播放... (按 ESC 可中止)", " Playing... (Press ESC to Stop)"], _
		["StatusPlayStopped", " 播放已被用户中止", " Play Stopped by User"], _
		["StatusPlayComplete", " 播放完成", " Play Completed"], _
		["StatusDeleted", " 已删除 1 条动作   剩余 ", " Deleted 1 action   Remaining "], _
		["StatusMoved", " 动作已移动   当前第 ", " Action Moved   Current No. "], _
		["StatusCleared", " 已清空所有动作", " All Actions Cleared"], _
		["StatusSaved", " 已保存到 ", " Saved to "], _
		["StatusLoaded", " 已加载 ", " Loaded "], _
		["MsgStartRecord", "开始录制", "Start Recording"], _
		["MsgStartRecordText", "已开始录制鼠标和键盘操作", "Started recording mouse and keyboard actions"], _
		["MsgStopRecord", "录制结束", "Recording Finished"], _
		["MsgStopRecordText", "录制完成，共记录 ", "Recording completed, total "], _
		["MsgStopRecordText2", " 条动作", " actions recorded"], _
		["MsgNoActions", "提示", "Tip"], _
		["MsgNoActionsText", "当前没有可播放的动作", "No actions to play"], _
		["MsgStartPlay", "开始播放", "Start Playing"], _
		["MsgStartPlayText", "即将开始播放，按 ESC 键可中途停止", "About to start playing, press ESC to stop"], _
		["MsgPlayStopped", "已中止", "Aborted"], _
		["MsgPlayStoppedText", "播放被手动停止", "Play stopped manually"], _
		["MsgPlayComplete", "完成", "Completed"], _
		["MsgPlayCompleteText", "宏播放结束", "Macro play finished"], _
		["MsgConfirmClear", "确认", "Confirmation"], _
		["MsgConfirmClearText", "确定要清空所有录制动作吗？", "Are you sure to clear all recorded actions?"], _
		["DlgSaveTitle", "保存宏", "Save Macro"], _
		["DlgLoadTitle", "打开宏", "Open Macro"], _
		["ActionMove", "移动鼠标", "Mouse Move"], _
		["ActionLBtnDown", "左键按下", "Left Button Down"], _
		["ActionLBtnUp", "左键松开", "Left Button Up"], _
		["ActionRBtnDown", "右键按下", "Right Button Down"], _
		["ActionRBtnUp", "右键松开", "Right Button Up"], _
		["ActionKeyDown", "按键按下", "Key Down"], _
		["ActionKeyUp", "按键松开", "Key Up"], _
		["ColTime", "时间(ms)", "Time(ms)"], _
		["ColAction", "动作类型", "Action Type"], _
		["ColXKey", "X/键码", "X/Key Code"], _
		["ColY", "Y", "Y"], _
		["ChkRecordMove", "录制鼠标移动", "Record Mouse Move"], _
		["BtnInsertDelay", "插入延时", "Insert Delay"], _
		["DlgDelayTitle", "输入延时", "Enter Delay"], _
		["DlgDelayPrompt", "延时(毫秒):", "Delay (ms):"], _
		["MsgSelectRow", "请先选中一行", "Please select a row first"], _
		["ActionDelay", "延时", "Delay"] _
]

Global $aActions[0][4]
Global $bRecording = False
Global $nStartTime
Global $lastX = -1
Global $lastY = -1
Global $lastLeft = 0
Global $lastRight = 0
Global $lastKey[256]

Global $hListContextMenu
Global $mnuDelete, $mnuMoveUp, $mnuMoveDown, $mnuClearAll
Global $hGUI, $btnRecord, $btnStop, $btnPlay, $btnSave, $btnLoad, $btnLang
Global $lblMain, $lblLoop, $inputLoop, $List, $hStatus

; ── 语言工具函数 ───────────────────────────────────────
Func GetLangText($sKey)
	For $i = 0 To UBound($g_aLangText) - 1
		If $g_aLangText[$i][0] = $sKey Then
			If $g_sLang = "CN" Then
				Return $g_aLangText[$i][1]
			Else
				Return $g_aLangText[$i][2]
			EndIf
		EndIf
	Next
	Return $sKey
EndFunc   ;==>GetLangText

Func SwitchLanguage()
	; 切换语言标识
	If $g_sLang = "CN" Then
		$g_sLang = "EN"
	Else
		$g_sLang = "CN"
	EndIf

	; 更新窗口标题
	WinSetTitle($hGUI, "", GetLangText("Title"))

	; 更新控件文本
	GUICtrlSetData($lblMain, GetLangText("MainLabel"))
	GUICtrlSetData($btnRecord, GetLangText("BtnRecord"))
	GUICtrlSetData($btnStop, GetLangText("BtnStop"))
	GUICtrlSetData($btnPlay, GetLangText("BtnPlay"))
	GUICtrlSetData($btnSave, GetLangText("BtnSave"))
	GUICtrlSetData($btnLoad, GetLangText("BtnLoad"))
	GUICtrlSetData($btnLang, GetLangText("BtnLang"))
	GUICtrlSetData($lblLoop, GetLangText("LblLoop"))
	; 在更新控件文本部分添加
	GUICtrlSetData($chkRecordMove, GetLangText("ChkRecordMove"))
	GUICtrlSetData($btnInsertDelay, GetLangText("BtnInsertDelay"))

	; 更新ListView表头
	GUICtrlDelete($List)
	$List = GUICtrlCreateListView( _
			GetLangText("ColTime") & "|" & GetLangText("ColAction") & "|" & GetLangText("ColXKey") & "|" & GetLangText("ColY"), _
			30, 150, 680, 320, _
			BitOR($LVS_REPORT, $LVS_SINGLESEL, $LVS_SHOWSELALWAYS) _
			)
	_GUICtrlListView_SetExtendedListViewStyle($List, BitOR($LVS_EX_FULLROWSELECT, $LVS_EX_GRIDLINES, $LVS_EX_DOUBLEBUFFER, $LVS_EX_FLATSB))
	_GUICtrlListView_SetBkColor($List, 0xFCFCFC)
	_GUICtrlListView_SetTextBkColor($List, 0xFCFCFC)
	_GUICtrlListView_SetTextColor($List, 0x2C3E50)
	_GUICtrlListView_SetColumnWidth($List, 0, 110)
	_GUICtrlListView_SetColumnWidth($List, 1, 180)
	_GUICtrlListView_SetColumnWidth($List, 2, 90)
	_GUICtrlListView_SetColumnWidth($List, 3, 90)
	GUICtrlSetFont($List, 10, 400, 0, "Consolas")

	; ============= 新增：重新创建右键菜单 =============
	$hListContextMenu = GUICtrlCreateContextMenu($List)
	$mnuDelete = GUICtrlCreateMenuItem(GetLangText("MenuDelete"), $hListContextMenu)
	$mnuMoveUp = GUICtrlCreateMenuItem(GetLangText("MenuMoveUp"), $hListContextMenu)
	$mnuMoveDown = GUICtrlCreateMenuItem(GetLangText("MenuMoveDown"), $hListContextMenu)
	GUICtrlCreateMenuItem("", $hListContextMenu)
	$mnuClearAll = GUICtrlCreateMenuItem(GetLangText("MenuClearAll"), $hListContextMenu)

	; 设置右键菜单字体
	GUICtrlSetFont($mnuDelete, 9, 400, 0, "微软雅黑")
	GUICtrlSetFont($mnuMoveUp, 9, 400, 0, "微软雅黑")
	GUICtrlSetFont($mnuMoveDown, 9, 400, 0, "微软雅黑")
	GUICtrlSetFont($mnuClearAll, 9, 400, 0, "微软雅黑")
	; ================================================

	; 重新加载已有的动作
	For $i = 0 To UBound($aActions) - 1
		Local $t = Round($aActions[$i][0], 0)
		Local $sAction = $aActions[$i][1]
		; 转换动作类型文本
		Switch $sAction
			Case "move", "移动鼠标"
				$sAction = GetLangText("ActionMove")
			Case "left_down", "左键按下"
				$sAction = GetLangText("ActionLBtnDown")
			Case "left_up", "左键松开"
				$sAction = GetLangText("ActionLBtnUp")
			Case "right_down", "右键按下"
				$sAction = GetLangText("ActionRBtnDown")
			Case "right_up", "右键松开"
				$sAction = GetLangText("ActionRBtnUp")
			Case "key_down", "按键按下"
				$sAction = GetLangText("ActionKeyDown")
			Case "key_up", "按键松开"
				$sAction = GetLangText("ActionKeyUp")
		EndSwitch
		GUICtrlCreateListViewItem($t & "|" & $sAction & "|" & $aActions[$i][2] & "|" & $aActions[$i][3], $List)
	Next

	; 更新状态栏
	Local $iCount = UBound($aActions)
	_GUICtrlStatusBar_SetText($hStatus, GetLangText("StatusReady"), 0)
	_GUICtrlStatusBar_SetText($hStatus, GetLangText("StatusActionCount") & $iCount & " ", 1)
EndFunc   ;==>SwitchLanguage

; ── GUI ────────────────────────────────────────────────────────
$hGUI = GUICreate(GetLangText("Title"), 740, 520, -1, -1, BitOR($WS_OVERLAPPEDWINDOW, $WS_CLIPCHILDREN))
GUISetBkColor(0xF5F6F5)  ; 非常浅的灰白

; 标题
$lblMain = GUICtrlCreateLabel(GetLangText("MainLabel"), 30, 15, 680, 40)
GUICtrlSetFont(-1, 16, $FW_BOLD, 0, "微软雅黑")
GUICtrlSetColor(-1, 0x2C3E50)  ; 深蓝灰

; 按钮区域 ── 使用更统一的风格
; 按钮区域 ── 前三个按钮宽度110，后三个宽度100
Local $btnW1 = 130, $btnW2 = 60, $btnH = 38, $btnY = 65, $gap = 10
$btnRecord = GUICtrlCreateButton(GetLangText("BtnRecord"), 30, $btnY, $btnW1, $btnH)
GUICtrlSetBkColor(-1, 0x27AE60)  ; 绿色
GUICtrlSetColor(-1, 0xFFFFFF)
GUICtrlSetFont(-1, 10, $FW_SEMIBOLD, 0, "微软雅黑")

$btnStop = GUICtrlCreateButton(GetLangText("BtnStop"), 30 + $btnW1 + $gap, $btnY, $btnW1, $btnH)
GUICtrlSetBkColor(-1, 0xE74C3C)  ; 红色
GUICtrlSetColor(-1, 0xFFFFFF)
GUICtrlSetFont(-1, 10, $FW_SEMIBOLD, 0, "微软雅黑")

$btnPlay = GUICtrlCreateButton(GetLangText("BtnPlay"), 30 + ($btnW1 + $gap) * 2, $btnY, $btnW1, $btnH)
GUICtrlSetBkColor(-1, 0x3498DB)  ; 蓝色
GUICtrlSetColor(-1, 0xFFFFFF)
GUICtrlSetFont(-1, 10, $FW_SEMIBOLD, 0, "微软雅黑")

$btnSave = GUICtrlCreateButton(GetLangText("BtnSave"), 30 + ($btnW1 + $gap) * 3, $btnY, $btnW2, $btnH)
GUICtrlSetBkColor(-1, 0x95A5A6)
GUICtrlSetColor(-1, 0xFFFFFF)
GUICtrlSetFont(-1, 10, 400, 0, "微软雅黑")

$btnLoad = GUICtrlCreateButton(GetLangText("BtnLoad"), 30 + ($btnW1 + $gap) * 3 + $btnW2 + $gap, $btnY, $btnW2, $btnH)
GUICtrlSetBkColor(-1, 0x95A5A6)
GUICtrlSetColor(-1, 0xFFFFFF)
GUICtrlSetFont(-1, 10, 400, 0, "微软雅黑")

$btnLang = GUICtrlCreateButton(GetLangText("BtnLang"), 30 + ($btnW1 + $gap) * 3 + ($btnW2 + $gap) * 2, $btnY, $btnW2, $btnH)
GUICtrlSetBkColor(-1, 0x8E44AD)  ; 紫色
GUICtrlSetColor(-1, 0xFFFFFF)
GUICtrlSetFont(-1, 10, 400, 0, "微软雅黑")

; 循环次数
$lblLoop = GUICtrlCreateLabel(GetLangText("LblLoop"), 30, 115, 80, 24)
GUICtrlSetFont(-1, 10, 400, 0, "微软雅黑")
GUICtrlSetColor(-1, 0x34495E)

$inputLoop = GUICtrlCreateInput("1", 110, 112, 60, 28)
GUICtrlSetFont(-1, 10, 400, 0, "Consolas")
GUICtrlSetBkColor(-1, 0xFFFFFF)

; 录制鼠标移动复选框
$chkRecordMove = GUICtrlCreateCheckbox(GetLangText("ChkRecordMove"), 200, 115, 160, 24)
GUICtrlSetFont(-1, 10, 400, 0, "微软雅黑")
GUICtrlSetColor(-1, 0x34495E)
GUICtrlSetState(-1, $GUI_UNCHECKED) ; 默认取消选中

; 插入延时按钮
$btnInsertDelay = GUICtrlCreateButton(GetLangText("BtnInsertDelay"), 380, 112, 160, 28)
GUICtrlSetFont(-1, 10, 400, 0, "微软雅黑")
GUICtrlSetBkColor(-1, 0xF39C12) ; 橙色
GUICtrlSetColor(-1, 0xFFFFFF)

; ListView
$List = GUICtrlCreateListView( _
		GetLangText("ColTime") & "|" & GetLangText("ColAction") & "|" & GetLangText("ColXKey") & "|" & GetLangText("ColY"), _
		30, 150, 680, 320, _
		BitOR($LVS_REPORT, $LVS_SINGLESEL, $LVS_SHOWSELALWAYS) _
		)
_GUICtrlListView_SetExtendedListViewStyle($List, BitOR($LVS_EX_FULLROWSELECT, $LVS_EX_GRIDLINES, $LVS_EX_DOUBLEBUFFER, $LVS_EX_FLATSB))
_GUICtrlListView_SetBkColor($List, 0xFCFCFC)
_GUICtrlListView_SetTextBkColor($List, 0xFCFCFC)
_GUICtrlListView_SetTextColor($List, 0x2C3E50)
_GUICtrlListView_SetColumnWidth($List, 0, 110)
_GUICtrlListView_SetColumnWidth($List, 1, 180)
_GUICtrlListView_SetColumnWidth($List, 2, 90)
_GUICtrlListView_SetColumnWidth($List, 3, 90)
GUICtrlSetFont($List, 10, 400, 0, "Consolas")

; 右键菜单
$hListContextMenu = GUICtrlCreateContextMenu($List)
$mnuDelete = GUICtrlCreateMenuItem(GetLangText("MenuDelete"), $hListContextMenu)
$mnuMoveUp = GUICtrlCreateMenuItem(GetLangText("MenuMoveUp"), $hListContextMenu)
$mnuMoveDown = GUICtrlCreateMenuItem(GetLangText("MenuMoveDown"), $hListContextMenu)
GUICtrlCreateMenuItem("", $hListContextMenu)
$mnuClearAll = GUICtrlCreateMenuItem(GetLangText("MenuClearAll"), $hListContextMenu)

; 设置右键菜单字体
GUICtrlSetFont($mnuDelete, 9, 400, 0, "微软雅黑")
GUICtrlSetFont($mnuMoveUp, 9, 400, 0, "微软雅黑")
GUICtrlSetFont($mnuMoveDown, 9, 400, 0, "微软雅黑")
GUICtrlSetFont($mnuClearAll, 9, 400, 0, "微软雅黑")

; 状态栏 ── 分两段
$hStatus = _GUICtrlStatusBar_Create($hGUI)
_GUICtrlStatusBar_SetSimple($hStatus, False)
; 设置状态栏分段宽度
Local $aPartsWidths[2] = [400, -1]
_GUICtrlStatusBar_SetParts($hStatus, $aPartsWidths)
_GUICtrlStatusBar_SetText($hStatus, GetLangText("StatusReady"), 0)
_GUICtrlStatusBar_SetText($hStatus, GetLangText("StatusActionCount") & "0 ", 1)

GUISetState()

HotKeySet("{F2}", "StartRecording")
HotKeySet("{F3}", "StopRecording")
HotKeySet("{F4}", "PlayMacro")

While 1
	$msg = GUIGetMsg(1)

	Switch $msg[0]
		Case $GUI_EVENT_CLOSE
			Exit

		Case $btnRecord
			StartRecording()

		Case $btnStop
			StopRecording()

		Case $btnPlay
			PlayMacro()

		Case $btnSave
			SaveMacro()

		Case $btnLoad
			LoadMacro()

		Case $btnLang
			SwitchLanguage()

		Case $mnuDelete
			DeleteSelectedItem()

		Case $mnuMoveUp
			MoveSelectedItem(-1)

		Case $mnuMoveDown
			MoveSelectedItem(1)

		Case $btnInsertDelay
			InsertDelay()

		Case $mnuClearAll
			If MsgBox(4 + 32 + 256, GetLangText("MsgConfirmClear"), GetLangText("MsgConfirmClearText")) = 6 Then
				ReDim $aActions[0][4]
				_GUICtrlListView_DeleteAllItems($List)
				_GUICtrlStatusBar_SetText($hStatus, GetLangText("StatusCleared"), 0)
				_GUICtrlStatusBar_SetText($hStatus, GetLangText("StatusActionCount") & "0 ", 1)
			EndIf
	EndSwitch

	; 快捷键
	If _IsPressed("2E") Then
		DeleteSelectedItem()
		Sleep(150)
	EndIf

	If _IsPressed("11") Then
		If _IsPressed("26") Then MoveSelectedItem(-1)
		Sleep(120)
		If _IsPressed("28") Then MoveSelectedItem(1)
		Sleep(120)
	EndIf

	Sleep(10)
WEnd

; ────────────────────────────────────────────────
; 功能函数
; ────────────────────────────────────────────────

Func StartRecording()
	If $bRecording Then Return
	ReDim $aActions[0][4]
	_GUICtrlListView_DeleteAllItems($List)
	For $i = 0 To 255
		$lastKey[$i] = 0
	Next
	$nStartTime = TimerInit()
	$bRecording = True
	AdlibRegister("CaptureMouse", 20)
	AdlibRegister("CaptureKeyboard", 20)
	_GUICtrlStatusBar_SetText($hStatus, GetLangText("StatusRecording"), 0)
	_GUICtrlStatusBar_SetText($hStatus, GetLangText("StatusActionCount") & "0 ", 1)
	MsgBox(64, GetLangText("MsgStartRecord"), GetLangText("MsgStartRecordText"))
EndFunc   ;==>StartRecording

Func StopRecording()
	If Not $bRecording Then Return
	$bRecording = False
	AdlibUnRegister("CaptureMouse")
	AdlibUnRegister("CaptureKeyboard")
	Local $cnt = UBound($aActions)
	_GUICtrlStatusBar_SetText($hStatus, GetLangText("StatusStopRecord") & $cnt & GetLangText("StatusStopRecord2"), 0)
	_GUICtrlStatusBar_SetText($hStatus, GetLangText("StatusActionCount") & $cnt, 1)
	MsgBox(64, GetLangText("MsgStopRecord"), GetLangText("MsgStopRecordText") & $cnt & GetLangText("MsgStopRecordText2"))
EndFunc   ;==>StopRecording

Func CaptureMouse()
	If Not $bRecording Then Return
	Local $pos = MouseGetPos()
	Local $x = $pos[0], $y = $pos[1]
	Local $left = _IsPressed("01"), $right = _IsPressed("02")

	; 只有选中“录制鼠标移动”时才记录移动
	If GUICtrlRead($chkRecordMove) = $GUI_CHECKED Then
		If $x <> $lastX Or $y <> $lastY Then
			AddAction("move", $x, $y)
			$lastX = $x
			$lastY = $y
		EndIf
	Else
		; 即使不记录移动，也要更新 lastX/lastY 以便后续点击位置准确
		$lastX = $x
		$lastY = $y
	EndIf

	If $left And Not $lastLeft Then AddAction("left_down", $x, $y)
	If Not $left And $lastLeft Then AddAction("left_up", $x, $y)
	If $right And Not $lastRight Then AddAction("right_down", $x, $y)
	If Not $right And $lastRight Then AddAction("right_up", $x, $y)

	$lastLeft = $left
	$lastRight = $right
EndFunc   ;==>CaptureMouse

Func InsertDelay()
	; 获取选中行索引
	Local $iSel = _GUICtrlListView_GetSelectedIndices($List)
	If $iSel = "" Or $iSel = -1 Then
		MsgBox(48, GetLangText("MsgNoActions"), GetLangText("MsgSelectRow"))
		Return
	EndIf
	Local $index = Number($iSel) ; 选中行的索引

	; 弹出输入框让用户输入延时毫秒数
	Local $sDelay = InputBox(GetLangText("DlgDelayTitle"), GetLangText("DlgDelayPrompt"), "1000")
	If @error Then Return
	Local $iDelay = Number($sDelay)
	If $iDelay < 1 Then $iDelay = 1000 ; 默认1秒

	; 计算插入位置：在选中行之后插入，所以新索引为 $index+1
	Local $newIndex = $index + 1

	; 在数组中插入新动作
	_ArrayInsert($aActions, $newIndex)
	$aActions[$newIndex][0] = TimerDiff($nStartTime) ; 使用当前相对时间？这里应该使用什么时间？
	; 为了保持时间顺序，建议使用选中行的时间加上一个微小增量，或者直接使用当前录制时间（如果正在录制则使用 TimerDiff）
	; 但插入延时通常在录制停止后手动添加，此时无录制时间。我们可设时间为上一行时间 + 1ms，或者直接使用0并在播放时按顺序执行。
	; 简单起见，我们设置时间为上一行时间+1（如果存在），否则为0
	If $newIndex > 0 Then
		$aActions[$newIndex][0] = $aActions[$newIndex - 1][0] + 1
	Else
		$aActions[$newIndex][0] = 0
	EndIf
	$aActions[$newIndex][1] = "delay"
	$aActions[$newIndex][2] = $iDelay
	$aActions[$newIndex][3] = 0

	; 在 ListView 中插入行
	Local $hListView = GUICtrlGetHandle($List)
	Local $dispTime = Round($aActions[$newIndex][0], 0)
	Local $sDispType = GetLangText("ActionDelay")
	Local $idx = _GUICtrlListView_InsertItem($hListView, $dispTime, $newIndex)
	_GUICtrlListView_AddSubItem($hListView, $idx, $sDispType, 1)
	_GUICtrlListView_AddSubItem($hListView, $idx, $iDelay, 2)
	_GUICtrlListView_AddSubItem($hListView, $idx, "0", 3)

	; 重新选中新插入的行
	_GUICtrlListView_SetItemSelected($List, $newIndex, True, True)
	_GUICtrlListView_EnsureVisible($List, $newIndex)

	; 更新状态栏动作数
	Local $cnt = UBound($aActions)
	_GUICtrlStatusBar_SetText($hStatus, GetLangText("StatusActionCount") & $cnt, 1)
EndFunc   ;==>InsertDelay

Func CaptureKeyboard()
	If Not $bRecording Then Return
	Static $aHex[256]
	If $aHex[0] = "" Then
		For $i = 0 To 255
			$aHex[$i] = Hex($i, 2)
		Next
	EndIf
	For $i = 1 To 255
		Local $pressed = _IsPressed($aHex[$i])
		If $pressed And Not $lastKey[$i] Then AddAction("key_down", $i, 0)
		If Not $pressed And $lastKey[$i] Then AddAction("key_up", $i, 0)
		$lastKey[$i] = $pressed
	Next
EndFunc   ;==>CaptureKeyboard

Func AddAction($sType, $x, $y)
	Local $time = TimerDiff($nStartTime)
	Local $n = UBound($aActions)
	ReDim $aActions[$n + 1][4]
	$aActions[$n][0] = $time
	$aActions[$n][1] = $sType ; 存储原始类型，方便后续处理
	$aActions[$n][2] = $x
	$aActions[$n][3] = $y

	Local $dispTime = Round($time, 0)
	Local $sDispType = ""

	; 根据语言转换显示文本
	Switch $sType
		Case "move"
			$sDispType = GetLangText("ActionMove")
		Case "left_down"
			$sDispType = GetLangText("ActionLBtnDown")
		Case "left_up"
			$sDispType = GetLangText("ActionLBtnUp")
		Case "right_down"
			$sDispType = GetLangText("ActionRBtnDown")
		Case "right_up"
			$sDispType = GetLangText("ActionRBtnUp")
		Case "key_down"
			$sDispType = GetLangText("ActionKeyDown")
		Case "key_up"
			$sDispType = GetLangText("ActionKeyUp")
		Case "delay"
			$sDispType = GetLangText("ActionDelay")
	EndSwitch

	GUICtrlCreateListViewItem($dispTime & "|" & $sDispType & "|" & $x & "|" & $y, $List)

	; 实时更新状态栏动作数
	_GUICtrlStatusBar_SetText($hStatus, GetLangText("StatusActionCount") & ($n + 1), 1)
EndFunc   ;==>AddAction

Func PlayMacro()
	If UBound($aActions) = 0 Then
		MsgBox(16, GetLangText("MsgNoActions"), GetLangText("MsgNoActionsText"))
		Return
	EndIf

	SwitchToEnglish()

	Local $loop = Number(GUICtrlRead($inputLoop))
	If $loop < 1 Then $loop = 1

	_GUICtrlStatusBar_SetText($hStatus, GetLangText("StatusPlaying"), 0)
	MsgBox(64, GetLangText("MsgStartPlay"), GetLangText("MsgStartPlayText"))

	For $k = 1 To $loop
		Local $start = TimerInit()
		For $i = 0 To UBound($aActions) - 1
			If _IsPressed("1B") Then
				_GUICtrlStatusBar_SetText($hStatus, GetLangText("StatusPlayStopped"), 0)
				MsgBox(64, GetLangText("MsgPlayStopped"), GetLangText("MsgPlayStoppedText"))
				Return
			EndIf

			Local $time = $aActions[$i][0]
			Local $type = $aActions[$i][1] ; 使用原始存储的类型
			Local $x = $aActions[$i][2]
			Local $y = $aActions[$i][3]

			Local $wait = $time - TimerDiff($start)
			If $wait > 0 Then Sleep($wait)

			; 使用原始类型执行动作
			Switch $type
				Case "move", "移动鼠标"
					MouseMove($x, $y, 0)
				Case "left_down", "左键按下"
					MouseMove($x, $y, 0)
					MouseDown("left")
				Case "left_up", "左键松开"
					MouseMove($x, $y, 0)
					MouseUp("left")
				Case "right_down", "右键按下"
					MouseMove($x, $y, 0)
					MouseDown("right")
				Case "right_up", "右键松开"
					MouseMove($x, $y, 0)
					MouseUp("right")
				Case "delay"
					Sleep($x) ; $x 为延时毫秒数
				Case "key_down", "按键按下"
					DllCall("user32.dll", "none", "keybd_event", "byte", $x, "byte", 0, "dword", 0, "ulong_ptr", 0)
				Case "key_up", "按键松开"
					DllCall("user32.dll", "none", "keybd_event", "byte", $x, "byte", 0, "dword", 2, "ulong_ptr", 0)
			EndSwitch
		Next
	Next

	_GUICtrlStatusBar_SetText($hStatus, GetLangText("StatusPlayComplete"), 0)
	MsgBox(64, GetLangText("MsgPlayComplete"), GetLangText("MsgPlayCompleteText"))
EndFunc   ;==>PlayMacro

Func SaveMacro()
	Local $file = FileSaveDialog(GetLangText("DlgSaveTitle"), "", GetLangText("DlgSaveTitle") & " (*.macro)", 2)
	If @error Then Return
	Local $h = FileOpen($file, 2)
	For $i = 0 To UBound($aActions) - 1
		; 保存原始类型，确保兼容性
		FileWriteLine($h, $aActions[$i][0] & "|" & $aActions[$i][1] & "|" & $aActions[$i][2] & "|" & $aActions[$i][3])
	Next
	FileClose($h)
	_GUICtrlStatusBar_SetText($hStatus, GetLangText("StatusSaved") & $file, 0)
EndFunc   ;==>SaveMacro

Func LoadMacro()
	Local $file = FileOpenDialog(GetLangText("DlgLoadTitle"), "", GetLangText("DlgLoadTitle") & " (*.macro)")
	If @error Then Return

	Local $lines
	_FileReadToArray($file, $lines)
	ReDim $aActions[0][4]
	_GUICtrlListView_DeleteAllItems($List)

	For $i = 1 To $lines[0]
		Local $p = StringSplit($lines[$i], "|", 2)
		If UBound($p) < 4 Then ContinueLoop
		Local $n = UBound($aActions)
		ReDim $aActions[$n + 1][4]
		$aActions[$n][0] = Number($p[0])
		$aActions[$n][1] = $p[1] ; 保留原始类型
		$aActions[$n][2] = $p[2]
		$aActions[$n][3] = $p[3]

		; 转换显示文本
		Local $sDispType = ""
		Switch $p[1]
			Case "move"
				$sDispType = GetLangText("ActionMove")
			Case "left_down"
				$sDispType = GetLangText("ActionLBtnDown")
			Case "left_up"
				$sDispType = GetLangText("ActionLBtnUp")
			Case "right_down"
				$sDispType = GetLangText("ActionRBtnDown")
			Case "right_up"
				$sDispType = GetLangText("ActionRBtnUp")
			Case "key_down"
				$sDispType = GetLangText("ActionKeyDown")
			Case "key_up"
				$sDispType = GetLangText("ActionKeyUp")
			Case Else
				$sDispType = $p[1]
		EndSwitch

		GUICtrlCreateListViewItem(Round($p[0], 0) & "|" & $sDispType & "|" & $p[2] & "|" & $p[3], $List)
	Next

	Local $cnt = UBound($aActions)
	_GUICtrlStatusBar_SetText($hStatus, GetLangText("StatusLoaded") & $cnt & GetLangText("StatusStopRecord2"), 0)
	_GUICtrlStatusBar_SetText($hStatus, GetLangText("StatusActionCount") & $cnt, 1)
EndFunc   ;==>LoadMacro

Func SwitchToEnglish()
	DllCall("user32.dll", "long", "LoadKeyboardLayout", "str", "00000409", "int", 1)
EndFunc   ;==>SwitchToEnglish

Func DeleteSelectedItem()
	Local $iSel = _GUICtrlListView_GetSelectedIndices($List)
	If $iSel = "" Or $iSel = -1 Then Return

	Local $index = Number($iSel)

	_ArrayDelete($aActions, $index)
	_GUICtrlListView_DeleteItem($List, $index)

	Local $count = UBound($aActions)
	If $index >= $count Then $index = $count - 1
	If $index >= 0 Then
		_GUICtrlListView_SetItemSelected($List, $index, True, True)
		_GUICtrlListView_EnsureVisible($List, $index)
	EndIf

	_GUICtrlStatusBar_SetText($hStatus, GetLangText("StatusDeleted") & $count & GetLangText("StatusStopRecord2"), 0)
	_GUICtrlStatusBar_SetText($hStatus, GetLangText("StatusActionCount") & $count, 1)
EndFunc   ;==>DeleteSelectedItem

Func MoveSelectedItem($direction)
	Local $iSel = _GUICtrlListView_GetSelectedIndices($List)
	If $iSel = "" Or $iSel = -1 Then Return

	Local $index = Number($iSel)
	Local $newIndex = $index + $direction

	If $newIndex < 0 Or $newIndex >= UBound($aActions) Then Return

	_ArraySwap($aActions, $index, $newIndex)

	_GUICtrlListView_DeleteAllItems($List)
	For $i = 0 To UBound($aActions) - 1
		Local $t = Round($aActions[$i][0], 0)
		Local $sType = $aActions[$i][1]

		; 转换显示文本
		Switch $sType
			Case "move"
				$sType = GetLangText("ActionMove")
			Case "left_down"
				$sType = GetLangText("ActionLBtnDown")
			Case "left_up"
				$sType = GetLangText("ActionLBtnUp")
			Case "right_down"
				$sType = GetLangText("ActionRBtnDown")
			Case "right_up"
				$sType = GetLangText("ActionRBtnUp")
			Case "key_down"
				$sType = GetLangText("ActionKeyDown")
			Case "key_up"
				$sType = GetLangText("ActionKeyUp")
		EndSwitch

		GUICtrlCreateListViewItem($t & "|" & $sType & "|" & $aActions[$i][2] & "|" & $aActions[$i][3], $List)
	Next

	_GUICtrlListView_SetItemSelected($List, $newIndex, True, True)
	_GUICtrlListView_EnsureVisible($List, $newIndex)

	_GUICtrlStatusBar_SetText($hStatus, GetLangText("StatusMoved") & ($newIndex + 1) & GetLangText("StatusStopRecord2"), 0)
EndFunc   ;==>MoveSelectedItem
