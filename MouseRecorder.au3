#Region ;**** Directives created by AutoIt3Wrapper_GUI ****
#AutoIt3Wrapper_Icon=..\..\Downloads\ic_mouse_128_28636.ico
#AutoIt3Wrapper_UseX64=y
#EndRegion ;**** Directives created by AutoIt3Wrapper_GUI ****
; AutoIt鼠标键盘录制和重播软件
; 版本: 3.7 (双语版)
; 作者: AutoIT Recorder
; 更新: 增加中英双语切换支持，优化英文界面按钮显示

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

; ==================== 语言设置 ====================
Global $g_Lang = "CN" ; 默认中文，可选 "CN" 或 "EN"

; 语言字符串数组 [中文, 英文] - 需要足够大以容纳所有字符串
Global $g_aLang_Strings[250][2]

; 初始化语言字符串
Func InitLanguageStrings()
    ; 窗口标题
    $g_aLang_Strings[0][0] = "AutoIt 鼠标键盘录制器 v3.7"
    $g_aLang_Strings[0][1] = "AutoIt Mouse&Keyboard Recorder v3.7"

    ; 顶部按钮
    $g_aLang_Strings[1][0] = "● 开始录制 (F2)"
    $g_aLang_Strings[1][1] = "● Record (F2)"

    $g_aLang_Strings[2][0] = "■ 停止录制 (F3)"
    $g_aLang_Strings[2][1] = "■ Stop (F3)"

    $g_aLang_Strings[3][0] = "▶ 播放动作 (F4)"
    $g_aLang_Strings[3][1] = "▶ Play (F4)"

    $g_aLang_Strings[4][0] = "💾 保存动作"
    $g_aLang_Strings[4][1] = "💾 Save"

    $g_aLang_Strings[5][0] = "📂 加载动作"
    $g_aLang_Strings[5][1] = "📂 Load"

    $g_aLang_Strings[6][0] = "🗑 清空列表"
    $g_aLang_Strings[6][1] = "🗑 Clear"

    $g_aLang_Strings[7][0] = "🌐 EN/中文"
    $g_aLang_Strings[7][1] = "🌐 中文/EN"

    ; 提示文本
    $g_aLang_Strings[10][0] = "热键: F2 - 开始录制"
    $g_aLang_Strings[10][1] = "Hotkey: F2 - Start Recording"

    $g_aLang_Strings[11][0] = "热键: F3 - 停止录制"
    $g_aLang_Strings[11][1] = "Hotkey: F3 - Stop Recording"

    $g_aLang_Strings[12][0] = "热键: F4 - 播放动作"
    $g_aLang_Strings[12][1] = "Hotkey: F4 - Play Actions"

    ; 录制设置分组
    $g_aLang_Strings[20][0] = "录制设置"
    $g_aLang_Strings[20][1] = "Record Settings"

    $g_aLang_Strings[21][0] = "鼠标按键:"
    $g_aLang_Strings[21][1] = "Mouse Btn:"

    $g_aLang_Strings[22][0] = "移动模式:"
    $g_aLang_Strings[22][1] = "Move Mode:"

    $g_aLang_Strings[23][0] = "阈值:"
    $g_aLang_Strings[23][1] = "Threshold:"

    $g_aLang_Strings[24][0] = "移动阈值:"
    $g_aLang_Strings[24][1] = "Move Thresh:"

    $g_aLang_Strings[25][0] = "录制鼠标移动"
    $g_aLang_Strings[25][1] = "Record Mouse Move"

    $g_aLang_Strings[26][0] = "录制键盘"
    $g_aLang_Strings[26][1] = "Record Keyboard"

    $g_aLang_Strings[27][0] = "运行模式:"
    $g_aLang_Strings[27][1] = "Run Mode:"

    ; 回放设置分组
    $g_aLang_Strings[30][0] = "回放设置"
    $g_aLang_Strings[30][1] = "Playback Settings"

    $g_aLang_Strings[31][0] = "回放次数:"
    $g_aLang_Strings[31][1] = "Play Count:"

    $g_aLang_Strings[32][0] = "无限循环"
    $g_aLang_Strings[32][1] = "Infinite Loop"

    $g_aLang_Strings[33][0] = "速度倍率:"
    $g_aLang_Strings[33][1] = "Speed Rate:"

    $g_aLang_Strings[34][0] = "慢"
    $g_aLang_Strings[34][1] = "Slow"

    $g_aLang_Strings[35][0] = "快"
    $g_aLang_Strings[35][1] = "Fast"

    ; 速度预设
    $g_aLang_Strings[40][0] = "速度预设"
    $g_aLang_Strings[40][1] = "Speed Presets"

    $g_aLang_Strings[41][0] = "自定义"
    $g_aLang_Strings[41][1] = "Custom"

    $g_aLang_Strings[42][0] = "当前速度: 1.0x (正常)"
    $g_aLang_Strings[42][1] = "Current: 1.0x (Normal)"

    ; 编辑操作分组
    $g_aLang_Strings[50][0] = "编辑操作"
    $g_aLang_Strings[50][1] = "Edit Actions"

    $g_aLang_Strings[51][0] = "↑ 上移"
    $g_aLang_Strings[51][1] = "↑ Move Up"

    $g_aLang_Strings[52][0] = "↓ 下移"
    $g_aLang_Strings[52][1] = "↓ Move Down"

    $g_aLang_Strings[53][0] = "✎ 修改延迟"
    $g_aLang_Strings[53][1] = "✎ Edit Delay"

    $g_aLang_Strings[54][0] = "⏱ 插入延迟"
    $g_aLang_Strings[54][1] = "⏱ Ins Delay"

    $g_aLang_Strings[55][0] = "× 删除"
    $g_aLang_Strings[55][1] = "× Delete"

    ; 动作列表
    $g_aLang_Strings[60][0] = "动作列表"
    $g_aLang_Strings[60][1] = "Action List"

    $g_aLang_Strings[61][0] = "#|类型|参数1|参数2|按键|状态|延迟(ms)"
    $g_aLang_Strings[61][1] = "#|Type|Param1|Param2|Key|State|Delay(ms)"

    ; 状态栏
    $g_aLang_Strings[70][0] = "状态: 就绪 | 动作数: 0"
    $g_aLang_Strings[70][1] = "Status: Ready | Actions: 0"

    $g_aLang_Strings[71][0] = "热键: [F2]开始录制  [F3]停止录制  [F4]播放动作  [ESC]停止回放"
    $g_aLang_Strings[71][1] = "Hotkeys: [F2]Record [F3]Stop [F4]Play [ESC]Stop Play"

    ; 消息框
    $g_aLang_Strings[80][0] = "提示"
    $g_aLang_Strings[80][1] = "Info"

    $g_aLang_Strings[81][0] = "没有录制的动作,请先录制!"
    $g_aLang_Strings[81][1] = "No actions recorded. Please record first!"

    $g_aLang_Strings[82][0] = "正在录制..."
    $g_aLang_Strings[82][1] = "Recording..."

    $g_aLang_Strings[83][0] = "录制完成"
    $g_aLang_Strings[83][1] = "Recording Complete"

    $g_aLang_Strings[84][0] = "正在回放..."
    $g_aLang_Strings[84][1] = "Playing..."

    $g_aLang_Strings[85][0] = "回放完成"
    $g_aLang_Strings[85][1] = "Playback Complete"

    $g_aLang_Strings[86][0] = "成功执行所有回放动作！"
    $g_aLang_Strings[86][1] = "All actions executed successfully!"

    $g_aLang_Strings[87][0] = "回放已停止"
    $g_aLang_Strings[87][1] = "Playback Stopped"

    $g_aLang_Strings[88][0] = "没有可保存的动作!"
    $g_aLang_Strings[88][1] = "No actions to save!"

    $g_aLang_Strings[89][0] = "无法创建文件!"
    $g_aLang_Strings[89][1] = "Cannot create file!"

    $g_aLang_Strings[90][0] = "成功"
    $g_aLang_Strings[90][1] = "Success"

    $g_aLang_Strings[91][0] = "已保存"
    $g_aLang_Strings[91][1] = "Saved"

    $g_aLang_Strings[92][0] = "个动作到:"
    $g_aLang_Strings[92][1] = " actions to:"

    $g_aLang_Strings[93][0] = "加载完成"
    $g_aLang_Strings[93][1] = "Load Complete"

    $g_aLang_Strings[94][0] = "已加载"
    $g_aLang_Strings[94][1] = "Loaded"

    $g_aLang_Strings[95][0] = "个动作!"
    $g_aLang_Strings[95][1] = " actions!"

    $g_aLang_Strings[96][0] = "确认"
    $g_aLang_Strings[96][1] = "Confirm"

    $g_aLang_Strings[97][0] = "确定要清空所有动作吗?"
    $g_aLang_Strings[97][1] = "Clear all actions?"

    $g_aLang_Strings[98][0] = "列表已清空"
    $g_aLang_Strings[98][1] = "List Cleared"

    $g_aLang_Strings[99][0] = "请先选择要删除的动作!"
    $g_aLang_Strings[99][1] = "Please select an action to delete!"

    ; 更多消息
    $g_aLang_Strings[100][0] = "确定要删除第"
    $g_aLang_Strings[100][1] = "Delete action #"

    $g_aLang_Strings[101][0] = "个动作吗?"
    $g_aLang_Strings[101][1] = "?"

    $g_aLang_Strings[102][0] = "已删除动作"
    $g_aLang_Strings[102][1] = "Action Deleted"

    $g_aLang_Strings[103][0] = "请先选择要修改的动作!"
    $g_aLang_Strings[103][1] = "Please select an action to edit!"

    $g_aLang_Strings[104][0] = "修改延迟时间"
    $g_aLang_Strings[104][1] = "Edit Delay Time"

    $g_aLang_Strings[105][0] = "当前延迟:"
    $g_aLang_Strings[105][1] = "Current Delay:"

    $g_aLang_Strings[106][0] = "新延迟 (毫秒, 0-60000):"
    $g_aLang_Strings[106][1] = "New Delay (ms, 0-60000):"

    $g_aLang_Strings[107][0] = "确定"
    $g_aLang_Strings[107][1] = "OK"

    $g_aLang_Strings[108][0] = "取消"
    $g_aLang_Strings[108][1] = "Cancel"

    $g_aLang_Strings[109][0] = "错误"
    $g_aLang_Strings[109][1] = "Error"

    $g_aLang_Strings[110][0] = "延迟必须在0-60000之间!"
    $g_aLang_Strings[110][1] = "Delay must be between 0-60000!"

    $g_aLang_Strings[111][0] = "延迟已更新"
    $g_aLang_Strings[111][1] = "Delay Updated"

    $g_aLang_Strings[112][0] = "插入延迟"
    $g_aLang_Strings[112][1] = "Insert Delay"

    $g_aLang_Strings[113][0] = "延迟时间 (毫秒):"
    $g_aLang_Strings[113][1] = "Delay Time (ms):"

    $g_aLang_Strings[114][0] = "请先选择一个插入位置!"
    $g_aLang_Strings[114][1] = "Please select an insert position!"

    $g_aLang_Strings[115][0] = "已插入延迟"
    $g_aLang_Strings[115][1] = "Delay Inserted"

    ; 下拉选项
    $g_aLang_Strings[120][0] = "所有|左键|右键|中键"
    $g_aLang_Strings[120][1] = "All|Left|Right|Middle"

    $g_aLang_Strings[121][0] = "所有"
    $g_aLang_Strings[121][1] = "All"

    $g_aLang_Strings[122][0] = "距离阈值|时间间隔"
    $g_aLang_Strings[122][1] = "Distance|Time Int."

    $g_aLang_Strings[123][0] = "距离阈值"
    $g_aLang_Strings[123][1] = "Distance"

    $g_aLang_Strings[124][0] = "时间间隔"
    $g_aLang_Strings[124][1] = "Time Int."

    $g_aLang_Strings[125][0] = "保持前台|最小化|隐藏"
    $g_aLang_Strings[125][1] = "Foreground|Minimize|Hide"

    $g_aLang_Strings[126][0] = "保持前台"
    $g_aLang_Strings[126][1] = "Foreground"

    $g_aLang_Strings[127][0] = "最小化"
    $g_aLang_Strings[127][1] = "Minimize"

    $g_aLang_Strings[128][0] = "隐藏"
    $g_aLang_Strings[128][1] = "Hide"

    ; 速度预设选项
    $g_aLang_Strings[130][0] = "极慢 0.25x|慢速 0.5x|正常 1.0x|快速 1.5x|极快 2.0x|超快 3.0x"
    $g_aLang_Strings[130][1] = "Very Slow 0.25x|Slow 0.5x|Normal 1.0x|Fast 1.5x|Very Fast 2.0x|Ultra Fast 3.0x"

    $g_aLang_Strings[131][0] = "正常 1.0x"
    $g_aLang_Strings[131][1] = "Normal 1.0x"

    ; 速度描述
    $g_aLang_Strings[140][0] = "极慢"
    $g_aLang_Strings[140][1] = "Very Slow"

    $g_aLang_Strings[141][0] = "慢速"
    $g_aLang_Strings[141][1] = "Slow"

    $g_aLang_Strings[142][0] = "正常"
    $g_aLang_Strings[142][1] = "Normal"

    $g_aLang_Strings[143][0] = "快速"
    $g_aLang_Strings[143][1] = "Fast"

    $g_aLang_Strings[144][0] = "极快"
    $g_aLang_Strings[144][1] = "Very Fast"

    $g_aLang_Strings[145][0] = "超快"
    $g_aLang_Strings[145][1] = "Ultra Fast"

    ; 动作类型
    $g_aLang_Strings[150][0] = "鼠标移动"
    $g_aLang_Strings[150][1] = "Mouse Move"

    $g_aLang_Strings[151][0] = "鼠标按键"
    $g_aLang_Strings[151][1] = "Mouse Click"

    $g_aLang_Strings[152][0] = "键盘按键"
    $g_aLang_Strings[152][1] = "Key Press"

    $g_aLang_Strings[153][0] = "延迟"
    $g_aLang_Strings[153][1] = "Delay"

    $g_aLang_Strings[154][0] = "按下"
    $g_aLang_Strings[154][1] = "Down"

    $g_aLang_Strings[155][0] = "释放"
    $g_aLang_Strings[155][1] = "Up"

    ; 文件对话框
    $g_aLang_Strings[160][0] = "保存动作"
    $g_aLang_Strings[160][1] = "Save Actions"

    $g_aLang_Strings[161][0] = "加载动作"
    $g_aLang_Strings[161][1] = "Load Actions"

    $g_aLang_Strings[162][0] = "文本文件 (*.txt)|所有文件 (*.*)"
    $g_aLang_Strings[162][1] = "Text Files (*.txt)|All Files (*.*)"

    ; 提示文本
    $g_aLang_Strings[170][0] = "将选中动作向上移动"
    $g_aLang_Strings[170][1] = "Move selected action up"

    $g_aLang_Strings[171][0] = "将选中动作向下移动"
    $g_aLang_Strings[171][1] = "Move selected action down"

    $g_aLang_Strings[172][0] = "修改选中动作的延迟时间"
    $g_aLang_Strings[172][1] = "Edit delay of selected action"

    $g_aLang_Strings[173][0] = "在选中动作前插入一个等待"
    $g_aLang_Strings[173][1] = "Insert delay before selected action"

    $g_aLang_Strings[174][0] = "删除选中的动作"
    $g_aLang_Strings[174][1] = "Delete selected action"

    ; 速度按钮提示
    $g_aLang_Strings[180][0] = "慢速播放 (0.5倍)"
    $g_aLang_Strings[180][1] = "Slow playback (0.5x)"

    $g_aLang_Strings[181][0] = "正常速度 (1.0倍)"
    $g_aLang_Strings[181][1] = "Normal speed (1.0x)"

    $g_aLang_Strings[182][0] = "快速播放 (1.5倍)"
    $g_aLang_Strings[182][1] = "Fast playback (1.5x)"

    $g_aLang_Strings[183][0] = "极速播放 (2.0倍)"
    $g_aLang_Strings[183][1] = "Very fast playback (2.0x)"

    ; 状态文本
    $g_aLang_Strings[190][0] = "状态: "
    $g_aLang_Strings[190][1] = "Status: "

    $g_aLang_Strings[191][0] = "就绪"
    $g_aLang_Strings[191][1] = "Ready"

    $g_aLang_Strings[192][0] = "动作数: "
    $g_aLang_Strings[192][1] = "Actions: "

    $g_aLang_Strings[193][0] = "录制动作数: "
    $g_aLang_Strings[193][1] = "Recording: "

    $g_aLang_Strings[194][0] = "当前速度: "
    $g_aLang_Strings[194][1] = "Speed: "

    $g_aLang_Strings[195][0] = "速度已设为: "
    $g_aLang_Strings[195][1] = "Speed set: "

    ; 鼠标按键
    $g_aLang_Strings[200][0] = "左键"
    $g_aLang_Strings[200][1] = "Left"

    $g_aLang_Strings[201][0] = "右键"
    $g_aLang_Strings[201][1] = "Right"

    $g_aLang_Strings[202][0] = "中键"
    $g_aLang_Strings[202][1] = "Middle"

    ; 滑块速度的提示
    $g_aLang_Strings[203][0] = "提示: 拖动滑块或点击按钮调整速度"
    $g_aLang_Strings[203][1] = "Tip: Drag the slider or click the button to adjust the speed."
EndFunc

; 获取语言字符串
Func _T($nIndex)
    If $g_Lang = "CN" Then
        Return $g_aLang_Strings[$nIndex][0]
    Else
        Return $g_aLang_Strings[$nIndex][1]
    EndIf
EndFunc

; 全局变量
Global $g_bIsRecording = False
Global $g_bIsPlaying = False
Global $g_bWasStoppedManually = False ; 标记是否手动停止（用于区分正常完成和手动停止）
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
Global $g_btnRecord, $g_btnStop, $g_btnPlay, $g_btnSave, $g_btnLoad, $g_btnClear, $g_btnLang
Global $g_btnMoveUp, $g_btnMoveDown, $g_btnDelete, $g_btnEditDelay, $g_btnInsertDelay
Global $g_hCmbMouseButtons, $g_hChkRecordKeyboard, $g_hChkRecordMouseMove, $g_hLblslider
; 输入法相关全局变量
Global $g_hOriginalHKL_Record = 0 ; 录制前的输入法句柄
Global $g_hOriginalHKL_Play = 0   ; 回放前的输入法句柄

; 控件句柄（用于语言切换更新）
Global $g_hLblMouseBtn, $g_hLblMoveMode, $g_hLblThreshold, $g_hLblMoveThresh
Global $g_hLblRunMode, $g_hLblPlayCount, $g_hLblSpeedRate, $g_hLblSlow, $g_hLblFast
Global $g_hGroupRecord, $g_hGroupPlayback, $g_hGroupSpeed, $g_hGroupActions, $g_hGroupEdit
Global $g_hLblHotKeys, $g_hLblThresholdUnit, $g_hLblIntervalUnit

; 键盘监控列表（常用键的虚拟键码，包含修饰键和标点符号键）
; 数字键 0-9: 0x30-0x39
; 字母键 A-Z: 0x41-0x5A
; 功能键 F1-F12: 0x70-0x7B
; 标点符号键: 0xBA-0xC0, 0xDB-0xDE, 0xBB, 0xBD
Global $aKeysToMonitor = [ _
 0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, 0x38, 0x39, _ ; 0-9 (主键盘区)
 0x60, 0x61, 0x62, 0x63, 0x64, 0x65, 0x66, 0x67, 0x68, 0x69, _ ; 0-9 (数字小键盘)
 0x6A, 0x6B, 0x6C, 0x6D, 0x6E, 0x6F, _ ; +, -, *, /, Enter(小键盘), .(小键盘)
 0x41, 0x42, 0x43, 0x44, 0x45, 0x46, 0x47, 0x48, 0x49, 0x4A, _ ; A-J
 0x4B, 0x4C, 0x4D, 0x4E, 0x4F, 0x50, 0x51, 0x52, 0x53, 0x54, _ ; K-T
 0x55, 0x56, 0x57, 0x58, 0x59, 0x5A, _ ; U-Z
 0x70, 0x71, 0x72, 0x73, 0x74, 0x75, 0x76, 0x77, 0x78, 0x79, 0x7A, 0x7B, _ ; F1-F12
 0x08, 0x09, 0x0D, 0x1B, 0x20, _ ; Backspace, Tab, Enter, Esc, Space
 0x25, 0x26, 0x27, 0x28, _ ; 方向键 Left, Up, Right, Down
 0x2D, 0x2E, _ ; Insert, Delete
 0x5B, 0x5C, 0x5D, _ ; LWin, RWin, Apps
 0x10, 0xA0, 0xA1, _ ; Shift, LShift, RShift
 0x11, 0xA2, 0xA3, _ ; Ctrl, LCtrl, RCtrl
 0x12, 0xA4, 0xA5, _ ; Alt, LAlt, RAlt
 0x14, 0x90, 0x91, _ ; CapsLock, NumLock, ScrollLock
 0xBA, 0xBB, 0xBC, 0xBD, 0xBE, 0xBF, 0xC0, _ ; ; = , - . / `
 0xDB, 0xDC, 0xDD, 0xDE _ ; [ \ ] '
]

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
$aKeyNames[0x60] = "Num 0"
$aKeyNames[0x61] = "Num 1"
$aKeyNames[0x62] = "Num 2"
$aKeyNames[0x63] = "Num 3"
$aKeyNames[0x64] = "Num 4"
$aKeyNames[0x65] = "Num 5"
$aKeyNames[0x66] = "Num 6"
$aKeyNames[0x67] = "Num 7"
$aKeyNames[0x68] = "Num 8"
$aKeyNames[0x69] = "Num 9"
$aKeyNames[0x6A] = "Num +"
$aKeyNames[0x6B] = "Num -"
$aKeyNames[0x6C] = "Num *"
$aKeyNames[0x6D] = "Num /"
$aKeyNames[0x6E] = "Num Enter"
$aKeyNames[0x6F] = "Num ."


; 标点符号键名称映射
$aKeyNames[0xBA] = ";"       ; 分号
$aKeyNames[0xBB] = "="       ; 等号
$aKeyNames[0xBC] = ","       ; 逗号
$aKeyNames[0xBD] = "-"       ; 减号
$aKeyNames[0xBE] = "."       ; 句号
$aKeyNames[0xBF] = "/"       ; 斜杠
$aKeyNames[0xC0] = "`"       ; 反引号
$aKeyNames[0xDB] = "["       ; 左方括号
$aKeyNames[0xDC] = "\"       ; 反斜杠
$aKeyNames[0xDD] = "]"       ; 右方括号
$aKeyNames[0xDE] = "'"       ; 单引号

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

; 切换语言
Func ToggleLanguage()
    If $g_Lang = "CN" Then
        $g_Lang = "EN"
    Else
        $g_Lang = "CN"
    EndIf
    UpdateGUILanguage()
EndFunc

; 更新界面语言
Func UpdateGUILanguage()
    ; 更新窗口标题
    WinSetTitle($g_hGUI, "", _T(0))

    ; 更新按钮文本
    GUICtrlSetData($g_btnRecord, _T(1))
    GUICtrlSetData($g_btnStop, _T(2))
    GUICtrlSetData($g_btnPlay, _T(3))
    GUICtrlSetData($g_btnSave, _T(4))
    GUICtrlSetData($g_btnLoad, _T(5))
    GUICtrlSetData($g_btnClear, _T(6))
    GUICtrlSetData($g_btnLang, _T(7))

    ; 更新按钮提示
    GUICtrlSetTip($g_btnRecord, _T(10))
    GUICtrlSetTip($g_btnStop, _T(11))
    GUICtrlSetTip($g_btnPlay, _T(12))

    ; 更新录制设置分组
    GUICtrlSetData($g_hGroupRecord, _T(20))
    GUICtrlSetData($g_hLblMouseBtn, _T(21))
    GUICtrlSetData($g_hLblMoveMode, _T(22))
    GUICtrlSetData($g_hLblThreshold, _T(23))
    GUICtrlSetData($g_hLblMoveThresh, _T(24))
    GUICtrlSetData($g_hChkRecordMouseMove, _T(25))
    GUICtrlSetData($g_hChkRecordKeyboard, _T(26))
    GUICtrlSetData($g_hLblRunMode, _T(27))

    ; 更新回放设置分组
    GUICtrlSetData($g_hGroupPlayback, _T(30))
    GUICtrlSetData($g_hLblPlayCount, _T(31))
    GUICtrlSetData($g_hCheckLoop, _T(32))
    GUICtrlSetData($g_hLblSpeedRate, _T(33))
    GUICtrlSetData($g_hLblSlow, _T(34))
    GUICtrlSetData($g_hLblFast, _T(35))

    ; 更新速度预设分组
    GUICtrlSetData($g_hGroupSpeed, _T(40))

    ; 更新速度预设下拉菜单
    Local $sCurrentPreset = GUICtrlRead($g_hCmbSpeedPreset)
    Local $sNewPresetData = _T(41) & "|" & _T(130)
    GUICtrlSetData($g_hCmbSpeedPreset, "")
    GUICtrlSetData($g_hCmbSpeedPreset, $sNewPresetData, _T(131))

    ; 更新速度按钮提示
    GUICtrlSetTip($g_hBtnSpeedSlow, _T(180))
    GUICtrlSetTip($g_hBtnSpeedNormal, _T(181))
    GUICtrlSetTip($g_hBtnSpeedFast, _T(182))
    GUICtrlSetTip($g_hBtnSpeedVeryFast, _T(183))

    ; 更新编辑操作分组
    GUICtrlSetData($g_hGroupEdit, _T(50))
    GUICtrlSetData($g_btnMoveUp, _T(51))
    GUICtrlSetData($g_btnMoveDown, _T(52))
    GUICtrlSetData($g_btnEditDelay, _T(53))
    GUICtrlSetData($g_btnInsertDelay, _T(54))
    GUICtrlSetData($g_btnDelete, _T(55))

    ; 更新提示
    GUICtrlSetTip($g_btnMoveUp, _T(170))
    GUICtrlSetTip($g_btnMoveDown, _T(171))
    GUICtrlSetTip($g_btnEditDelay, _T(172))
    GUICtrlSetTip($g_btnInsertDelay, _T(173))
    GUICtrlSetTip($g_btnDelete, _T(174))

    ; 更新动作列表分组
    GUICtrlSetData($g_hGroupActions, _T(60))

    ; 更新热键说明
    GUICtrlSetData($g_hLblslider, _T(203))

    ; 更新滑块说明
    GUICtrlSetData($g_hLblHotKeys, _T(71))

    ; 更新下拉菜单选项
    UpdateComboBoxLanguage()

    ; 刷新ListView列头
    RefreshListViewHeader()

    ; 更新状态栏
    UpdateStatus(_T(191), False)

    ; 更新速度预览
    Local $fSpeed = Number(GUICtrlRead($g_hInputSpeed))
    UpdateSpeedPreview($fSpeed)
EndFunc

; 更新下拉菜单选项
Func UpdateComboBoxLanguage()
    ; 鼠标按键选项
    Local $sMouseData = _T(120)
    GUICtrlSetData($g_hCmbMouseButtons, "")
    GUICtrlSetData($g_hCmbMouseButtons, $sMouseData, _T(121))

    ; 移动模式选项
    Local $sMoveData = _T(122)
    GUICtrlSetData($g_hCmbMoveMode, "")
    GUICtrlSetData($g_hCmbMoveMode, $sMoveData, _T(123))

    ; 运行模式选项
    Local $sRunData = _T(125)
    GUICtrlSetData($g_hCmbRunMode, "")
    GUICtrlSetData($g_hCmbRunMode, $sRunData, _T(126))
EndFunc

; 刷新ListView列头
Func RefreshListViewHeader()
    ; 删除并重建ListView
    Local $nCount = UBound($g_aActions)
    Local $aTemp[$nCount][6]

    ; 备份数据
    For $i = 0 To $nCount - 1
        For $j = 0 To 5
            $aTemp[$i][$j] = $g_aActions[$i][$j]
        Next
    Next

    ; 重建ListView
    GUICtrlSendMsg($g_hListView, 0x1009, 0, 0) ; LVM_DELETEALLITEMS

    ; 设置新的列头
    Local $sHeader = _T(61)
    Local $aHeaders = StringSplit($sHeader, "|")
    For $i = 0 To $aHeaders[0] - 1
        _GUICtrlListView_SetColumnText($g_hListView, $i, $aHeaders[$i + 1])
    Next

    ; 恢复数据
    For $i = 0 To $nCount - 1
        Local $sDisplayKey = ""
        Local $sType = $aTemp[$i][0]
        ; 转换类型名称
        If $sType = "鼠标移动" Or $sType = "Mouse Move" Then
            $sType = _T(150)
        ElseIf $sType = "鼠标按键" Or $sType = "Mouse Click" Then
            $sType = _T(151)
        ElseIf $sType = "键盘按键" Or $sType = "Key Press" Then
            $sType = _T(152)
            $sDisplayKey = $aKeyNames[$aTemp[$i][3]]
            If $sDisplayKey = "" Then $sDisplayKey = "0x" & Hex($aTemp[$i][3], 2)
        ElseIf $sType = "延迟" Or $sType = "Delay" Then
            $sType = _T(153)
        EndIf

        ; 转换状态
        Local $sState = $aTemp[$i][4]
        If $sState = "按下" Or $sState = "Down" Then
            $sState = _T(154)
        ElseIf $sState = "释放" Or $sState = "Up" Then
            $sState = _T(155)
        EndIf

        GUICtrlCreateListViewItem($i & "|" & $sType & "|" & $aTemp[$i][1] & "|" & $aTemp[$i][2] & "|" & $sDisplayKey & "|" & $sState & "|" & $aTemp[$i][5], $g_hListView)
    Next
EndFunc

; 设置ListView列头文本
Func _GUICtrlListView_SetColumnText($hListView, $iCol, $sText)
    Local $tColumn = DllStructCreate("uint Mask;int Fmt;int CX;ptr Text;int SubItem;int Image;int Order;int CXMin;int CXDefault;int CXIdeal")
    DllStructSetData($tColumn, "Mask", 0x0001) ; LVCF_TEXT
    Local $tText = DllStructCreate("wchar Text[" & StringLen($sText) + 1 & "]")
    DllStructSetData($tText, "Text", $sText)
    DllStructSetData($tColumn, "Text", DllStructGetPtr($tText))
    GUICtrlSendMsg($hListView, 0x1060, $iCol, DllStructGetPtr($tColumn)) ; LVM_SETCOLUMN
EndFunc

; 创建GUI界面
Func CreateGUI()
        ; 初始化语言字符串
        InitLanguageStrings()

        $g_hGUI = GUICreate(_T(0), 950, 700)
        GUISetFont(9, 400, 0, "Microsoft YaHei")

        ; 设置窗口背景色
        GUISetBkColor(0xF5F5F5)

        ; ========== 顶部标题区域 ==========
        Local $yTitle = 8
        GUICtrlCreateLabel("AutoIt 鼠标键盘录制器", 20, $yTitle, 300, 25)
        GUICtrlSetFont(-1, 12, 700)
        GUICtrlSetColor(-1, 0x2C3E50)

        ; ========== 顶部控制按钮区域 ==========
        Local $xBtn = 15, $yBtn = 38

        $g_btnRecord = GUICtrlCreateButton(_T(1), $xBtn, $yBtn, 115, 38)
        GUICtrlSetTip(-1, _T(10))
        GUICtrlSetBkColor(-1, 0x27AE60)
        GUICtrlSetColor(-1, 0xFFFFFF)
        GUICtrlSetFont(-1, 9, 700)

        $g_btnStop = GUICtrlCreateButton(_T(2), $xBtn + 120, $yBtn, 115, 38)
        GUICtrlSetTip(-1, _T(11))
        GUICtrlSetBkColor(-1, 0xE74C3C)
        GUICtrlSetColor(-1, 0xFFFFFF)
        GUICtrlSetFont(-1, 9, 700)
        GUICtrlSetState(-1, $GUI_DISABLE)

        $g_btnPlay = GUICtrlCreateButton(_T(3), $xBtn + 240, $yBtn, 115, 38)
        GUICtrlSetTip(-1, _T(12))
        GUICtrlSetBkColor(-1, 0x3498DB)
        GUICtrlSetColor(-1, 0xFFFFFF)
        GUICtrlSetFont(-1, 9, 700)

        ; 分隔符
;~      GUICtrlCreateLabel("", 379, $yBtn + 5, 2, 28)
;~         GUICtrlSetBkColor(-1, 0xBDC3C7)

;~         GUICtrlCreateLabel("", 465, $yBtn + 5, 2, 28)
;~         GUICtrlSetBkColor(-1, 0xBDC3C7)

        $g_btnSave = GUICtrlCreateButton(_T(4), 475, $yBtn, 95, 38)
        GUICtrlSetBkColor(-1, 0xF39C12)
        GUICtrlSetColor(-1, 0xFFFFFF)
        GUICtrlSetFont(-1, 9, 700)

        $g_btnLoad = GUICtrlCreateButton(_T(5), 575, $yBtn, 95, 38)
        GUICtrlSetBkColor(-1, 0x9B59B6)
        GUICtrlSetColor(-1, 0xFFFFFF)
        GUICtrlSetFont(-1, 9, 700)

        $g_btnClear = GUICtrlCreateButton(_T(6), 675, $yBtn, 95, 38)
        GUICtrlSetBkColor(-1, 0xE67E22)
        GUICtrlSetColor(-1, 0xFFFFFF)
        GUICtrlSetFont(-1, 9, 700)

        ; 语言切换按钮
        $g_btnLang = GUICtrlCreateButton(_T(7), 780, $yBtn, 95, 38)
        GUICtrlSetBkColor(-1, 0x1ABC9C)
        GUICtrlSetColor(-1, 0xFFFFFF)
        GUICtrlSetFont(-1, 9, 700)

        ; 副标题版本信息
        GUICtrlCreateLabel("v3.7", 880, $yBtn + 12, 40, 16)
        GUICtrlSetFont(-1, 8, 400)
        GUICtrlSetColor(-1, 0x7F8C8D)

        ; ========== 录制设置分组框 ==========
        Local $yGroup = 85
        $g_hGroupRecord = GUICtrlCreateGroup(_T(20), 15, $yGroup, 500, 120)

        ; 第一行设置
        $g_hLblMouseBtn = GUICtrlCreateLabel(_T(21), 30, $yGroup + 25, 75, 20)
        GUICtrlSetColor(-1, 0x2C3E50)
        $g_hCmbMouseButtons = GUICtrlCreateCombo(_T(121), 105, $yGroup + 23, 90, 22)
        GUICtrlSetData(-1, _T(120), _T(121))

        $g_hLblMoveMode = GUICtrlCreateLabel(_T(22), 205, $yGroup + 25, 75, 20)
        GUICtrlSetColor(-1, 0x2C3E50)
        $g_hCmbMoveMode = GUICtrlCreateCombo(_T(123), 280, $yGroup + 23, 85, 22)
        GUICtrlSetData(-1, _T(122), _T(123))

        $g_hLblThreshold = GUICtrlCreateLabel(_T(23), 375, $yGroup + 25, 60, 20)
        GUICtrlSetColor(-1, 0x2C3E50)
        $g_hInputThreshold = GUICtrlCreateInput("20", 435, $yGroup + 23, 55, 22)
        $g_hLblThresholdUnit = GUICtrlCreateLabel("px", 495, $yGroup + 25, 20, 20)
        GUICtrlSetColor(-1, 0x7F8C8D)

        $g_hInputInterval = GUICtrlCreateInput("50", 435, $yGroup + 23, 55, 22)
        GUICtrlSetState(-1, $GUI_HIDE)
        $g_hLblIntervalUnit = GUICtrlCreateLabel("ms", 495, $yGroup + 25, 20, 20)
        GUICtrlSetColor(-1, 0x7F8C8D)
        GUICtrlSetState(-1, $GUI_HIDE)

        ; 第二行设置
        $g_hLblMoveThresh = GUICtrlCreateLabel(_T(24), 30, $yGroup + 58, 75, 20)
        GUICtrlSetColor(-1, 0x2C3E50)
        $g_hChkRecordMouseMove = GUICtrlCreateCheckbox(_T(25), 105, $yGroup + 56, 125, 22)
        GUICtrlSetState(-1, $GUI_UNCHECKED)

        $g_hChkRecordKeyboard = GUICtrlCreateCheckbox(_T(26), 240, $yGroup + 56, 110, 22)
        GUICtrlSetState(-1, $GUI_CHECKED)

        ; 第三行：运行模式
        $g_hLblRunMode = GUICtrlCreateLabel(_T(27), 30, $yGroup + 90, 75, 22)
        GUICtrlSetColor(-1, 0x2C3E50)
        $g_hCmbRunMode = GUICtrlCreateCombo("", 105, $yGroup + 88, 100, 22)
        GUICtrlSetData(-1, _T(125), _T(126))

        GUICtrlCreateGroup("", -99, -99, 1, 1) ; 结束分组框

        ; ========== 回放设置分组框 ==========
        $g_hGroupPlayback = GUICtrlCreateGroup(_T(30), 520, $yGroup, 415, 120)

        ; 第一行设置
        $g_hLblPlayCount = GUICtrlCreateLabel(_T(31), 530, $yGroup + 25, 75, 20)
        GUICtrlSetColor(-1, 0x2C3E50)
        $g_hInputLoopCount = GUICtrlCreateInput("1", 600, $yGroup + 23, 55, 22)
        GUICtrlSetLimit(-1, 3)

        $g_hCheckLoop = GUICtrlCreateCheckbox(_T(32), 665, $yGroup + 25, 100, 22)

        ; 第二行设置
        $g_hLblSpeedRate = GUICtrlCreateLabel(_T(33), 530, $yGroup + 58, 75, 20)
        GUICtrlSetColor(-1, 0x2C3E50)
        $g_hInputSpeed = GUICtrlCreateInput("1.0", 600, $yGroup + 56, 55, 22)
        GUICtrlSetTip(-1, "0.1 ~ 3.0")

        $g_hLblSlow = GUICtrlCreateLabel(_T(34), 665, $yGroup + 58, 35, 20)
        GUICtrlSetColor(-1, 0x7F8C8D)
        $g_hSliderSpeed = GUICtrlCreateSlider(695, $yGroup + 56, 110, 22)
        GUICtrlSetLimit(-1, 100, 0)
        GUICtrlSetData(-1, 50)
        $g_hLblFast = GUICtrlCreateLabel(_T(35), 808, $yGroup + 58, 35, 20)
        GUICtrlSetColor(-1, 0x7F8C8D)

        ; 拖动滑块说明
        $g_hLblslider =GUICtrlCreateLabel(_T(203), 530, $yGroup + 90, 250, 18)
        GUICtrlSetFont(-1, 8, 400)
        GUICtrlSetColor(-1, 0x95A5A6)

        GUICtrlCreateGroup("", -99, -99, 1, 1) ; 结束分组框

        ; ========== 速度预设分组框 ==========
        Local $ySpeedGroup = 215
        $g_hGroupSpeed = GUICtrlCreateGroup(_T(40), 15, $ySpeedGroup, 920, 55)

        $g_hCmbSpeedPreset = GUICtrlCreateCombo(_T(41), 30, $ySpeedGroup + 22, 150, 22)
        GUICtrlSetData(-1, _T(130), _T(131))

        $g_hBtnSpeedSlow = GUICtrlCreateButton("0.5x", 195, $ySpeedGroup + 18, 60, 28)
        GUICtrlSetTip(-1, _T(180))
        GUICtrlSetBkColor(-1, 0x5DADE2)
        GUICtrlSetColor(-1, 0xFFFFFF)
        GUICtrlSetFont(-1, 9, 600)

        $g_hBtnSpeedNormal = GUICtrlCreateButton("1.0x", 265, $ySpeedGroup + 18, 60, 28)
        GUICtrlSetTip(-1, _T(181))
        GUICtrlSetBkColor(-1, 0x27AE60)
        GUICtrlSetColor(-1, 0xFFFFFF)
        GUICtrlSetFont(-1, 9, 600)

        $g_hBtnSpeedFast = GUICtrlCreateButton("1.5x", 335, $ySpeedGroup + 18, 60, 28)
        GUICtrlSetTip(-1, _T(182))
        GUICtrlSetBkColor(-1, 0xE67E22)
        GUICtrlSetColor(-1, 0xFFFFFF)
        GUICtrlSetFont(-1, 9, 600)

        $g_hBtnSpeedVeryFast = GUICtrlCreateButton("2.0x", 405, $ySpeedGroup + 18, 60, 28)
        GUICtrlSetTip(-1, _T(183))
        GUICtrlSetBkColor(-1, 0xE74C3C)
        GUICtrlSetColor(-1, 0xFFFFFF)
        GUICtrlSetFont(-1, 9, 600)

        $g_hLabelSpeedPreview = GUICtrlCreateLabel(_T(42), 480, $ySpeedGroup + 22, 420, 22)
        GUICtrlSetColor(-1, 0x2980B9)
        GUICtrlSetFont(-1, 10, 600)

        GUICtrlCreateGroup("", -99, -99, 1, 1) ; 结束分组框

        ; ========== 动作列表分组框 ==========
        Local $yListGroup = 280
        $g_hGroupActions = GUICtrlCreateGroup(_T(60), 15, $yListGroup, 730, 365)

        $g_hListView = GUICtrlCreateListView(_T(61), 30, $yListGroup + 22, 700, 335, BitOR($LVS_REPORT, $LVS_SHOWSELALWAYS))
        _GUICtrlListView_SetColumnWidth($g_hListView, 0, 45)
        _GUICtrlListView_SetColumnWidth($g_hListView, 1, 95)
        _GUICtrlListView_SetColumnWidth($g_hListView, 2, 80)
        _GUICtrlListView_SetColumnWidth($g_hListView, 3, 80)
        _GUICtrlListView_SetColumnWidth($g_hListView, 4, 75)
        _GUICtrlListView_SetColumnWidth($g_hListView, 5, 60)
        _GUICtrlListView_SetColumnWidth($g_hListView, 6, 85)
        GUICtrlSetBkColor(-1, 0xFFFFFF)
        GUICtrlSetFont(-1, 9, 400)

        GUICtrlCreateGroup("", -99, -99, 1, 1) ; 结束分组框

        ; ========== 编辑操作分组框 ==========
        Local $yEditGroup = 280
        $g_hGroupEdit = GUICtrlCreateGroup(_T(50), 755, $yEditGroup, 180, 365)

        Local $btnEditY = $yEditGroup + 25
        $g_btnMoveUp = GUICtrlCreateButton(_T(51), 770, $btnEditY, 150, 38)
        GUICtrlSetTip(-1, _T(170))
        GUICtrlSetBkColor(-1, 0x3498DB)
        GUICtrlSetColor(-1, 0xFFFFFF)
        GUICtrlSetFont(-1, 9, 600)

        $g_btnMoveDown = GUICtrlCreateButton(_T(52), 770, $btnEditY + 48, 150, 38)
        GUICtrlSetTip(-1, _T(171))
        GUICtrlSetBkColor(-1, 0x3498DB)
        GUICtrlSetColor(-1, 0xFFFFFF)
        GUICtrlSetFont(-1, 9, 600)

        $g_btnEditDelay = GUICtrlCreateButton(_T(53), 770, $btnEditY + 96, 150, 38)
        GUICtrlSetTip(-1, _T(172))
        GUICtrlSetBkColor(-1, 0xF39C12)
        GUICtrlSetColor(-1, 0xFFFFFF)
        GUICtrlSetFont(-1, 9, 600)

        $g_btnInsertDelay = GUICtrlCreateButton(_T(54), 770, $btnEditY + 144, 150, 38)
        GUICtrlSetTip(-1, _T(173))
        GUICtrlSetBkColor(-1, 0x27AE60)
        GUICtrlSetColor(-1, 0xFFFFFF)
        GUICtrlSetFont(-1, 9, 600)

        $g_btnDelete = GUICtrlCreateButton(_T(55), 770, $btnEditY + 192, 150, 38)
        GUICtrlSetTip(-1, _T(174))
        GUICtrlSetBkColor(-1, 0xE74C3C)
        GUICtrlSetColor(-1, 0xFFFFFF)
        GUICtrlSetFont(-1, 9, 600)

        GUICtrlCreateGroup("", -99, -99, 1, 1) ; 结束分组框

        ; ========== 状态栏 ==========
        $g_hLabelStatus = GUICtrlCreateLabel(_T(70), 15, 650, 920, 25)
        GUICtrlSetFont(-1, 9, 400)
        GUICtrlSetColor(-1, 0x2C3E50)
        GUICtrlSetBkColor(-1, 0xECF0F1)

        ; ========== 热键说明 ==========
        $g_hLblHotKeys = GUICtrlCreateLabel(_T(71), 15, 670, 920, 20)
        GUICtrlSetFont(-1, 9, 400)
        GUICtrlSetColor(-1, 0x7F8C8D)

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
                        If $sMode = _T(123) Then ; 距离阈值/Distance
                                GUICtrlSetState($g_hInputThreshold, $GUI_SHOW)
                                GUICtrlSetState($g_hInputInterval, $GUI_HIDE)
                                GUICtrlSetState($g_hLblThresholdUnit, $GUI_SHOW)
                                GUICtrlSetState($g_hLblIntervalUnit, $GUI_HIDE)
                        Else
                                GUICtrlSetState($g_hInputThreshold, $GUI_HIDE)
                                GUICtrlSetState($g_hInputInterval, $GUI_SHOW)
                                GUICtrlSetState($g_hLblThresholdUnit, $GUI_HIDE)
                                GUICtrlSetState($g_hLblIntervalUnit, $GUI_SHOW)
                        EndIf
                ElseIf $hCtl = GUICtrlGetHandle($g_hCmbSpeedPreset) Then
                        ; 速度预设选择变化
                        Local $sPreset = GUICtrlRead($g_hCmbSpeedPreset)
                        If $sPreset <> _T(41) Then ; 不是"自定义"/Custom
                                Local $aParts = StringSplit($sPreset, " ")
                                If $aParts[0] >= 2 Then
                                        Local $fSpeed = Number(StringReplace($aParts[$aParts[0]], "x", ""))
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
        UpdateStatus(_T(82), True)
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

        UpdateStatus(_T(83), False)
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
                        If $sMoveMode = _T(123) Then ; 距离阈值/Distance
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
                                _AddAction(_T(150), $nCurrentX, $nCurrentY, 0, 0, $nDelay)
                                $g_nLastTime = TimerInit()
                                $nLastX = $nCurrentX
                                $nLastY = $nCurrentY
                        EndIf
                EndIf
        EndIf

        ; 检测鼠标按键（根据用户选择）
        Local $sMouseButtons = GUICtrlRead($g_hCmbMouseButtons)
        If $sMouseButtons = _T(200) Or $sMouseButtons = _T(121) Then ; 左键/Left 或 所有/All
                If $bMouseLeft <> $nLastMouseLeft Then
                        Local $nDelay = Round(TimerDiff($g_nLastTime))
                        _AddAction(_T(151), $nCurrentX, $nCurrentY, 0x01, $bMouseLeft ? _T(154) : _T(155), $nDelay)
                        $g_nLastTime = TimerInit()
                        $nLastMouseLeft = $bMouseLeft
                EndIf
        EndIf
        If $sMouseButtons = _T(201) Or $sMouseButtons = _T(121) Then ; 右键/Right 或 所有/All
                If $bMouseRight <> $nLastMouseRight Then
                        Local $nDelay = Round(TimerDiff($g_nLastTime))
                        _AddAction(_T(151), $nCurrentX, $nCurrentY, 0x02, $bMouseRight ? _T(154) : _T(155), $nDelay)
                        $g_nLastTime = TimerInit()
                        $nLastMouseRight = $bMouseRight
                EndIf
        EndIf
        If $sMouseButtons = _T(202) Or $sMouseButtons = _T(121) Then ; 中键/Middle 或 所有/All
                If $bMouseMiddle <> $nLastMouseMiddle Then
                        Local $nDelay = Round(TimerDiff($g_nLastTime))
                        _AddAction(_T(151), $nCurrentX, $nCurrentY, 0x04, $bMouseMiddle ? _T(154) : _T(155), $nDelay)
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
                                _AddAction(_T(152), 0, 0, $vKey, $bPressed ? _T(154) : _T(155), $nDelay)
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
        If $sType = _T(152) Then ; 键盘按键/Key Press
                $sDisplayKey = $aKeyNames[$nKeyCode]
                If $sDisplayKey = "" Then $sDisplayKey = "0x" & Hex($nKeyCode, 2)
        EndIf
        GUICtrlCreateListViewItem($nCount & "|" & $sType & "|" & $nParam1 & "|" & $nParam2 & "|" & $sDisplayKey & "|" & $sState & "|" & $nDelay, $g_hListView)

        ; 滚动到最新项
        GUICtrlSendMsg($g_hListView, 0x1013, $nCount, 0) ; LVM_ENSUREVISIBLE

        UpdateStatus(_T(82) & " " & _T(193) & ($nCount + 1), True)
EndFunc   ;==>_AddAction

; 播放动作
Func PlayActions()
        If $g_bIsRecording Or $g_bIsPlaying Then Return

        ; 重置手动停止标志
        $g_bWasStoppedManually = False

        Local $nCount = UBound($g_aActions)
        If $nCount = 0 Then
                MsgBox(48, _T(80), _T(81))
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
                Case _T(128) ; 隐藏/Hide
                        GUISetState(@SW_HIDE, $g_hGUI)
                        $bNeedRestore = True
                Case _T(127) ; 最小化/Minimize
                        GUISetState(@SW_MINIMIZE, $g_hGUI)
                        $bNeedRestore = True
                Case _T(126) ; 保持前台/Foreground
                        $bNeedRestore = False
        EndSwitch

        UpdateStatus(_T(84), False)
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
                                Case "鼠标移动", "Mouse Move", _T(150)
                                        MouseMove($nParam1, $nParam2, 0)
                                Case "鼠标按键", "Mouse Click", _T(151)
                                        MouseMove($nParam1, $nParam2, 0)
                                        Switch $nKeyCode
                                                Case 0x01
                                                        If $sState = "按下" Or $sState = "Down" Or $sState = _T(154) Then
                                                                MouseDown("left")
                                                        Else
                                                                MouseUp("left")
                                                        EndIf
                                                Case 0x02
                                                        If $sState = "按下" Or $sState = "Down" Or $sState = _T(154) Then
                                                                MouseDown("right")
                                                        Else
                                                                MouseUp("right")
                                                        EndIf
                                                Case 0x04
                                                        If $sState = "按下" Or $sState = "Down" Or $sState = _T(154) Then
                                                                MouseDown("middle")
                                                        Else
                                                                MouseUp("middle")
                                                        EndIf
                                        EndSwitch
                                Case "键盘按键", "Key Press", _T(152)
                                        If $sState = "按下" Or $sState = "Down" Or $sState = _T(154) Then
                                                _KeyDown($nKeyCode)
                                        Else
                                                _KeyUp($nKeyCode)
                                        EndIf
                                Case "延迟", "Delay", _T(153)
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

        $g_bIsPlaying = False
        UpdateStatus(_T(85), False)

        ; 根据是否被手动停止来显示不同的消息
        Local $bWasManualStop = $g_bWasStoppedManually
        $g_bWasStoppedManually = False ; 重置标志

        If $bWasManualStop Then
                ; 手动停止的情况
                MsgBox(64, _T(85), _T(87))
        Else
                ; 正常完成的情况
                MsgBox(64, _T(85), _T(86))
        EndIf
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
                $g_bWasStoppedManually = True ; 标记为手动停止
                ; 手动停止时立即恢复界面
                GUISetState(@SW_SHOW, $g_hGUI)
                _RestoreKeyboardLayout($g_hOriginalHKL_Play)
                $g_hOriginalHKL_Play = 0
                UpdateStatus(_T(87), False)
                ; 不再显示消息框，让PlayActions函数处理完成提示
        EndIf
EndFunc   ;==>StopPlayback

; 保存动作到文件
Func SaveActions()
        Local $nCount = UBound($g_aActions)
        If $nCount = 0 Then
                MsgBox(48, _T(80), _T(88))
                Return
        EndIf

        Local $sFile = FileSaveDialog(_T(160), @ScriptDir, _T(162), 18, "actions.txt")
        If @error Then Return

        Local $hFile = FileOpen($sFile, 2 + 256) ; 覆盖 + UTF8
        If $hFile = -1 Then
                MsgBox(16, _T(109), _T(89))
                Return
        EndIf

        FileWriteLine($hFile, "# AutoIt 鼠标键盘录制器 v3.7 - 动作记录文件")
        FileWriteLine($hFile, "# 格式: 类型|参数1|参数2|按键名称|按键状态|延迟(ms)")
        FileWriteLine($hFile, "# 创建时间: " & @YEAR & "-" & @MON & "-" & @MDAY & " " & @HOUR & ":" & @MIN & ":" & @SEC)
        FileWriteLine($hFile, "# 屏幕分辨率: " & @DesktopWidth & "x" & @DesktopHeight)
        FileWriteLine($hFile, "")

        ; 使用FileWrite确保每行都有换行符，包括最后一行
        For $i = 0 To $nCount - 1
                Local $sType = $g_aActions[$i][0]
                Local $nKeyCode = $g_aActions[$i][3]

                ; 将虚拟键码转换为可读的按键名称
                Local $sKeyName = ""
                If $sType = "键盘按键" Or $sType = "Key Press" Or $sType = _T(152) Then
                        If $nKeyCode > 0 Then
                                $sKeyName = $aKeyNames[$nKeyCode]
                                If $sKeyName = "" Then $sKeyName = "0x" & Hex($nKeyCode, 2)
                        EndIf
                EndIf

                Local $sLine = $sType & "|" & $g_aActions[$i][1] & "|" & $g_aActions[$i][2] & "|" & $sKeyName & "|" & $g_aActions[$i][4] & "|" & $g_aActions[$i][5]
                If $i = $nCount - 1 Then
                        ; 最后一行确保写入并添加换行符
                        FileWrite($hFile, $sLine & @CRLF)
                Else
                        FileWriteLine($hFile, $sLine)
                EndIf
        Next

        FileClose($hFile)
        MsgBox(64, _T(90), _T(91) & " " & $nCount & " " & _T(92) & @CRLF & $sFile)
EndFunc   ;==>SaveActions

; 从文件加载动作
Func LoadActions()
        Local $sFile = FileOpenDialog(_T(161), @ScriptDir, _T(162), 1)
        If @error Then Return

        Local $hFile = FileOpen($sFile, 256) ; UTF8
        If $hFile = -1 Then
                MsgBox(16, _T(109), "无法打开文件!")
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

                ; 解析动作（兼容旧版本和新版本）
                Local $aParts = StringSplit($sLine, "|")
                If $aParts[0] >= 6 Then
                        ReDim $g_aActions[$nCount + 1][6]
                        $g_aActions[$nCount][0] = $aParts[1]
                        $g_aActions[$nCount][1] = Number($aParts[2])
                        $g_aActions[$nCount][2] = Number($aParts[3])

                        ; 处理按键码/按键名称转换
                        Local $sKeyPart = $aParts[4]
                        Local $nKeyCode = 0

                        ; 检查是否为十六进制格式 (0x54) 或十进制格式 (84) - 旧版本
                        If StringLeft($sKeyPart, 2) = "0x" Then
                                $nKeyCode = Number($sKeyPart)
                        ElseIf StringIsDigit($sKeyPart) Then
                                $nKeyCode = Number($sKeyPart)
                        Else
                                ; 新版本：按键名称转换为虚拟键码
                                $nKeyCode = _GetKeyCodeFromName($sKeyPart)
                        EndIf

                        $g_aActions[$nCount][3] = $nKeyCode
                        $g_aActions[$nCount][4] = $aParts[5]
                        $g_aActions[$nCount][5] = Number($aParts[6])
                        $nCount += 1
                EndIf
        WEnd

        FileClose($hFile)

        RefreshListView()
        UpdateStatus(_T(93), False)
        MsgBox(64, _T(90), _T(94) & " " & $nCount & " " & _T(95))
EndFunc   ;==>LoadActions

; 根据按键名称获取虚拟键码
Func _GetKeyCodeFromName($sKeyName)
        If $sKeyName = "" Or $sKeyName = "0" Then Return 0

        ; 首先尝试从aKeyNames数组反向查找
        For $i = 0 To 255
                If $aKeyNames[$i] = $sKeyName Then
                        Return $i
                EndIf
        Next

        ; 处理功能键 F1-F12
        If StringLeft($sKeyName, 1) = "F" And StringIsDigit(StringMid($sKeyName, 2)) Then
                Local $nFNum = Number(StringMid($sKeyName, 2))
                If $nFNum >= 1 And $nFNum <= 12 Then
                        Return 0x70 + $nFNum - 1
                EndIf
        EndIf

        ; 处理单个字符（A-Z, a-z, 0-9）
        If StringLen($sKeyName) = 1 Then
                Local $c = StringLeft($sKeyName, 1)
                ; 数字 0-9
                If $c >= "0" And $c <= "9" Then
                        Return Asc($c)
                EndIf
                ; 大写字母 A-Z
                If $c >= "A" And $c <= "Z" Then
                        Return Asc($c)
                EndIf
                ; 小写字母 a-z
                If $c >= "a" And $c <= "z" Then
                        Return Asc(StringUpper($c))
                EndIf
        EndIf

        ; 特殊按键名称映射
        Switch $sKeyName
                Case "Space"
                        Return 0x20
                Case "Enter"
                        Return 0x0D
                Case "Tab"
                        Return 0x09
                Case "Esc", "Escape"
                        Return 0x1B
                Case "Backspace"
                        Return 0x08
                Case "Delete"
                        Return 0x2E
                Case "Insert"
                        Return 0x2D
                Case "Left"
                        Return 0x25
                Case "Up"
                        Return 0x26
                Case "Right"
                        Return 0x27
                Case "Down"
                        Return 0x28
                Case "Home"
                        Return 0x24
                Case "End"
                        Return 0x23
                Case "PageUp"
                        Return 0x21
                Case "PageDown"
                        Return 0x22
                Case "Shift"
                        Return 0x10
                Case "Ctrl"
                        Return 0x11
                Case "Alt"
                        Return 0x12
                Case "CapsLock"
                        Return 0x14
                Case "NumLock"
                        Return 0x90
                Case "ScrollLock"
                        Return 0x91
                Case "LShift"
                        Return 0xA0
                Case "RShift"
                        Return 0xA1
                Case "LCtrl"
                        Return 0xA2
                Case "RCtrl"
                        Return 0xA3
                Case "LAlt"
                        Return 0xA4
                Case "RAlt"
                        Return 0xA5
                Case "LWin"
                        Return 0x5B
                Case "RWin"
                        Return 0x5C
                Case "Apps"
                        Return 0x5D
        EndSwitch

        ; 如果找不到，返回0
        Return 0
EndFunc   ;==>_GetKeyCodeFromName

; 清空列表
Func ClearActions()
        If MsgBox(292, _T(96), _T(97)) = 6 Then
                ReDim $g_aActions[0][6]
                GUICtrlSendMsg($g_hListView, 0x1009, 0, 0)
                UpdateStatus(_T(98), False)
                UpdateButtonStates()
        EndIf
EndFunc   ;==>ClearActions

; 上移动作
Func MoveActionUp()
        Local $nSelectedIndex = _GUICtrlListView_GetSelectedIndices($g_hListView)
        If $nSelectedIndex = "" Or $nSelectedIndex = 0 Then Return

        Local $nIndex = Number($nSelectedIndex)
        Local $nCount = UBound($g_aActions)

        If $nCount = 0 Or $nIndex = 0 Then Return

        ; 交换数组元素（逐个元素复制）
        Local $sTempType = $g_aActions[$nIndex][0]
        Local $nTempParam1 = $g_aActions[$nIndex][1]
        Local $nTempParam2 = $g_aActions[$nIndex][2]
        Local $nTempKeyCode = $g_aActions[$nIndex][3]
        Local $sTempState = $g_aActions[$nIndex][4]
        Local $nTempDelay = $g_aActions[$nIndex][5]

        $g_aActions[$nIndex][0] = $g_aActions[$nIndex - 1][0]
        $g_aActions[$nIndex][1] = $g_aActions[$nIndex - 1][1]
        $g_aActions[$nIndex][2] = $g_aActions[$nIndex - 1][2]
        $g_aActions[$nIndex][3] = $g_aActions[$nIndex - 1][3]
        $g_aActions[$nIndex][4] = $g_aActions[$nIndex - 1][4]
        $g_aActions[$nIndex][5] = $g_aActions[$nIndex - 1][5]

        $g_aActions[$nIndex - 1][0] = $sTempType
        $g_aActions[$nIndex - 1][1] = $nTempParam1
        $g_aActions[$nIndex - 1][2] = $nTempParam2
        $g_aActions[$nIndex - 1][3] = $nTempKeyCode
        $g_aActions[$nIndex - 1][4] = $sTempState
        $g_aActions[$nIndex - 1][5] = $nTempDelay

        RefreshListView()
        _GUICtrlListView_SetItemSelected($g_hListView, $nIndex - 1) ; 选中移动后的项
EndFunc   ;==>MoveActionUp

; 下移动作
Func MoveActionDown()
        Local $nSelectedIndex = _GUICtrlListView_GetSelectedIndices($g_hListView)
        If $nSelectedIndex = "" Then Return

        Local $nIndex = Number($nSelectedIndex)
        Local $nCount = UBound($g_aActions)

        If $nCount = 0 Or $nIndex >= $nCount - 1 Then Return

        ; 交换数组元素（逐个元素复制）
        Local $sTempType = $g_aActions[$nIndex][0]
        Local $nTempParam1 = $g_aActions[$nIndex][1]
        Local $nTempParam2 = $g_aActions[$nIndex][2]
        Local $nTempKeyCode = $g_aActions[$nIndex][3]
        Local $sTempState = $g_aActions[$nIndex][4]
        Local $nTempDelay = $g_aActions[$nIndex][5]

        $g_aActions[$nIndex][0] = $g_aActions[$nIndex + 1][0]
        $g_aActions[$nIndex][1] = $g_aActions[$nIndex + 1][1]
        $g_aActions[$nIndex][2] = $g_aActions[$nIndex + 1][2]
        $g_aActions[$nIndex][3] = $g_aActions[$nIndex + 1][3]
        $g_aActions[$nIndex][4] = $g_aActions[$nIndex + 1][4]
        $g_aActions[$nIndex][5] = $g_aActions[$nIndex + 1][5]

        $g_aActions[$nIndex + 1][0] = $sTempType
        $g_aActions[$nIndex + 1][1] = $nTempParam1
        $g_aActions[$nIndex + 1][2] = $nTempParam2
        $g_aActions[$nIndex + 1][3] = $nTempKeyCode
        $g_aActions[$nIndex + 1][4] = $sTempState
        $g_aActions[$nIndex + 1][5] = $nTempDelay

        RefreshListView()
        _GUICtrlListView_SetItemSelected($g_hListView, $nIndex + 1)
EndFunc   ;==>MoveActionDown

; 删除动作
Func DeleteAction()
        Local $nSelectedIndex = _GUICtrlListView_GetSelectedIndices($g_hListView)
        If $nSelectedIndex = "" Then
                MsgBox(48, _T(80), _T(99))
                Return
        EndIf

        Local $nIndex = Number($nSelectedIndex)

        If MsgBox(292, _T(96), _T(100) & ($nIndex + 1) & " " & _T(101)) = 6 Then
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
                UpdateStatus(_T(102), False)
                UpdateButtonStates()
        EndIf
EndFunc   ;==>DeleteAction

; 修改延迟时间
Func EditActionDelay()
        Local $nSelectedIndex = _GUICtrlListView_GetSelectedIndices($g_hListView)
        If $nSelectedIndex = "" Then
                MsgBox(48, _T(80), _T(103))
                Return
        EndIf

        Local $nIndex = Number($nSelectedIndex)
        Local $nCurrentDelay = $g_aActions[$nIndex][5]

        Local $hEditGUI = GUICreate(_T(104), 350, 200, -1, -1, -1, $WS_EX_TOPMOST)
        GUISetFont(10, 400, 0, "Microsoft YaHei")

        GUICtrlCreateLabel(_T(105) & " " & $nCurrentDelay & " ms", 20, 20, 310, 25)
        GUICtrlSetFont(-1, 10, 600)

        GUICtrlCreateLabel(_T(106), 20, 60, 200, 25)
        Local $hInputDelay = GUICtrlCreateInput($nCurrentDelay, 220, 58, 100, 25, $ES_NUMBER)
        GUICtrlSetLimit(-1, 5)
        GUICtrlSetState(-1, $GUI_FOCUS)

        Local $btnOK = GUICtrlCreateButton(_T(107), 60, 110, 100, 35)
        GUICtrlSetBkColor(-1, 0x90EE90)
        Local $btnCancel = GUICtrlCreateButton(_T(108), 180, 110, 100, 35)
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
                                        MsgBox(48, _T(109), _T(110))
                                Else
                                        $g_aActions[$nIndex][5] = $nNewDelay
                                        RefreshListView()
                                        _GUICtrlListView_SetItemSelected($g_hListView, $nIndex)
                                        UpdateStatus(_T(111), False)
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
                MsgBox(48, _T(80), _T(114))
                Return
        EndIf

        Local $nIndex = Number($nSelectedIndex)
        Local $hEditGUI = GUICreate(_T(112), 300, 180, -1, -1, -1, $WS_EX_TOPMOST)
        GUISetFont(10)

        GUICtrlCreateLabel(_T(113), 20, 30, 140, 25)
        Local $hInputDelay = GUICtrlCreateInput("1000", 160, 28, 100, 25, $ES_NUMBER)
        GUICtrlSetLimit(-1, 5)

        Local $btnOK = GUICtrlCreateButton(_T(107), 50, 90, 80, 35)
        Local $btnCancel = GUICtrlCreateButton(_T(108), 150, 90, 80, 35)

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
                                        MsgBox(48, _T(109), _T(110))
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
                                        $g_aActions[$nIndex][0] = _T(153)
                                        $g_aActions[$nIndex][1] = 0
                                        $g_aActions[$nIndex][2] = 0
                                        $g_aActions[$nIndex][3] = 0
                                        $g_aActions[$nIndex][4] = ""
                                        $g_aActions[$nIndex][5] = $nDelay

                                        RefreshListView()
                                        _GUICtrlListView_SetItemSelected($g_hListView, $nIndex)
                                        UpdateStatus(_T(115), False)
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
                Local $sType = $g_aActions[$i][0]
                Local $sState = $g_aActions[$i][4]

                ; 转换类型名称为当前语言
                If $sType = "鼠标移动" Or $sType = "Mouse Move" Then
                        $sType = _T(150)
                ElseIf $sType = "鼠标按键" Or $sType = "Mouse Click" Then
                        $sType = _T(151)
                ElseIf $sType = "键盘按键" Or $sType = "Key Press" Then
                        $sType = _T(152)
                        $sDisplayKey = $aKeyNames[$g_aActions[$i][3]]
                        If $sDisplayKey = "" Then $sDisplayKey = "0x" & Hex($g_aActions[$i][3], 2)
                ElseIf $sType = "延迟" Or $sType = "Delay" Then
                        $sType = _T(153)
                EndIf

                ; 转换状态为当前语言
                If $sState = "按下" Or $sState = "Down" Then
                        $sState = _T(154)
                ElseIf $sState = "释放" Or $sState = "Up" Then
                        $sState = _T(155)
                EndIf

                GUICtrlCreateListViewItem($i & "|" & $sType & "|" & $g_aActions[$i][1] & "|" & $g_aActions[$i][2] & "|" & $sDisplayKey & "|" & $sState & "|" & $g_aActions[$i][5], $g_hListView)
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
                GUICtrlSetData($g_hLabelStatus, _T(190) & $sStatus & " | " & _T(193) & $nCount)
        Else
                GUICtrlSetData($g_hLabelStatus, _T(190) & $sStatus & " | " & _T(192) & $nCount)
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
        Local $sPresetName = _T(41) ; 自定义/Custom

        Switch $fSpeed
                Case 0.25
                        $sSpeedDesc = _T(140)
                        $sPresetName = StringFormat(_T(140) & " %.2fx", $fSpeed)
                        $nColor = 0x1E90FF ; 道奇蓝
                Case 0.5
                        $sSpeedDesc = _T(141)
                        $sPresetName = StringFormat(_T(141) & " %.1fx", $fSpeed)
                        $nColor = 0x4682B4 ; 钢蓝
                Case 1.0
                        $sSpeedDesc = _T(142)
                        $sPresetName = StringFormat(_T(142) & " %.1fx", $fSpeed)
                        $nColor = 0x32CD32 ; 酸橙绿
                Case 1.5
                        $sSpeedDesc = _T(143)
                        $sPresetName = StringFormat(_T(143) & " %.1fx", $fSpeed)
                        $nColor = 0xFFA500 ; 橙色
                Case 2.0
                        $sSpeedDesc = _T(144)
                        $sPresetName = StringFormat(_T(144) & " %.1fx", $fSpeed)
                        $nColor = 0xFF4500 ; 橙红色
                Case 3.0
                        $sSpeedDesc = _T(145)
                        $sPresetName = StringFormat(_T(145) & " %.1fx", $fSpeed)
                        $nColor = 0xFF0000 ; 红色
                Case Else
                        ; 自定义速度，根据范围确定描述
                        If $fSpeed < 0.25 Then
                                $sSpeedDesc = _T(140)
                                $nColor = 0x1E90FF
                        ElseIf $fSpeed < 0.75 Then
                                $sSpeedDesc = _T(141)
                                $nColor = 0x4682B4
                        ElseIf $fSpeed < 1.25 Then
                                $sSpeedDesc = _T(142)
                                $nColor = 0x32CD32
                        ElseIf $fSpeed < 1.75 Then
                                $sSpeedDesc = _T(143)
                                $nColor = 0xFFA500
                        ElseIf $fSpeed < 2.5 Then
                                $sSpeedDesc = _T(144)
                                $nColor = 0xFF4500
                        Else
                                $sSpeedDesc = _T(145)
                                $nColor = 0xFF0000
                        EndIf
        EndSwitch

        ; 更新速度预设下拉菜单
        GUICtrlSetData($g_hCmbSpeedPreset, $sPresetName)

        ; 更新速度预览标签
        GUICtrlSetData($g_hLabelSpeedPreview, _T(194) & StringFormat("%.1fx (%s)", $fSpeed, $sSpeedDesc))
        GUICtrlSetColor($g_hLabelSpeedPreview, $nColor)

        ; 在状态栏显示速度信息
        Local $nCount = UBound($g_aActions)
        If Not $g_bIsRecording And Not $g_bIsPlaying Then
                GUICtrlSetData($g_hLabelStatus, _T(190) & _T(195) & $sSpeedDesc & " (" & $fSpeed & "x) | " & _T(192) & $nCount)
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
                        Case $g_btnLang
                                ToggleLanguage()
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
