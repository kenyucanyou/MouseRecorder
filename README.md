# 🖱️ Mouse & Keyboard Macro Recorder
### 中文界面
<img width="952" height="706" alt="image" src="https://github.com/user-attachments/assets/817addfc-b934-4630-b071-f959e6262774" />

### English Interface
<img width="952" height="705" alt="image" src="https://github.com/user-attachments/assets/0570d291-c934-4fbe-958e-11e03c7386ca" />


# 🖱️ 鼠标键盘宏录制工具

A lightweight **Mouse and Keyboard Macro Recorder** built with **AutoIt**.
It allows users to **record, save, edit, and replay mouse and keyboard actions** with precise timing.

这是一个使用 **AutoIt 开发的轻量级鼠标键盘宏录制工具**，
可以 **记录、保存、编辑并回放鼠标和键盘操作**，并保持精确的时间间隔。

---

# ✨ Features | 功能特点

## 🎥 Mouse Action Recording

### 鼠标操作录制

Record real-time mouse actions including:

支持记录以下鼠标操作：

* Mouse movement
* Left click / Right click
* Mouse button press & release
* Precise cursor coordinates

包括：

* 鼠标移动
* 左键点击 / 右键点击
* 鼠标按下与释放
* 精确坐标记录

---

## ⌨ Keyboard Recording

### 键盘录制

Supports recording common keyboard input:

支持记录常见键盘输入：

* English letters `A-Z`
* Numbers `0-9`
* `Enter`
* `.` (period)

支持：

* 英文字母 `A-Z`
* 数字 `0-9`
* 回车键
* 英文句号

---

## ⏱ Precise Timing Replay

### 精确时间回放

Each action records the **exact execution time**, allowing playback to reproduce the original user behavior.
During playback, pressing the **ESC** key can forcibly interrupt or stop playback.

每个操作都会记录 **精确时间间隔**，回放时可以真实还原用户操作节奏。
在回放运行过程中，按下 **ESC** 键，能够强制中断、停止回放。

---

## 🔁 Macro Loop Playback

### 宏循环播放

Macros can be repeated multiple times.

宏可以设置循环执行次数。

Useful for:

适用于：

* Automated testing
* Repetitive tasks
* Game automation
* Data entry automation

---

## 💾 Macro Save & Load

### 宏文件保存与加载

Recorded macros can be saved to a file and loaded later.

录制的宏可以保存到文件并随时加载。

Macro format:

宏文件格式：

```
time | action | x | y
```

Example:

示例：

```
120|move|520|420
180|left_down|520|420
210|left_up|520|420
```

---

## 🌐 Bilingual Interface

### 双语界面

The software supports:

软件支持：

* English interface
* Chinese interface

方便不同用户使用。

---

## 🎛 Visual Macro Timeline

### 可视化宏时间轴

All recorded actions are displayed in a **ListView timeline**.

所有操作会显示在 **时间轴列表中**，包括：

* Time
* Action
* Mouse coordinates

方便查看和调试宏操作。

---

# 🚀 Use Cases | 使用场景

This tool is useful for:

该工具适用于：

### Automation

* repetitive office tasks
* automated mouse operations

### Testing

* GUI automation testing
* software behavior testing

### Productivity

* repetitive clicking tasks
* workflow automation

---

# 🧠 Technical Highlights

# 技术亮点

## ⚡ Lightweight

The compiled executable is **very small (< 1MB)**.

编译后的程序 **非常小 (<1MB)**。

---

## ⚡ No Dependencies

No installation required.

无需安装依赖。

---

## ⚡ Built with AutoIt

Advantages:

* native Windows automation
* fast execution
* very small binary size

---

## ⚡ Efficient Event Recording

Uses high-frequency polling:

```
AdlibRegister("CaptureMouse", 20)
```

Captures user input every **20ms** for accurate recording.

---

# 📦 Example Workflow

# 使用流程

```
Start Recording
        ↓
Perform Mouse / Keyboard Actions
        ↓
Stop Recording
        ↓
Save Macro
        ↓
Replay Macro
```

---

# ⌨ Hotkeys | 快捷键

| Key | Function        |
| --- | --------------- |
| F2  | Start Recording |
| F3  | Stop Recording  |
| F4  | Play Macro      |
| ESC | Stop Playback   |

---

# 📂 Macro File Format

# 宏文件格式

```
time | action | x | y
```

Example:

```
120|move|600|300
180|left_down|600|300
210|left_up|600|300
```

---

# 📜 License

MIT License

---

# ⭐ Project Goals

# 项目目标

Create a **simple but powerful automation tool** that helps users record and replay repetitive actions efficiently.

创建一个 **简单但强大的自动化工具**，帮助用户高效完成重复操作。

