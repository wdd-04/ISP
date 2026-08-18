# Ti60F225 AD2020 HDMI Display 30FPS

基于 **Efinix Ti60F225** FPGA 的 MIPI 摄像头采集 + ISP 图像处理 + HDMI 显示项目，支持 **AD2020 传感器（1280×960）30FPS** 输出。

## 功能链路

```
MIPI CSI 摄像头 → ISP 流水线 → DDR 帧缓存 → HDMI/DSI/VGA 显示
```

**ISP 模块**（`src/`）：BLC 黑电平校正、AWB 自动白平衡、AEC 自动曝光、Demosaic 去马赛克、2D/时域去噪、锐化、Gamma 校正、CSC 色彩空间转换、亮度/对比度/饱和度调节。

**支持传感器**：AD2020、AR0135、MT9M001、SC130GS（`src/cmos_i2c/`）。

**显示输出**：HDMI（`src/hdmi_ip/`）、DSI（`src/dsi/`）、VGA（`src/vga_display/`）、LVDS（`src/lvds/`）、LCD。

## 目录结构
```
ISP/
├── .git/                     # Git 版本控制
├── ip/                       # Efinity IP 核（FIFO / BRAM / DDR / CSI-RX / DSI-TX 等）
├── outflow/                  # 编译输出（bit / bin / hex 比特流文件）
├── src/                      # RTL 源代码
│   ├── axi/                  #   AXI 总线接口
│   ├── cmos_i2c/             #   CMOS 传感器 I2C 配置
│   ├── common_uese/          #   通用复用模块
│   ├── denoise/              #   去噪模块
│   ├── dsi/                  #   MIPI DSI 显示输出
│   ├── gamma/                #   Gamma 校正
│   ├── hdmi_ip/              #   HDMI 输出 IP
│   ├── isp/                  #   ISP 核心处理
│   ├── isp_dpc/              #   坏点校正（Defect Pixel Correction）
│   ├── isp_ee/               #   边缘增强（Edge Enhancement）
│   ├── lvds/                 #   LVDS 接口
│   ├── sharpening/           #   锐化模块
│   ├── uart_index/           #   UART 串口
│   ├── vga_display/          #   VGA 显示输出
│   ├── AEC.v / AEC1103.v     #   自动曝光控制
│   ├── awb.v                 #   自动白平衡
│   ├── BLC.v                 #   黑电平校正
│   ├── isp_demosaic.v        #   去马赛克（Bayer→RGB）
│   ├── isp_csc.v             #   色彩空间转换
│   ├── isp_2dnr.v / isp_bnr.v #  2D 降噪 / Bayer 降噪
│   ├── Brightness_adjustment.v / contrast_adj.v  # 亮度 / 对比度调整
│   ├── ddr_rw_ctrl.v         #   DDR 读写控制
│   ├── lcd_display.v / lcd_driver.v / lcd_para.v  # LCD 显示驱动
│   └── axi4_ctrl.v           #   AXI4 控制模块
├── example_top.v             # 顶层模块
├── isp_ctrl_1027.py          # ISP 寄存器配置脚本（Python）
├── start.cmd                 # 工程启动脚本
├── Ti60_Demo.xml             # Efinity 工程文件
├── Ti60_Demo.peri.xml        # 外设配置
├── Ti60_Demo.pt.sdc          # 时序约束文件
└── README.md                 # 项目说明
```

## 开发环境

- **器件**：Efinix Trion Titanium Ti60F225
- **工具**：Efinity IDE
- **语言**：Verilog
