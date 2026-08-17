# Ti60F225 AD2020 HDMI Display 30FPS

基于 **Efinix Ti60F225** FPGA 的 MIPI 摄像头采集 + ISP 图像处理 + HDMI 显示项目，默认支持 **AD2020 传感器（1280×960）30FPS** 输出。

> 仓库：`https://github.com/wdd-04/our_Ti60F225_AD2020_HDMI_Display_30FPS.git`

## 功能链路

```
MIPI CSI 摄像头 → ISP 流水线 → DDR 帧缓存 → HDMI/DSI/VGA 显示
```

**ISP 模块**（`src/`）：BLC 黑电平校正、AWB 自动白平衡、AEC 自动曝光、Demosaic 去马赛克、2D/时域去噪、锐化、Gamma 校正、CSC 色彩空间转换、亮度/对比度/饱和度调节。

**支持传感器**：AD2020、AR0135、MT9M001、SC130GS（`src/cmos_i2c/`）。

**显示输出**：HDMI（`src/hdmi_ip/`）、DSI（`src/dsi/`）、VGA（`src/vga_display/`）、LVDS（`src/lvds/`）、LCD。

## 目录结构

| 目录 | 说明 |
|------|------|
| `src/` | RTL 源码：ISP、HDMI/DSI/VGA 驱动、I2C 传感器配置、DDR 控制、UART、AXI 等 |
| `ip/` | Efinity IP 核：CSI RX、DSI TX、DDR 控制器、FIFO、BRAM、除法器等 |
| `work_syn/` `work_pnr/` `work_pt/` `work_dbg/` | Efinity 综合/布局布线/时序/调试工作目录 |
| `outflow/` | 编译输出（比特流等） |
| `word_extract/` | 字库提取工具（PCtoLCD） |
| `isp_ctrl_1027.py` | ISP 参数控制脚本 |
| `example_top.v` | 工程顶层 |
| `Ti60_Demo.xml` / `.pt.sdc` / `.peri.xml` | Efinity 工程与约束文件 |

## 开发环境

- **器件**：Efinix Trion Titanium Ti60F225
- **工具**：Efinity IDE
- **语言**：Verilog
