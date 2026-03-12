#Region ;**** Directives created by AutoIt3Wrapper_GUI ****
#AutoIt3Wrapper_Icon=..\..\Downloads\ic_mouse_128_28636.ico
#AutoIt3Wrapper_UseX64=y
#EndRegion ;**** Directives created by AutoIt3Wrapper_GUI ****
; AutoIt鼠标键盘录制和重播软件
; 版本: 3.6
; 作者: AutoIT Recorder
; 更新: 速度范围调整为0.1-3.0, 优化实际使用效果；增加录制/回放时自动切换英文输入法

#include <GUIConstantsEx.au3>
#include <WindowsConstants.au3>
#include <EditConstants.au3>
#include <ButtonConstants.au3>
#include <StaticConstants.au3>
#include <ComboConstants.au3>
#include <File.au3>
#include <Array.au3>
#include <Misc.au3>
#include <ListViewConstants.au3>

; 全局变量
Global $g_bIsRecording = False
Global $g_bIsPlaying = False
Global $g_aActions[0][6] ; [0]=类型, [1]=参数1, [2]=参数2, [3]=按键码, [4]=按键状态, [5]=延迟
Global $g_nLastTime = 0
Global $g_hGUI = 0
Global $g_hCmbRunMode
Global $g_hListView = 0
Global $g_hLabelStatus = 0
Global $g_nLoopCount = 1
Global $g_hInputLoopCount, $g_hCheckLoop, $g_hCmbPlayMode, $g_hInputSpeed, $g_hSliderSpeed
Global $g_hChkKeyboard, $g_hCmbMoveMode, $g_hInputThreshold, $g_hInputInterval
Global $g_hBtnSpeedSlow, $g_hBtnSpeedNormal, $g_hBtnSpeedFast, $g_hBtnSpeedVeryFast, $g_hLabelSpeedPreview, $g_hCmbSpeedPreset
Global $g_btnRecord, $g_btnStop, $g_btnPlay, $g_btnSave, $g_btnLoad, $g_btnClear
Global $g_btnMoveUp, $g_btnMoveDown, $g_btnDelete, $g_btnEditDelay, $g_btnInsertDelay
Global $g_hCmbMouseButtons, $g_hChkRecordKeyboard, $g_hChkRecordMouseMove
; 输入法相关全局变量
Global $g_hOriginalHKL_Record = 0 ; 录制前的输入法句柄
Global $g_hOriginalHKL_Play = 0   ; 回放前的输入法句柄

; 键盘监控列表（常用键的虚拟键码，包含修饰键）
Global $aKeysToMonitor = [0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, 0x38, 0x39, 0x41, 0x42, 0x43, 0x44, 0x45, 0x46, 0x47, 0x48, 0x49, 0x4A, 0x4B, 0x4C, 0x4D, 0x4E, 0x4F, 0x50, 0x51, 0x52, 0x53, 0x54, 0x55, 0x56, 0x57, 0x58, 0x59, 0x5A, 0x70, 0x71, 0x72, 0x73, 0x74, 0x75, 0x76, 0x77, 0x78, 0x79, 0x7A, 0x7B, 0x08, 0x09, 0x0D, 0x1B, 0x20, 0x25, 0x26, 0x27, 0x28, 0x2D, 0x2E, 0x5B, 0x5C, 0x5D, 0x10, 0xA0, 0xA1, 0x11, 0xA2, 0xA3, 0x12, 0xA4, 0xA5, 0x14, 0x90, 0x91]

; 按键名称映射（用于显示）
Global $aKeyNames[256]
$aKeyNames[0x08] = "Backspace"
$aKeyNames[0x09] = "Tab"
$aKeyNames[0x0D] = "Enter"
$aKeyNames[0x1B] = "Esc"
$aKeyNames[0x20] = "Space"
$aKeyNames[0x25] = "Left"
$aKeyNames[0x26] = "Up"
$aKeyNames[0x27] = "Right"
$aKeyNames[0x28] = "Down"
$aKeyNames[0x2D] = "Insert"
$aKeyNames[0x2E] = "Delete"
$aKeyNames[0x5B] = "LWin"
$aKeyNames[0x5C] = "RWin"
$aKeyNames[0x5D] = "Apps"
$aKeyNames[0x10] = "Shift"
$aKeyNames[0xA0] = "LShift"
$aKeyNames[0xA1] = "RShift"
$aKeyNames[0x11] = "Ctrl"
$aKeyNames[0xA2] = "LCtrl"
$aKeyNames[0xA3] = "RCtrl"
$aKeyNames[0x12] = "Alt"
$aKeyNames[0xA4] = "LAlt"
$aKeyNames[0xA5] = "RAlt"
$aKeyNames[0x14] = "CapsLock"
$aKeyNames[0x90] = "NumLock"
$aKeyNames[0x91] = "ScrollLock"
For $i = 0x30 To 0x39
	$aKeyNames[$i] = Chr($i)
Next
For $i = 0x41 To 0x5A
	$aKeyNames[$i] = Chr($i)
Next
For $i = 0x70 To 0x7B
	$aKeyNames[$i] = "F" & ($i - 0x70 + 1)
Next

; 切换到英文输入法（返回原输入法句柄）
Func _SetEnglishKeyboard()
    ; 获取当前输入法句柄（0 表示当前线程）
    Local $aResult = DllCall("user32.dll", "long", "GetKeyboardLayout", "long", 0)
    If @error Or Not IsArray($aResult) Then
        ; 获取失败，返回 0（后续不尝试恢复）
        Return 0
    EndIf
    Local $hOriginal = $aResult[0]

    ; 加载并激活美式英文键盘 (00000409)
    DllCall("user32.dll", "long", "LoadKeyboardLayout", "str", "00000409", "int", 1) ; KLF_ACTIVATE = 1
    If @error Then
        ; 加载失败，原句柄仍可尝试恢复（虽然可能未切换）
        Return $hOriginal
    EndIf

    ; 短暂延时确保切换完成
    Sleep(50)

    Return $hOriginal
EndFunc

; 恢复输入法
Func _RestoreKeyboardLayout($hOriginal)
    If $hOriginal = 0 Then Return

    ; 激活原布局（KLF_ACTIVATE = 1）
    DllCall("user32.dll", "long", "ActivateKeyboardLayout", "long", $hOriginal, "int", 1)
    Sleep(50)
EndFunc

; 创建GUI界面
Func CreateGUI()
	$g_hGUI = GUICreate("AutoIt 鼠标键盘录制器 v3.6", 900, 680)
	GUISetFont(9, 400, 0, "Microsoft YaHei")

	; ========== 顶部控制按钮区域 ==========
	Local $xBtn = 15, $yBtn = 10
	$g_btnRecord = GUICtrlCreateButton("● 开始录制 (F2)", $xBtn, $yBtn, 110, 35)
	GUICtrlSetTip(-1, "热键: F2 - 开始录制")
	GUICtrlSetBkColor(-1, 0x90EE90)

	$g_btnStop = GUICtrlCreateButton("■ 停止录制 (F3)", $xBtn + 120, $yBtn, 110, 35)
	GUICtrlSetTip(-1, "热键: F3 - 停止录制")
	GUICtrlSetBkColor(-1, 0xFFB6C1)
	GUICtrlSetState(-1, $GUI_DISABLE)

	$g_btnPlay = GUICtrlCreateButton("▶ 播放动作 (F4)", $xBtn + 240, $yBtn, 110, 35)
	GUICtrlSetTip(-1, "热键: F4 - 播放动作")
	GUICtrlSetBkColor(-1, 0x87CEEB)

	$g_btnSave = GUICtrlCreateButton("💾 保存动作", $xBtn + 460, $yBtn, 110, 35)
	GUICtrlSetBkColor(-1, 0xFFD700)
	GUICtrlSetFont(-1, 10, 800)

	$g_btnLoad = GUICtrlCreateButton("📂 加载动作", $xBtn + 580, $yBtn, 110, 35)
	GUICtrlSetBkColor(-1, 0xFFD700)
	GUICtrlSetFont(-1, 10, 700)

	$g_btnClear = GUICtrlCreateButton("🗑 清空列表", $xBtn + 700, $yBtn, 110, 35)
	GUICtrlSetBkColor(-1, 0xFF6347)
	GUICtrlSetFont(-1, 10, 800)

	; ========== 录制设置分组框 ==========
	Local $yGroup = 55
	GUICtrlCreateGroup("录制设置", 15, $yGroup, 470, 110)

	GUICtrlCreateLabel("鼠标按键:", 30, $yGroup + 25, 70, 20)
	$g_hCmbMouseButtons = GUICtrlCreateCombo("所有", 100, $yGroup + 23, 90, 21)
	GUICtrlSetData(-1, "左键|右键|中键|所有", "所有")

	GUICtrlCreateLabel("移动模式:", 200, $yGroup + 25, 70, 20)
	$g_hCmbMoveMode = GUICtrlCreateCombo("距离阈值", 270, $yGroup + 23, 80, 21)
	GUICtrlSetData(-1, "时间间隔", "距离阈值")

	GUICtrlCreateLabel("阈值:", 360, $yGroup + 25, 40, 20)
	$g_hInputThreshold = GUICtrlCreateInput("20", 400, $yGroup + 23, 55, 21)
	GUICtrlCreateLabel("px", 460, $yGroup + 25, 20, 20)

	$g_hInputInterval = GUICtrlCreateInput("50", 400, $yGroup + 23, 55, 21)
	GUICtrlSetState(-1, $GUI_HIDE)
	GUICtrlCreateLabel("ms", 460, $yGroup + 25, 20, 20)
	GUICtrlSetState(-1, $GUI_HIDE)

	GUICtrlCreateLabel("移动阈值:", 30, $yGroup + 55, 70, 20)
	$g_hChkRecordMouseMove = GUICtrlCreateCheckbox("录制鼠标移动", 100, $yGroup + 55, 110, 20)
	GUICtrlSetState(-1, $GUI_UNCHECKED)

	$g_hChkRecordKeyboard = GUICtrlCreateCheckbox("录制键盘", 220, $yGroup + 55, 100, 20)
	GUICtrlSetState(-1, $GUI_CHECKED)

	; 录制设置行4：运行模式
	GUICtrlCreateLabel("运行模式:", 30, 143, 70, 22)
	$g_hCmbRunMode = GUICtrlCreateCombo("", 100, 140, 90, 22)
	GUICtrlSetData(-1, "保持前台|最小化|隐藏", "保持前台")

	; ========== 回放设置分组框 ==========
	GUICtrlCreateGroup("回放设置", 490, $yGroup, 435, 110)

	GUICtrlCreateLabel("回放次数:", 495, $yGroup + 25, 70, 20)
	$g_hInputLoopCount = GUICtrlCreateInput("1", 555, $yGroup + 23, 55, 21)
	GUICtrlSetLimit(-1, 3)

	$g_hCheckLoop = GUICtrlCreateCheckbox("无限循环", 615, $yGroup + 25, 90, 20)

	GUICtrlCreateLabel("速度倍率:", 495, $yGroup + 55, 70, 20)
	$g_hInputSpeed = GUICtrlCreateInput("1.0", 555, $yGroup + 53, 55, 21)
	GUICtrlSetTip(-1, "0.1 ~ 3.0")

	GUICtrlCreateLabel("慢", 618, $yGroup + 55, 20, 20)
	$g_hSliderSpeed = GUICtrlCreateSlider(630, $yGroup + 53, 120, 21)
	GUICtrlSetLimit(-1, 100, 0)
	GUICtrlSetData(-1, 50)
	GUICtrlCreateLabel("快", 745, $yGroup + 55, 20, 20)

	GUICtrlCreateGroup("", -99, -99, 1, 1) ; 结束分组框

	; ========== 速度预设分组框 ==========
	Local $ySpeedGroup = 175
	GUICtrlCreateGroup("速度预设", 15, $ySpeedGroup, 870, 50)

	$g_hCmbSpeedPreset = GUICtrlCreateCombo("自定义", 30, $ySpeedGroup + 20, 130, 21)
	GUICtrlSetData(-1, "极慢 0.25x|慢速 0.5x|正常 1.0x|快速 1.5x|极快 2.0x|超快 3.0x", "正常 1.0x")

	$g_hBtnSpeedSlow = GUICtrlCreateButton("0.5x", 175, $ySpeedGroup + 18, 60, 25)
	GUICtrlSetTip(-1, "慢速播放 (0.5倍)")
	GUICtrlSetBkColor(-1, 0x87CEEB)

	$g_hBtnSpeedNormal = GUICtrlCreateButton("1.0x", 245, $ySpeedGroup + 18, 60, 25)
	GUICtrlSetTip(-1, "正常速度 (1.0倍)")
	GUICtrlSetBkColor(-1, 0x90EE90)

	$g_hBtnSpeedFast = GUICtrlCreateButton("1.5x", 315, $ySpeedGroup + 18, 60, 25)
	GUICtrlSetTip(-1, "快速播放 (1.5倍)")
	GUICtrlSetBkColor(-1, 0xFFB6C1)

	$g_hBtnSpeedVeryFast = GUICtrlCreateButton("2.0x", 385, $ySpeedGroup + 18, 60, 25)
	GUICtrlSetTip(-1, "极速播放 (2.0倍)")
	GUICtrlSetBkColor(-1, 0xFF6347)

	$g_hLabelSpeedPreview = GUICtrlCreateLabel("当前速度: 1.0x (正常)", 460, $ySpeedGroup + 20, 380, 21)
	GUICtrlSetColor(-1, 0x000080)
	GUICtrlSetFont(-1, 9, 600)

	GUICtrlCreateGroup("", -99, -99, 1, 1) ; 结束分组框

	; ========== 动作列表分组框 ==========
	Local $yListGroup = 240
	GUICtrlCreateGroup("动作列表", 15, $yListGroup, 700, 380)

	$g_hListView = GUICtrlCreateListView("#|类型|参数1|参数2|按键|状态|延迟(ms)", 30, $yListGroup + 20, 670, 350, BitOR($LVS_REPORT, $LVS_SHOWSELALWAYS))
	_GUICtrlListView_SetColumnWidth($g_hListView, 0, 40)
	_GUICtrlListView_SetColumnWidth($g_hListView, 1, 80)
	_GUICtrlListView_SetColumnWidth($g_hListView, 2, 75)
	_GUICtrlListView_SetColumnWidth($g_hListView, 3, 75)
	_GUICtrlListView_SetColumnWidth($g_hListView, 4, 60)
	_GUICtrlListView_SetColumnWidth($g_hListView, 5, 55)
	_GUICtrlListView_SetColumnWidth($g_hListView, 6, 80)
	GUICtrlSetBkColor(-1, 0xFFFFFF)

	GUICtrlCreateGroup("", -99, -99, 1, 1) ; 结束分组框

	; ========== 编辑操作分组框 ==========
	Local $yEditGroup = 240
	GUICtrlCreateGroup("编辑操作", 725, $yEditGroup, 160, 380)

	Local $btnEditY = $yEditGroup + 25
	$g_btnMoveUp = GUICtrlCreateButton("↑ 上移", 740, $btnEditY, 130, 35)
	GUICtrlSetTip(-1, "将选中动作向上移动")
	GUICtrlSetBkColor(-1, 0xADD8E6)

	$g_btnMoveDown = GUICtrlCreateButton("↓ 下移", 740, $btnEditY + 45, 130, 35)
	GUICtrlSetTip(-1, "将选中动作向下移动")
	GUICtrlSetBkColor(-1, 0xADD8E6)

	$g_btnEditDelay = GUICtrlCreateButton("✎ 修改延迟", 740, $btnEditY + 90, 130, 35)
	GUICtrlSetTip(-1, "修改选中动作的延迟时间")
	GUICtrlSetBkColor(-1, 0xFFD700)

	$g_btnInsertDelay = GUICtrlCreateButton("⏱ 插入延迟", 740, $btnEditY + 135, 130, 35)
	GUICtrlSetTip(-1, "在选中动作前插入一个等待")
	GUICtrlSetBkColor(-1, 0x90EE90)

	$g_btnDelete = GUICtrlCreateButton("× 删除", 740, $btnEditY + 180, 130, 35)
	GUICtrlSetTip(-1, "删除选中的动作")
	GUICtrlSetBkColor(-1, 0xFFB6C1)

	GUICtrlCreateGroup("", -99, -99, 1, 1) ; 结束分组框

	; ========== 状态栏 ==========
	$g_hLabelStatus = GUICtrlCreateLabel("状态: 就绪 | 动作数: 0", 15, 625, 870, 25)
	GUICtrlSetFont(-1, 9, 400)
	GUICtrlSetColor(-1, 0x000080)

	; ========== 热键说明 ==========
	Local $lblHotKeys = GUICtrlCreateLabel("热键: [F2]开始录制  [F3]停止录制  [F4]播放动作  [ESC]停止回放", 15, 645, 870, 20)
	GUICtrlSetFont(-1, 10, 400, 2)
	GUICtrlSetColor(-1, 0x808080)

	; 注册热键
	HotKeySet("{F2}", "StartRecording")
	HotKeySet("{F3}", "StopRecording")
	HotKeySet("{F4}", "PlayActions")
	HotKeySet("{ESC}", "StopPlayback")

	; 切换输入框显示
	GUIRegisterMsg($WM_COMMAND, "WM_COMMAND")

	GUISetState(@SW_SHOW)
EndFunc   ;==>CreateGUI

; 处理组合框切换事件
Func WM_COMMAND($hWnd, $iMsg, $wParam, $lParam)
	#forceref $hWnd, $iMsg, $lParam
	Local $nCode = BitShift($wParam, 16)
	If $nCode = $CBN_SELCHANGE Then
		Local $hCtl = $lParam
		If $hCtl = GUICtrlGetHandle($g_hCmbMoveMode) Then
			Local $sMode = GUICtrlRead($g_hCmbMoveMode)
			If $sMode = "距离阈值" Then
				GUICtrlSetState($g_hInputThreshold, $GUI_SHOW)
				GUICtrlSetState($g_hInputInterval, $GUI_HIDE)
			Else
				GUICtrlSetState($g_hInputThreshold, $GUI_HIDE)
				GUICtrlSetState($g_hInputInterval, $GUI_SHOW)
			EndIf
		ElseIf $hCtl = GUICtrlGetHandle($g_hCmbSpeedPreset) Then
			; 速度预设选择变化
			Local $sPreset = GUICtrlRead($g_hCmbSpeedPreset)
			If $sPreset <> "自定义" Then
				Local $aParts = StringSplit($sPreset, " ")
				If $aParts[0] >= 2 Then
					Local $fSpeed = Number(StringReplace($aParts[2], "x", ""))
					SetSpeedPreset($fSpeed)
				EndIf
			EndIf
		EndIf
	ElseIf $nCode = $EN_CHANGE Then
		Local $hCtl = $lParam
		If $hCtl = GUICtrlGetHandle($g_hInputSpeed) Then
			; 输入框变化时同步滑块和预览
			Local $fSpeed = Number(GUICtrlRead($g_hInputSpeed))
			If $fSpeed > 0 And $fSpeed <= 3 Then
				Local $nSliderPos = Int(($fSpeed - 0.1) / (3 - 0.1) * 100)
				GUICtrlSetData($g_hSliderSpeed, $nSliderPos)
				UpdateSpeedPreview($fSpeed)
			EndIf
		EndIf
	EndIf
EndFunc   ;==>WM_COMMAND

; 开始录制
Func StartRecording()
	If $g_bIsRecording Or $g_bIsPlaying Then Return

	; 重置静态变量（通过重新声明静态变量并赋值）
	#forcedef $nLastX, $nLastY, $nLastMouseLeft, $nLastMouseRight, $nLastMouseMiddle, $aLastKeyState
	Static $nLastX = -1, $nLastY = -1, $nLastMouseLeft = 0, $nLastMouseRight = 0, $nLastMouseMiddle = 0, $aLastKeyState[256] = [0]
	$nLastX = -1
	$nLastY = -1
	$nLastMouseLeft = 0
	$nLastMouseRight = 0
	$nLastMouseMiddle = 0
	For $i = 0 To 255
		$aLastKeyState[$i] = 0
	Next

	; 录制前切换到英文输入法并保存原状态
	$g_hOriginalHKL_Record = _SetEnglishKeyboard()

	$g_bIsRecording = True
	ReDim $g_aActions[0][6]
	$g_nLastTime = TimerInit()

	; 清空ListView
	GUICtrlSendMsg($g_hListView, 0x1009, 0, 0) ; LVM_DELETEALLITEMS
	UpdateStatus("正在录制...", True)
	UpdateButtonStates()

	; 开始捕获事件
	AdlibRegister("CaptureEvents", 10)
EndFunc   ;==>StartRecording

; 停止录制
Func StopRecording()
	If Not $g_bIsRecording Then Return
	$g_bIsRecording = False
	AdlibUnRegister("CaptureEvents")

	; 停止录制后恢复原输入法
	_RestoreKeyboardLayout($g_hOriginalHKL_Record)
	$g_hOriginalHKL_Record = 0

	UpdateStatus("录制完成", False)
	UpdateButtonStates()
EndFunc   ;==>StopRecording

; 捕获鼠标和键盘事件
Func CaptureEvents()
	If Not $g_bIsRecording Then Return

	; 静态变量（保留上一次状态）
	Static $nLastX = -1, $nLastY = -1, $nLastMouseLeft = 0, $nLastMouseRight = 0, $nLastMouseMiddle = 0
	Static $aLastKeyState[256] = [0]

	Local $nCurrentX = MouseGetPos(0)
	Local $nCurrentY = MouseGetPos(1)
	Local $bMouseLeft = _IsPressed(0x01)
	Local $bMouseRight = _IsPressed(0x02)
	Local $bMouseMiddle = _IsPressed(0x04)

	; 获取录制精度设置
	Local $sMoveMode = GUICtrlRead($g_hCmbMoveMode)
	Local $nThreshold = Number(GUICtrlRead($g_hInputThreshold))
	Local $nInterval = Number(GUICtrlRead($g_hInputInterval))
	If $nThreshold < 1 Then $nThreshold = 1
	If $nInterval < 10 Then $nInterval = 10

	; 检测鼠标移动（仅当启用录制鼠标移动时）
	If GUICtrlRead($g_hChkRecordMouseMove) = $GUI_CHECKED Then
		If $nCurrentX <> $nLastX Or $nCurrentY <> $nLastY Then
			Local $bRecordMove = False
			If $sMoveMode = "距离阈值" Then
				Local $nDistance = Sqrt(($nCurrentX - $nLastX) ^ 2 + ($nCurrentY - $nLastY) ^ 2)
				If $nDistance >= $nThreshold Then $bRecordMove = True
			Else ; 时间间隔模式
				Static $nLastMoveTime = TimerInit()
				If TimerDiff($nLastMoveTime) >= $nInterval Then
					$bRecordMove = True
					$nLastMoveTime = TimerInit()
				EndIf
			EndIf

			If $bRecordMove Then
				Local $nDelay = Round(TimerDiff($g_nLastTime))
				_AddAction("鼠标移动", $nCurrentX, $nCurrentY, 0, 0, $nDelay)
				$g_nLastTime = TimerInit()
				$nLastX = $nCurrentX
				$nLastY = $nCurrentY
			EndIf
		EndIf
	EndIf

	; 检测鼠标按键（根据用户选择）
	Local $sMouseButtons = GUICtrlRead($g_hCmbMouseButtons)
	If $sMouseButtons = "左键" Or $sMouseButtons = "所有" Then
		If $bMouseLeft <> $nLastMouseLeft Then
			Local $nDelay = Round(TimerDiff($g_nLastTime))
			_AddAction("鼠标按键", $nCurrentX, $nCurrentY, 0x01, $bMouseLeft ? "按下" : "释放", $nDelay)
			$g_nLastTime = TimerInit()
			$nLastMouseLeft = $bMouseLeft
		EndIf
	EndIf
	If $sMouseButtons = "右键" Or $sMouseButtons = "所有" Then
		If $bMouseRight <> $nLastMouseRight Then
			Local $nDelay = Round(TimerDiff($g_nLastTime))
			_AddAction("鼠标按键", $nCurrentX, $nCurrentY, 0x02, $bMouseRight ? "按下" : "释放", $nDelay)
			$g_nLastTime = TimerInit()
			$nLastMouseRight = $bMouseRight
		EndIf
	EndIf
	If $sMouseButtons = "中键" Or $sMouseButtons = "所有" Then
		If $bMouseMiddle <> $nLastMouseMiddle Then
			Local $nDelay = Round(TimerDiff($g_nLastTime))
			_AddAction("鼠标按键", $nCurrentX, $nCurrentY, 0x04, $bMouseMiddle ? "按下" : "释放", $nDelay)
			$g_nLastTime = TimerInit()
			$nLastMouseMiddle = $bMouseMiddle
		EndIf
	EndIf

	; 检测键盘按键（如果启用）
	If GUICtrlRead($g_hChkRecordKeyboard) = $GUI_CHECKED Then
		For $i = 0 To UBound($aKeysToMonitor) - 1
			Local $vKey = $aKeysToMonitor[$i]
			Local $bPressed = _IsPressed(Hex($vKey, 2))
			If $bPressed <> $aLastKeyState[$vKey] Then
				Local $nDelay = Round(TimerDiff($g_nLastTime))
				_AddAction("键盘按键", 0, 0, $vKey, $bPressed ? "按下" : "释放", $nDelay)
				$g_nLastTime = TimerInit()
				$aLastKeyState[$vKey] = $bPressed
			EndIf
		Next
	EndIf
EndFunc   ;==>CaptureEvents

; 添加动作到数组
Func _AddAction($sType, $nParam1, $nParam2, $nKeyCode, $sState, $nDelay)
	Local $nCount = UBound($g_aActions)
	ReDim $g_aActions[$nCount + 1][6]
	$g_aActions[$nCount][0] = $sType
	$g_aActions[$nCount][1] = $nParam1
	$g_aActions[$nCount][2] = $nParam2
	$g_aActions[$nCount][3] = $nKeyCode
	$g_aActions[$nCount][4] = $sState
	$g_aActions[$nCount][5] = $nDelay

	; 添加到ListView
	Local $sDisplayKey = ""
	If $sType = "键盘按键" Then
		$sDisplayKey = $aKeyNames[$nKeyCode]
		If $sDisplayKey = "" Then $sDisplayKey = "0x" & Hex($nKeyCode, 2)
	EndIf
	GUICtrlCreateListViewItem($nCount & "|" & $sType & "|" & $nParam1 & "|" & $nParam2 & "|" & $sDisplayKey & "|" & $sState & "|" & $nDelay, $g_hListView)

	; 滚动到最新项
	GUICtrlSendMsg($g_hListView, 0x1013, $nCount, 0) ; LVM_ENSUREVISIBLE

	UpdateStatus("正在录制... 动作数: " & ($nCount + 1), True)
EndFunc   ;==>_AddAction

; 播放动作
Func PlayActions()
	If $g_bIsRecording Or $g_bIsPlaying Then Return
	Local $nCount = UBound($g_aActions)
	If $nCount = 0 Then
		MsgBox(48, "提示", "没有录制的动作,请先录制!")
		Return
	EndIf

	; 回放前切换到英文输入法并保存原状态
	$g_hOriginalHKL_Play = _SetEnglishKeyboard()

	$g_bIsPlaying = True
	$g_nLoopCount = GUICtrlRead($g_hInputLoopCount)
	Local $bInfiniteLoop = GUICtrlRead($g_hCheckLoop) = $GUI_CHECKED
	If $bInfiniteLoop Then $g_nLoopCount = 999999  ; 无限循环设为超大值
	Local $fSpeed = Number(GUICtrlRead($g_hInputSpeed))
	If $fSpeed <= 0 Or $fSpeed > 10 Then $fSpeed = 1.0
	Local $sPlayMode = GUICtrlRead($g_hCmbRunMode)

	; 记录原始窗口状态
	Local $iOriginalState = WinGetState($g_hGUI)
	Local $bNeedRestore = False

	; 执行窗口行为（隐藏/最小化）
	Switch $sPlayMode
		Case "隐藏"
			GUISetState(@SW_HIDE, $g_hGUI)
			$bNeedRestore = True
		Case "最小化"
			GUISetState(@SW_MINIMIZE, $g_hGUI)
			$bNeedRestore = True
		Case "保持前台"
			$bNeedRestore = False
	EndSwitch

	UpdateStatus("正在回放...", False)
	For $nLoop = 1 To $g_nLoopCount
		If Not $g_bIsPlaying Then ExitLoop  ; 检测到停止指令则退出循环
		For $i = 0 To $nCount - 1
			If Not $g_bIsPlaying Then ExitLoop
			Local $sType = $g_aActions[$i][0]
			Local $nParam1 = $g_aActions[$i][1]
			Local $nParam2 = $g_aActions[$i][2]
			Local $nKeyCode = $g_aActions[$i][3]
			Local $sState = $g_aActions[$i][4]
			Local $nDelay = $g_aActions[$i][5]

			If $nDelay > 0 Then Sleep($nDelay / $fSpeed)
			Switch $sType
				Case "鼠标移动"
					MouseMove($nParam1, $nParam2, 0)
				Case "鼠标按键"
					MouseMove($nParam1, $nParam2, 0)
					Switch $nKeyCode
						Case 0x01
							If $sState = "按下" Then
								MouseDown("left")
							Else
								MouseUp("left")
							EndIf
						Case 0x02
							If $sState = "按下" Then
								MouseDown("right")
							Else
								MouseUp("right")
							EndIf
						Case 0x04
							If $sState = "按下" Then
								MouseDown("middle")
							Else
								MouseUp("middle")
							EndIf
					EndSwitch
				Case "键盘按键"
					If $sState = "按下" Then
						_KeyDown($nKeyCode)
					Else
						_KeyUp($nKeyCode)
					EndIf
				Case "延迟"
					Sleep($nDelay / $fSpeed)  ; 支持延迟动作的速度缩放
			EndSwitch
		Next
	Next

	; 恢复窗口（如果需要）
	If $bNeedRestore Then
		If BitAND($iOriginalState, 2) Then  ; 原本是激活状态
			GUISetState(@SW_SHOW, $g_hGUI)
		Else
			GUISetState(@SW_SHOW, $g_hGUI)
		EndIf
	EndIf

	; 回放结束后恢复原输入法
	_RestoreKeyboardLayout($g_hOriginalHKL_Play)
;~ 	$g_hOriginalHKL_Play = 0

	$g_bIsPlaying = False
	UpdateStatus("回放完成", False)
	MsgBox(0,"回放完成","成功执行所有回放动作！")
EndFunc   ;==>PlayActions

; 模拟按键按下（使用WinAPI）
Func _KeyDown($vKey)
	DllCall("user32.dll", "int", "keybd_event", "byte", $vKey, "byte", 0, "int", 0, "int", 0)
EndFunc   ;==>_KeyDown

Func _KeyUp($vKey)
	DllCall("user32.dll", "int", "keybd_event", "byte", $vKey, "byte", 0, "int", 2, "int", 0) ; KEYEVENTF_KEYUP = 2
EndFunc   ;==>_KeyUp

; 停止回放
Func StopPlayback()
	If $g_bIsPlaying Then
		$g_bIsPlaying = False
		; 手动停止时立即恢复界面
		GUISetState(@SW_SHOW, $g_hGUI)
		_RestoreKeyboardLayout($g_hOriginalHKL_Play)
		$g_hOriginalHKL_Play = 0
		UpdateStatus("回放已停止", False)
	EndIf
EndFunc   ;==>StopPlayback

; 保存动作到文件
Func SaveActions()
	Local $nCount = UBound($g_aActions)
	If $nCount = 0 Then
		MsgBox(48, "提示", "没有可保存的动作!")
		Return
	EndIf

	Local $sFile = FileSaveDialog("保存动作", @ScriptDir, "文本文件 (*.txt)|所有文件 (*.*)", 18, "actions.txt")
	If @error Then Return

	Local $hFile = FileOpen($sFile, 2 + 256) ; 覆盖 + UTF8
	If $hFile = -1 Then
		MsgBox(16, "错误", "无法创建文件!")
		Return
	EndIf

	FileWriteLine($hFile, "# AutoIt 鼠标键盘录制器 v3.1 - 动作记录文件")
	FileWriteLine($hFile, "# 格式: 类型|参数1|参数2|按键码|按键状态|延迟(ms)")
	FileWriteLine($hFile, "# 创建时间: " & @YEAR & "-" & @MON & "-" & @MDAY & " " & @HOUR & ":" & @MIN & ":" & @SEC)
	FileWriteLine($hFile, "# 屏幕分辨率: " & @DesktopWidth & "x" & @DesktopHeight)
	FileWriteLine($hFile, "")

	For $i = 0 To $nCount - 1
		FileWriteLine($hFile, $g_aActions[$i][0] & "|" & $g_aActions[$i][1] & "|" & $g_aActions[$i][2] & "|" & $g_aActions[$i][3] & "|" & $g_aActions[$i][4] & "|" & $g_aActions[$i][5])
	Next

	FileClose($hFile)
	MsgBox(64, "成功", "已保存 " & $nCount & " 个动作到:" & @CRLF & $sFile)
EndFunc   ;==>SaveActions

; 从文件加载动作
Func LoadActions()
	Local $sFile = FileOpenDialog("加载动作", @ScriptDir, "文本文件 (*.txt)|所有文件 (*.*)", 1)
	If @error Then Return

	Local $hFile = FileOpen($sFile, 256) ; UTF8
	If $hFile = -1 Then
		MsgBox(16, "错误", "无法打开文件!")
		Return
	EndIf

	; 清空现有动作
	ReDim $g_aActions[0][6]
	GUICtrlSendMsg($g_hListView, 0x1009, 0, 0) ; LVM_DELETEALLITEMS

	Local $nCount = 0
	While 1
		Local $sLine = FileReadLine($hFile)
		If @error = -1 Then ExitLoop

		; 跳过注释和空行
		If StringLeft($sLine, 1) = "#" Or StringStripWS($sLine, 8) = "" Then ContinueLoop

		; 解析动作（兼容旧版本）
		Local $aParts = StringSplit($sLine, "|")
		If $aParts[0] >= 6 Then
			ReDim $g_aActions[$nCount + 1][6]
			$g_aActions[$nCount][0] = $aParts[1]
			$g_aActions[$nCount][1] = Number($aParts[2])
			$g_aActions[$nCount][2] = Number($aParts[3])
			$g_aActions[$nCount][3] = Number($aParts[4])
			$g_aActions[$nCount][4] = $aParts[5]
			$g_aActions[$nCount][5] = Number($aParts[6])
			$nCount += 1
		EndIf
	WEnd

	FileClose($hFile)

	RefreshListView()
	UpdateStatus("加载完成", False)
	MsgBox(64, "成功", "已加载 " & $nCount & " 个动作!")
EndFunc   ;==>LoadActions

; 清空列表
Func ClearActions()
	If MsgBox(292, "确认", "确定要清空所有动作吗?") = 6 Then
		ReDim $g_aActions[0][6]
		GUICtrlSendMsg($g_hListView, 0x1009, 0, 0)
		UpdateStatus("列表已清空", False)
		UpdateButtonStates()
	EndIf
EndFunc   ;==>ClearActions

; 上移动作
Func MoveActionUp()
	Local $nSelectedIndex = _GUICtrlListView_GetSelectedIndices($g_hListView)
	If $nSelectedIndex = "" Or $nSelectedIndex = 0 Then Return

	Local $nIndex = Number($nSelectedIndex)
	Local $nCount = UBound($g_aActions)

	; 交换数组元素
	Local $aTemp = $g_aActions[$nIndex]
	$g_aActions[$nIndex] = $g_aActions[$nIndex - 1]
	$g_aActions[$nIndex - 1] = $aTemp

	RefreshListView()
	_GUICtrlListView_SetItemSelected($g_hListView, $nIndex - 1) ; 选中移动后的项
EndFunc   ;==>MoveActionUp

; 下移动作
Func MoveActionDown()
	Local $nSelectedIndex = _GUICtrlListView_GetSelectedIndices($g_hListView)
	If $nSelectedIndex = "" Then Return

	Local $nIndex = Number($nSelectedIndex)
	Local $nCount = UBound($g_aActions)

	If $nIndex >= $nCount - 1 Then Return

	; 交换数组元素
	Local $aTemp = $g_aActions[$nIndex]
	$g_aActions[$nIndex] = $g_aActions[$nIndex + 1]
	$g_aActions[$nIndex + 1] = $aTemp

	RefreshListView()
	_GUICtrlListView_SetItemSelected($g_hListView, $nIndex + 1)
EndFunc   ;==>MoveActionDown

; 删除动作
Func DeleteAction()
	Local $nSelectedIndex = _GUICtrlListView_GetSelectedIndices($g_hListView)
	If $nSelectedIndex = "" Then
		MsgBox(48, "提示", "请先选择要删除的动作!")
		Return
	EndIf

	Local $nIndex = Number($nSelectedIndex)

	If MsgBox(292, "确认", "确定要删除第 " & ($nIndex + 1) & " 个动作吗?") = 6 Then
		Local $nCount = UBound($g_aActions)

		; 删除数组元素：从 $nIndex 开始，将后面的元素向前移动
		For $i = $nIndex To $nCount - 2
			For $j = 0 To 5
				$g_aActions[$i][$j] = $g_aActions[$i + 1][$j]
			Next
		Next

		ReDim $g_aActions[$nCount - 1][6]

		RefreshListView()
		; 尝试选中下一项，如果删除的是最后一项则选中前一项
		If $nIndex < $nCount - 1 Then
			_GUICtrlListView_SetItemSelected($g_hListView, $nIndex)
		ElseIf $nCount > 1 Then
			_GUICtrlListView_SetItemSelected($g_hListView, $nIndex - 1)
		EndIf
		UpdateStatus("已删除动作", False)
		UpdateButtonStates()
	EndIf
EndFunc   ;==>DeleteAction

; 修改延迟时间
Func EditActionDelay()
	Local $nSelectedIndex = _GUICtrlListView_GetSelectedIndices($g_hListView)
	If $nSelectedIndex = "" Then
		MsgBox(48, "提示", "请先选择要修改的动作!")
		Return
	EndIf

	Local $nIndex = Number($nSelectedIndex)
	Local $nCurrentDelay = $g_aActions[$nIndex][5]

	Local $hEditGUI = GUICreate("修改延迟时间", 350, 200, -1, -1, -1, $WS_EX_TOPMOST)
	GUISetFont(10, 400, 0, "Microsoft YaHei")

	GUICtrlCreateLabel("当前延迟: " & $nCurrentDelay & " ms", 20, 20, 310, 25)
	GUICtrlSetFont(-1, 10, 600)

	GUICtrlCreateLabel("新延迟 (毫秒, 0-60000):", 20, 60, 180, 25)
	Local $hInputDelay = GUICtrlCreateInput($nCurrentDelay, 200, 58, 100, 25, $ES_NUMBER)
	GUICtrlSetLimit(-1, 5)
	GUICtrlSetState(-1, $GUI_FOCUS)

	Local $btnOK = GUICtrlCreateButton("确定", 60, 110, 100, 35)
	GUICtrlSetBkColor(-1, 0x90EE90)
	Local $btnCancel = GUICtrlCreateButton("取消", 180, 110, 100, 35)
	GUICtrlSetBkColor(-1, 0xFFB6C1)

	GUISetState(@SW_SHOW)

	While 1
		Local $nMsg = GUIGetMsg()
		Switch $nMsg
			Case $GUI_EVENT_CLOSE, $btnCancel
				GUIDelete($hEditGUI)
				Return
			Case $btnOK
				Local $nNewDelay = Number(GUICtrlRead($hInputDelay))
				If $nNewDelay < 0 Or $nNewDelay > 60000 Then
					MsgBox(48, "错误", "延迟必须在0-60000之间!")
				Else
					$g_aActions[$nIndex][5] = $nNewDelay
					RefreshListView()
					_GUICtrlListView_SetItemSelected($g_hListView, $nIndex)
					UpdateStatus("延迟已更新", False)
					GUIDelete($hEditGUI)
					Return
				EndIf
		EndSwitch
	WEnd
EndFunc   ;==>EditActionDelay

; 插入延迟动作
Func InsertDelay()
	Local $nSelectedIndex = _GUICtrlListView_GetSelectedIndices($g_hListView)
	If $nSelectedIndex = "" Then
		MsgBox(48, "提示", "请先选择一个插入位置!")
		Return
	EndIf

	Local $nIndex = Number($nSelectedIndex)
	Local $hEditGUI = GUICreate("插入延迟", 300, 180, -1, -1, -1, $WS_EX_TOPMOST)
	GUISetFont(10)

	GUICtrlCreateLabel("延迟时间 (毫秒):", 20, 30, 120, 25)
	Local $hInputDelay = GUICtrlCreateInput("1000", 140, 28, 100, 25, $ES_NUMBER)
	GUICtrlSetLimit(-1, 5)

	Local $btnOK = GUICtrlCreateButton("确定", 50, 90, 80, 35)
	Local $btnCancel = GUICtrlCreateButton("取消", 150, 90, 80, 35)

	GUISetState(@SW_SHOW)

	While 1
		Local $nMsg = GUIGetMsg()
		Switch $nMsg
			Case $GUI_EVENT_CLOSE, $btnCancel
				GUIDelete($hEditGUI)
				Return
			Case $btnOK
				Local $nDelay = Number(GUICtrlRead($hInputDelay))
				If $nDelay < 0 Or $nDelay > 60000 Then
					MsgBox(48, "错误", "延迟必须在0-60000之间!")
				Else
					; 插入新动作（类型为"延迟"）
					Local $nCount = UBound($g_aActions)
					ReDim $g_aActions[$nCount + 1][6]

					; 将 $nIndex 及之后的元素向后移动一位
					For $i = $nCount To $nIndex + 1 Step -1
						For $j = 0 To 5
							$g_aActions[$i][$j] = $g_aActions[$i - 1][$j]
						Next
					Next

					; 设置新插入的动作
					$g_aActions[$nIndex][0] = "延迟"
					$g_aActions[$nIndex][1] = 0
					$g_aActions[$nIndex][2] = 0
					$g_aActions[$nIndex][3] = 0
					$g_aActions[$nIndex][4] = ""
					$g_aActions[$nIndex][5] = $nDelay

					RefreshListView()
					_GUICtrlListView_SetItemSelected($g_hListView, $nIndex)
					UpdateStatus("已插入延迟", False)
					GUIDelete($hEditGUI)
					Return
				EndIf
		EndSwitch
	WEnd
EndFunc   ;==>InsertDelay

; 刷新ListView
Func RefreshListView()
	GUICtrlSendMsg($g_hListView, 0x1009, 0, 0) ; 删除所有项

	Local $nCount = UBound($g_aActions)
	For $i = 0 To $nCount - 1
		Local $sDisplayKey = ""
		If $g_aActions[$i][0] = "键盘按键" Then
			$sDisplayKey = $aKeyNames[$g_aActions[$i][3]]
			If $sDisplayKey = "" Then $sDisplayKey = "0x" & Hex($g_aActions[$i][3], 2)
		EndIf
		GUICtrlCreateListViewItem($i & "|" & $g_aActions[$i][0] & "|" & $g_aActions[$i][1] & "|" & $g_aActions[$i][2] & "|" & $sDisplayKey & "|" & $g_aActions[$i][4] & "|" & $g_aActions[$i][5], $g_hListView)
	Next
	UpdateButtonStates()
EndFunc   ;==>RefreshListView

; 获取ListView第一个选中项的索引
Func _GUICtrlListView_GetSelectedIndices($hListView)
	Local $nCount = _GUICtrlListView_GetItemCount($hListView)
	For $i = 0 To $nCount - 1
		If _GUICtrlListView_GetItemSelected($hListView, $i) Then Return $i
	Next
	Return ""
EndFunc   ;==>_GUICtrlListView_GetSelectedIndices

; 获取ListView项目数
Func _GUICtrlListView_GetItemCount($hListView)
	Return GUICtrlSendMsg($hListView, 0x1004, 0, 0) ; LVM_GETITEMCOUNT
EndFunc   ;==>_GUICtrlListView_GetItemCount

; 检查项目是否选中
Func _GUICtrlListView_GetItemSelected($hListView, $nIndex)
	Local $tItem = DllStructCreate("uint Mask;int Item;int SubItem;uint State;uint StateMask;ptr Text;int TextMax;int Image;lparam Param")
	DllStructSetData($tItem, "Mask", 0x0008) ; LVIF_STATE
	DllStructSetData($tItem, "Item", $nIndex)
	DllStructSetData($tItem, "StateMask", 0x0002) ; LVIS_SELECTED
	GUICtrlSendMsg($hListView, 0x1005, 0, DllStructGetPtr($tItem)) ; LVM_GETITEM
	Return BitAND(DllStructGetData($tItem, "State"), 0x0002) = 0x0002
EndFunc   ;==>_GUICtrlListView_GetItemSelected

; 设置项目选中
Func _GUICtrlListView_SetItemSelected($hListView, $nIndex)
	Local $tItem = DllStructCreate("uint Mask;int Item;int SubItem;uint State;uint StateMask;ptr Text;int TextMax;int Image;lparam Param")
	DllStructSetData($tItem, "Mask", 0x0008)
	DllStructSetData($tItem, "Item", $nIndex)
	DllStructSetData($tItem, "StateMask", 0x0002)
	DllStructSetData($tItem, "State", 0x0002) ; LVIS_SELECTED
	GUICtrlSendMsg($hListView, 0x1006, 0, DllStructGetPtr($tItem)) ; LVM_SETITEM
EndFunc   ;==>_GUICtrlListView_SetItemSelected

; 设置列宽（辅助函数）
Func _GUICtrlListView_SetColumnWidth($hListView, $iCol, $iWidth)
	GUICtrlSendMsg($hListView, $LVM_SETCOLUMNWIDTH, $iCol, $iWidth)
EndFunc   ;==>_GUICtrlListView_SetColumnWidth

; 更新状态栏
Func UpdateStatus($sStatus, $bRecording)
	Local $nCount = UBound($g_aActions)
	If $bRecording Then
		GUICtrlSetData($g_hLabelStatus, "状态: " & $sStatus & " | 录制动作数: " & $nCount)
	Else
		GUICtrlSetData($g_hLabelStatus, "状态: " & $sStatus & " | 动作数: " & $nCount)
	EndIf
EndFunc   ;==>UpdateStatus

; 更新按钮状态
Func UpdateButtonStates()
	Local $nCount = UBound($g_aActions)

	If $g_bIsRecording Then
		GUICtrlSetState($g_btnRecord, $GUI_DISABLE)
		GUICtrlSetState($g_btnStop, $GUI_ENABLE)
		GUICtrlSetState($g_btnPlay, $GUI_DISABLE)
		GUICtrlSetState($g_btnSave, $GUI_DISABLE)
		GUICtrlSetState($g_btnLoad, $GUI_ENABLE)    ; 录制中也允许加载
		GUICtrlSetState($g_btnClear, $GUI_DISABLE)
		; 编辑按钮全部禁用
		GUICtrlSetState($g_btnMoveUp, $GUI_DISABLE)
		GUICtrlSetState($g_btnMoveDown, $GUI_DISABLE)
		GUICtrlSetState($g_btnDelete, $GUI_DISABLE)
		GUICtrlSetState($g_btnEditDelay, $GUI_DISABLE)
		GUICtrlSetState($g_btnInsertDelay, $GUI_DISABLE)
	Else
		GUICtrlSetState($g_btnRecord, $GUI_ENABLE)
		GUICtrlSetState($g_btnStop, $GUI_DISABLE)

		GUICtrlSetState($g_btnLoad, $GUI_ENABLE)            ; 永远允许加载
		If $nCount > 0 Then
			GUICtrlSetState($g_btnPlay, $GUI_ENABLE)
			GUICtrlSetState($g_btnSave, $GUI_ENABLE)
			GUICtrlSetState($g_btnClear, $GUI_ENABLE)
			GUICtrlSetState($g_btnMoveUp, $GUI_ENABLE)
			GUICtrlSetState($g_btnMoveDown, $GUI_ENABLE)
			GUICtrlSetState($g_btnDelete, $GUI_ENABLE)
			GUICtrlSetState($g_btnEditDelay, $GUI_ENABLE)
			GUICtrlSetState($g_btnInsertDelay, $GUI_ENABLE)
		Else
			GUICtrlSetState($g_btnPlay, $GUI_DISABLE)
			GUICtrlSetState($g_btnSave, $GUI_DISABLE)
			GUICtrlSetState($g_btnClear, $GUI_DISABLE)
			GUICtrlSetState($g_btnMoveUp, $GUI_DISABLE)
			GUICtrlSetState($g_btnMoveDown, $GUI_DISABLE)
			GUICtrlSetState($g_btnDelete, $GUI_DISABLE)
			GUICtrlSetState($g_btnEditDelay, $GUI_DISABLE)
			GUICtrlSetState($g_btnInsertDelay, $GUI_DISABLE)
		EndIf
	EndIf

EndFunc   ;==>UpdateButtonStates

; 设置速度预设
Func SetSpeedPreset($fSpeed)
	GUICtrlSetData($g_hInputSpeed, StringFormat("%.1f", $fSpeed))
	Local $nSliderPos = Int(($fSpeed - 0.1) / (3 - 0.1) * 100)
	GUICtrlSetData($g_hSliderSpeed, $nSliderPos)

	; 更新实时速度预览
	UpdateSpeedPreview($fSpeed)
EndFunc   ;==>SetSpeedPreset

; 更新速度预览
Func UpdateSpeedPreview($fSpeed)
	; 显示速度提示
	Local $sSpeedDesc = ""
	Local $nColor = 0x000080 ; 默认蓝色
	Local $sPresetName = "自定义"

	Switch $fSpeed
		Case 0.25
			$sSpeedDesc = "极慢"
			$sPresetName = "极慢 0.25x"
			$nColor = 0x1E90FF ; 道奇蓝
		Case 0.5
			$sSpeedDesc = "慢速"
			$sPresetName = "慢速 0.5x"
			$nColor = 0x4682B4 ; 钢蓝
		Case 1.0
			$sSpeedDesc = "正常"
			$sPresetName = "正常 1.0x"
			$nColor = 0x32CD32 ; 酸橙绿
		Case 1.5
			$sSpeedDesc = "快速"
			$sPresetName = "快速 1.5x"
			$nColor = 0xFFA500 ; 橙色
		Case 2.0
			$sSpeedDesc = "极快"
			$sPresetName = "极快 2.0x"
			$nColor = 0xFF4500 ; 橙红色
		Case 3.0
			$sSpeedDesc = "超快"
			$sPresetName = "超快 3.0x"
			$nColor = 0xFF0000 ; 红色
		Case Else
			; 自定义速度，根据范围确定描述
			If $fSpeed < 0.25 Then
				$sSpeedDesc = "极慢"
				$nColor = 0x1E90FF
			ElseIf $fSpeed < 0.75 Then
				$sSpeedDesc = "慢速"
				$nColor = 0x4682B4
			ElseIf $fSpeed < 1.25 Then
				$sSpeedDesc = "正常"
				$nColor = 0x32CD32
			ElseIf $fSpeed < 1.75 Then
				$sSpeedDesc = "快速"
				$nColor = 0xFFA500
			ElseIf $fSpeed < 2.5 Then
				$sSpeedDesc = "极快"
				$nColor = 0xFF4500
			Else
				$sSpeedDesc = "超快"
				$nColor = 0xFF0000
			EndIf
	EndSwitch

	; 更新速度预设下拉菜单
	GUICtrlSetData($g_hCmbSpeedPreset, $sPresetName)

	; 更新速度预览标签
	GUICtrlSetData($g_hLabelSpeedPreview, "当前速度: " & StringFormat("%.1f", $fSpeed) & "x (" & $sSpeedDesc & ")")
	GUICtrlSetColor($g_hLabelSpeedPreview, $nColor)

	; 在状态栏显示速度信息
	Local $nCount = UBound($g_aActions)
	If Not $g_bIsRecording And Not $g_bIsPlaying Then
		GUICtrlSetData($g_hLabelStatus, "状态: 速度已设为: " & $sSpeedDesc & " (" & $fSpeed & "x) | 动作数: " & $nCount)
	EndIf
EndFunc   ;==>UpdateSpeedPreview

; 主函数
Func Main()
	CreateGUI()
	UpdateButtonStates()

	While 1
		Local $nMsg = GUIGetMsg()
		Switch $nMsg
			Case $GUI_EVENT_CLOSE
				ExitLoop
			Case $g_btnRecord
				StartRecording()
				UpdateButtonStates()
			Case $g_btnStop
				StopRecording()
				UpdateButtonStates()
			Case $g_btnPlay
				PlayActions()
			Case $g_btnSave
				SaveActions()
			Case $g_btnLoad
				LoadActions()
				UpdateButtonStates()
			Case $g_btnClear
				ClearActions()
				UpdateButtonStates()
			Case $g_btnMoveUp
				MoveActionUp()
			Case $g_btnMoveDown
				MoveActionDown()
			Case $g_btnDelete
				DeleteAction()
				UpdateButtonStates()
			Case $g_btnEditDelay
				EditActionDelay()
			Case $g_btnInsertDelay
				InsertDelay()
			Case $g_hSliderSpeed
				; 滑块变化时同步输入框和预览
				Local $nSliderPos = GUICtrlRead($g_hSliderSpeed)
				Local $fSpeed = 0.1 + ($nSliderPos / 100) * (3 - 0.1)
				GUICtrlSetData($g_hInputSpeed, StringFormat("%.1f", $fSpeed))
				UpdateSpeedPreview($fSpeed)
			Case $g_hBtnSpeedSlow
				; 设置慢速 (0.5x)
				SetSpeedPreset(0.5)
			Case $g_hBtnSpeedNormal
				; 设置正常速度 (1.0x)
				SetSpeedPreset(1.0)
			Case $g_hBtnSpeedFast
				; 设置快速 (1.5x)
				SetSpeedPreset(1.5)
			Case $g_hBtnSpeedVeryFast
				; 设置极速 (2.0x)
				SetSpeedPreset(2.0)
		EndSwitch
	WEnd

	; 清理热键
	HotKeySet("{F2}")
	HotKeySet("{F3}")
	HotKeySet("{F4}")
	HotKeySet("{ESC}")
EndFunc   ;==>Main

; 启动程序
Main()
