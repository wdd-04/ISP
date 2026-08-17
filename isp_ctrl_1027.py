import sys
import serial
import time
from serial.tools import list_ports
from PySide6.QtWidgets import (QApplication, QWidget, QVBoxLayout, QLabel, 
                               QSlider, QHBoxLayout, QGroupBox, QPushButton, 
                               QComboBox, QTextBrowser, QGridLayout, QScrollArea, QCheckBox)
from PySide6.QtCore import QTimer, Qt
from PySide6.QtGui import QIcon

class FPGA_ISP_Controller(QWidget):
    def __init__(self):
        super().__init__()
        self.ser = serial.Serial()
        
        # 参数配置 - 将所有参数统一管理
        self.parameter_configs = {
            # 亮度相关参数
            'brightness1': {
                'name': '亮度增加',
                'default': 0,
                'cmd': 0x42,  # 'B'
                'range': (0, 255),
                'module': 'brightness',
                'color': 'lightblue'
            },
            'brightness2': {
                'name': '亮度减少', 
                'default': 0,
                'cmd': 0x43,  # 'C'
                'range': (0, 255),
                'module': 'brightness',
                'color': 'lightcoral'
            },
            
            # 白平衡相关参数
            'red_gain': {
                'name': '红色增益',
                'default': 0,
                'cmd': 0x52,  # 'R'
                'range': (0, 255),
                'module': 'awb',
                'color': 'red'
            },
            'green_gain': {
                'name': '绿色增益',
                'default': 0,
                'cmd': 0x48,  # 'H'
                'range': (0, 255),
                'module': 'awb',
                'color': 'green'
            },
            'blue_gain': {
                'name': '蓝色增益',
                'default': 0,
                'cmd': 0x55,  # 'U'
                'range': (0, 255),
                'module': 'awb',
                'color': 'blue'
            },
            
            # 其他ISP参数
            'contrast': {
                'name': '对比度',
                'default': 160,
                'cmd': 0x44,  # 'D'
                'range': (0, 255),
                'module': 'contrast',
                'color': 'lightblue'
            },
            'saturation': {
                'name': '饱和度',
                'default': 128,
                'cmd': 0x53,  # 'S'
                'range': (0, 255),
                'module': 'saturation',
                'color': 'lightblue'
            },
            'blacklevel': {
                'name': '黑电平',
                'default': 15,
                'cmd': 0x4C,  # 'L'
                'range': (0, 255),
                'module': 'blacklevel',
                'color': 'lightblue'
            }
        }
        
        # 特殊参数配置（有特殊值的参数）
        self.special_parameter_configs = {
            'gamma': {
                'name': 'Gamma',
                'default': 14,
                'cmd': 0x47,  # 'G'
                'values': [8, 12, 14, 16, 18, 20, 22, 24, 26],
                'value_names': [f"{val} (Gamma {val/10:.1f})" for val in [8, 12, 14, 16, 18, 20, 22, 24, 26]],
                'info': "Gamma值对应关系: 0.8, 1.2, 1.4, 1.6, 1.8, 2.0, 2.2, 2.4, 2.6",
                'module': 'gamma',
                'color': 'lightblue'
            },
            'nr_level': {
                'name': '降噪等级',
                'default': 2,
                'cmd': 0x4E,  # 'N'
                'values': [0, 1, 2, 3, 4],
                'value_names': ["0 (关闭)", "1 (弱)", "2 (中)", "3 (强)", "4 (最强)"],
                'info': "降噪等级: 0(关闭), 1(弱), 2(中), 3(强), 4(最强)",
                'module': 'denoise',
                'color': 'lightblue'
            }
        }
        
        # 模块开关配置 - 按照指定顺序排列
        self.module_configs = {
            'blacklevel': {'name': '黑电平校正模块', 'cmd': 0x6C}, # 'l'
            'denoise': {'name': '降噪模块', 'cmd': 0x6E},     # 'n'
            'awb': {'name': '自动白平衡模块', 'cmd': 0x77},    # 'w'
            'aec': {'name': '自动曝光模块', 'cmd': 0x61},     # 'a'
            'contrast': {'name': '对比度模块', 'cmd': 0x63},   # 'c'
            'saturation': {'name': '饱和度模块', 'cmd': 0x73}, # 's'
            'brightness': {'name': '亮度模块', 'cmd': 0x62},  # 'b'
            'gamma': {'name': 'Gamma模块', 'cmd': 0x67},      # 'g'
            'sharpen': {'name': '锐化模块', 'cmd': 0x70},     # 'p'
            'ee': {'name': '边缘增强模块', 'cmd': 0x65},      # 'e'
            'dpc': {'name': '坏点矫正模块', 'cmd': 0x64},     # 'd'
        }
        
        # 初始化模块开关状态
        self.module_enable = {module: True for module in self.module_configs.keys()}
        
        self.init_ui()
        self.uart_init()
        self.port_check()

    def init_ui(self):
        self.setWindowTitle("内窥镜ISP控制器")
        self.setFixedSize(750, 900)
        
        # 主布局
        main_layout = QVBoxLayout()
        
        # 串口控制组
        uart_groupbox = self.create_uart_groupbox()
        main_layout.addWidget(uart_groupbox)
        
        # 添加全局控制按钮
        global_control_layout = QHBoxLayout()
        self.enable_all_btn = QPushButton("全部启用")
        self.disable_all_btn = QPushButton("全部禁用")
        
        # 设置按钮样式
        button_style = """
            QPushButton {
                background-color: #3498db;
                color: white;
                border: none;
                padding: 8px 16px;
                border-radius: 4px;
                font-weight: bold;
            }
            QPushButton:hover {
                background-color: #2980b9;
            }
            QPushButton:pressed {
                background-color: #21618c;
            }
        """
        self.enable_all_btn.setStyleSheet(button_style)
        self.disable_all_btn.setStyleSheet(button_style.replace("#3498db", "#e74c3c").replace("#2980b9", "#c0392b").replace("#21618c", "#a93226"))
        
        global_control_layout.addWidget(self.enable_all_btn)
        global_control_layout.addWidget(self.disable_all_btn)
        global_control_layout.addStretch()
        
        main_layout.addLayout(global_control_layout)
        
        # 创建滚动区域用于容纳所有参数
        scroll_area = QScrollArea()
        scroll_area.setWidgetResizable(True)
        scroll_content = QWidget()
        scroll_layout = QVBoxLayout(scroll_content)
        
        # 创建所有参数控件
        self.create_all_parameters(scroll_layout)
        
        scroll_area.setWidget(scroll_content)
        main_layout.addWidget(scroll_area)
        
        # 信息显示区域
        self.text_browser = QTextBrowser()
        self.text_browser.setMaximumHeight(150)
        main_layout.addWidget(self.text_browser)
        
        self.setLayout(main_layout)

    def create_uart_groupbox(self):
        """创建串口控制组"""
        uart_groupbox = QGroupBox("串口设置")
        uart_layout = QGridLayout()
        
        # 串口选择
        uart_layout.addWidget(QLabel("串口:"), 0, 0)
        self.uart_combo = QComboBox()
        uart_layout.addWidget(self.uart_combo, 0, 1)
        self.detect_btn = QPushButton("检测串口")
        uart_layout.addWidget(self.detect_btn, 0, 2)
        
        # 波特率选择
        uart_layout.addWidget(QLabel("波特率:"), 1, 0)
        self.baudrate_combo = QComboBox()
        self.baudrate_combo.addItems(["115200", "9600", "460800"])
        self.baudrate_combo.setCurrentText("115200")
        uart_layout.addWidget(self.baudrate_combo, 1, 1)
        
        # 控制按钮
        self.open_btn = QPushButton("打开串口")
        uart_layout.addWidget(self.open_btn, 2, 1)
        self.close_btn = QPushButton("关闭串口")
        self.close_btn.setEnabled(False)
        uart_layout.addWidget(self.close_btn, 2, 2)
        
        # 复位按钮
        self.reset_btn = QPushButton("复位到默认值")
        self.reset_btn.setEnabled(False)
        uart_layout.addWidget(self.reset_btn, 2, 3)
        
        uart_groupbox.setLayout(uart_layout)
        return uart_groupbox

    def create_all_parameters(self, parent_layout):
        """创建所有参数控件"""
        # 按模块分组参数
        module_parameters = {}
        
        # 收集普通参数
        for param_id, config in self.parameter_configs.items():
            module_name = config['module']
            if module_name not in module_parameters:
                module_parameters[module_name] = []
            module_parameters[module_name].append((param_id, config))
        
        # 收集特殊参数
        for param_id, config in self.special_parameter_configs.items():
            module_name = config['module']
            if module_name not in module_parameters:
                module_parameters[module_name] = []
            module_parameters[module_name].append((param_id, config))
        
        # 为每个模块创建控件（按照指定顺序）
        for module_id, module_config in self.module_configs.items():
            parameters = module_parameters.get(module_id, [])
            self.create_module_group(module_id, module_config, parameters, parent_layout)

    def create_module_group(self, module_id, module_config, parameters, parent_layout):
        """创建模块组"""
        group = QGroupBox()
        group_layout = QVBoxLayout()
        
        # 模块标题行（包含模块名称和开关）
        title_layout = QHBoxLayout()
        
        # 模块名称和开关
        module_label = QLabel(f"<b>{module_config['name']}</b>")
        module_label.setStyleSheet("font-size: 14px; color: #2c3e50;")
        title_layout.addWidget(module_label)
        
        title_layout.addStretch()
        
        # 模块开关
        enable_cb = QCheckBox("启用")
        enable_cb.setChecked(self.module_enable[module_id])
        enable_cb.setStyleSheet("QCheckBox { font-weight: bold; }")
        title_layout.addWidget(enable_cb)
        
        group_layout.addLayout(title_layout)
        
        # 如果有参数，添加分隔线和参数控件
        if parameters:
            # 添加分隔线
            line = QWidget()
            line.setFixedHeight(1)
            line.setStyleSheet("background-color: #ddd;")
            group_layout.addWidget(line)
            
            # 为每个参数创建控件
            for param_id, config in parameters:
                if param_id in self.special_parameter_configs:
                    self.create_special_parameter_control(param_id, config, group_layout)
                else:
                    self.create_standard_parameter_control(param_id, config, group_layout)
        else:
            # 没有参数的模块，显示提示信息
            no_params_label = QLabel("该模块无需参数调整")
            no_params_label.setStyleSheet("color: #666; font-style: italic;")
            no_params_label.setAlignment(Qt.AlignCenter)
            group_layout.addWidget(no_params_label)
        
        group.setLayout(group_layout)
        parent_layout.addWidget(group)
        
        # 保存模块开关引用
        setattr(self, f"{module_id}_enable_cb", enable_cb)

    def create_standard_parameter_control(self, param_id, config, parent_layout):
        """创建标准参数控件（0-255范围）"""
        # 创建参数组
        param_widget = QWidget()
        param_layout = QVBoxLayout(param_widget)
        param_layout.setContentsMargins(5, 5, 5, 5)
        
        # 标签和值显示行
        label_layout = QHBoxLayout()
        label_layout.addWidget(QLabel(f"{config['name']}:"))
        
        # 值显示标签
        value_label = QLabel(str(config['default']))
        value_label.setFixedWidth(30)
        value_label.setStyleSheet("font-weight: bold; color: #2980b9;")
        label_layout.addWidget(value_label)
        
        label_layout.addStretch()
        param_layout.addLayout(label_layout)
        
        # 滑块 - 使用美化的样式
        slider = QSlider(Qt.Horizontal)
        slider.setMinimum(config['range'][0])
        slider.setMaximum(config['range'][1])
        slider.setValue(config['default'])
        
        # 根据参数类型设置颜色
        color = config.get('color', 'lightblue')
        slider.setStyleSheet(self.get_slider_style(color, True))
        param_layout.addWidget(slider)
        
        # 输入区域（去掉设置按钮，只保留输入框）
        input_layout = QHBoxLayout()
        input_layout.addWidget(QLabel("直接设置:"))
        
        # 可编辑的下拉框
        entry = QComboBox()
        entry.setEditable(True)
        step = 10  # 步长为10
        entry.addItems([str(i) for i in range(config['range'][0], config['range'][1] + 1, step)])
        entry.setCurrentText(str(config['default']))
        entry.setFixedWidth(80)
        input_layout.addWidget(entry)
        
        input_layout.addStretch()
        param_layout.addLayout(input_layout)
        
        parent_layout.addWidget(param_widget)
        
        # 保存控件引用（去掉设置按钮的引用）
        setattr(self, f"{param_id}_value_label", value_label)
        setattr(self, f"{param_id}_slider", slider)
        setattr(self, f"{param_id}_entry", entry)

    def create_special_parameter_control(self, param_id, config, parent_layout):
        """创建特殊参数控件（有预设值）"""
        # 创建参数组
        param_widget = QWidget()
        param_layout = QVBoxLayout(param_widget)
        param_layout.setContentsMargins(5, 5, 5, 5)
        
        # 添加说明信息
        if 'info' in config:
            info_label = QLabel(config['info'])
            info_label.setStyleSheet("color: #666; font-size: 10px; background-color: #f8f9fa; padding: 2px;")
            info_label.setWordWrap(True)
            param_layout.addWidget(info_label)
        
        # 标签和值显示行
        label_layout = QHBoxLayout()
        label_layout.addWidget(QLabel(f"{config['name']}:"))
        
        # 值显示标签
        value_label = QLabel(str(config['default']))
        value_label.setFixedWidth(30)
        value_label.setStyleSheet("font-weight: bold; color: #2980b9;")
        label_layout.addWidget(value_label)
        
        label_layout.addStretch()
        param_layout.addLayout(label_layout)
        
        # 滑块 - 使用美化的样式
        slider = QSlider(Qt.Horizontal)
        slider.setMinimum(0)
        slider.setMaximum(len(config['values']) - 1)
        default_index = config['values'].index(config['default'])
        slider.setValue(default_index)
        
        # 根据参数类型设置颜色
        color = config.get('color', 'lightblue')
        slider.setStyleSheet(self.get_slider_style(color, True))
        param_layout.addWidget(slider)
        
        # 选择区域（去掉设置按钮）
        input_layout = QHBoxLayout()
        input_layout.addWidget(QLabel(f"选择{config['name']}:"))
        
        # 下拉框
        combo = QComboBox()
        for value_name in config['value_names']:
            combo.addItem(value_name)
        combo.setCurrentIndex(default_index)
        combo.setFixedWidth(150)
        input_layout.addWidget(combo)
        
        input_layout.addStretch()
        param_layout.addLayout(input_layout)
        
        parent_layout.addWidget(param_widget)
        
        # 保存控件引用（去掉设置按钮的引用）
        setattr(self, f"{param_id}_value_label", value_label)
        setattr(self, f"{param_id}_slider", slider)
        setattr(self, f"{param_id}_combo", combo)

    def get_slider_style(self, color_name, is_enabled=True):
        """获取美化的滑块样式"""
        # 定义颜色映射
        color_map = {
            'lightblue': '#87CEEB',
            'lightcoral': '#F08080',
            'red': '#FF6B6B',
            'green': '#51CF66',
            'blue': '#339AF0',
            'gray': '#ADB5BD'
        }
        
        # 禁用状态使用灰色
        if not is_enabled:
            handle_color = color_map['gray']
            groove_color = '#E9ECEF'
            handle_border = '#CED4DA'
        else:
            handle_color = color_map.get(color_name, color_map['lightblue'])
            groove_color = '#DEE2E6'
            handle_border = 'white'
        
        return f"""
            QSlider::groove:horizontal {{
                border: none;
                background: {groove_color};
                height: 4px;
                border-radius: 2px;
            }}
            
            QSlider::sub-page:horizontal {{
                background: qlineargradient(x1:0, y1:0, x2:1, y2:0,
                    stop:0 {handle_color}, stop:1 {handle_color});
                height: 4px;
                border-radius: 2px;
            }}
            
            QSlider::add-page:horizontal {{
                background: {groove_color};
                height: 4px;
                border-radius: 2px;
            }}
            
            QSlider::handle:horizontal {{
                background: {handle_color};
                border: 2px solid {handle_border};
                width: 12px;
                height: 12px;
                margin: -4px 0;
                border-radius: 6px;
            }}
            
            QSlider::handle:horizontal:hover {{
                background: {handle_color};
                border: 2px solid {handle_border};
                width: 14px;
                height: 14px;
                margin: -5px 0;
                border-radius: 7px;
            }}
            
            QSlider::handle:horizontal:pressed {{
                background: white;
                border: 2px solid {handle_color};
            }}
        """

    def update_slider_style(self, param_id, is_enabled):
        """更新滑块样式"""
        if hasattr(self, f"{param_id}_slider"):
            slider = getattr(self, f"{param_id}_slider")
            
            # 获取参数配置
            config = None
            if param_id in self.parameter_configs:
                config = self.parameter_configs[param_id]
            elif param_id in self.special_parameter_configs:
                config = self.special_parameter_configs[param_id]
            
            if config:
                color = config.get('color', 'lightblue')
                slider.setStyleSheet(self.get_slider_style(color, is_enabled))

    def uart_init(self):
        """初始化串口和信号连接"""
        # 连接信号槽 - 串口部分
        self.detect_btn.clicked.connect(self.port_check)
        self.open_btn.clicked.connect(self.port_open)
        self.close_btn.clicked.connect(self.port_close)
        self.reset_btn.clicked.connect(self.reset_to_default)
        
        # 连接全局控制按钮
        self.enable_all_btn.clicked.connect(self.enable_all_modules)
        self.disable_all_btn.clicked.connect(self.disable_all_modules)
        
        # 连接模块开关信号 - 只连接存在的控件
        for module_id in self.module_configs.keys():
            if hasattr(self, f"{module_id}_enable_cb"):
                cb = getattr(self, f"{module_id}_enable_cb")
                cb.stateChanged.connect(lambda state, mod=module_id: self.on_module_enable_changed(mod, state))
        
        # 连接普通参数信号（去掉设置按钮的信号连接）
        for param_id, config in self.parameter_configs.items():
            slider = getattr(self, f"{param_id}_slider")
            entry = getattr(self, f"{param_id}_entry")
            
            slider.valueChanged.connect(lambda v, pid=param_id: self.on_parameter_changed(pid, v))
            entry.currentTextChanged.connect(lambda t, pid=param_id: self.on_entry_changed(pid, t))
        
        # 连接特殊参数信号（去掉设置按钮的信号连接）
        for param_id, config in self.special_parameter_configs.items():
            slider = getattr(self, f"{param_id}_slider")
            combo = getattr(self, f"{param_id}_combo")
            
            slider.valueChanged.connect(lambda v, pid=param_id: self.on_special_slider_changed(pid, v))
            combo.currentIndexChanged.connect(lambda v, pid=param_id: self.on_special_combo_changed(pid, v))
        
        # 初始化控件状态
        for module_id in self.module_configs.keys():
            if module_id in self.module_enable:
                self.update_control_state(module_id, self.module_enable[module_id])

    def enable_all_modules(self):
        """启用所有模块"""
        for module_id in self.module_configs.keys():
            if hasattr(self, f"{module_id}_enable_cb"):
                cb = getattr(self, f"{module_id}_enable_cb")
                cb.setChecked(True)
                
        self.text_browser.append("已启用所有模块")
        
    def disable_all_modules(self):
        """禁用所有模块"""
        for module_id in self.module_configs.keys():
            if hasattr(self, f"{module_id}_enable_cb"):
                cb = getattr(self, f"{module_id}_enable_cb")
                cb.setChecked(False)
                
        self.text_browser.append("已禁用所有模块")

    def on_module_enable_changed(self, module_name, state):
        """模块开关状态变化时的回调"""
        is_enabled = (state == 2)  # Qt.Checked
        self.module_enable[module_name] = is_enabled
        
        # 更新对应模块的控件状态
        self.update_control_state(module_name, is_enabled)
        
        if self.ser.isOpen():
            self.send_module_enable_value(module_name, is_enabled)

    def update_control_state(self, module_name, is_enabled):
        """更新模块对应控件的启用/禁用状态"""
        # 根据模块名称启用/禁用对应的参数控件
        if module_name == 'brightness':
            params = ['brightness1', 'brightness2']
        elif module_name == 'awb':
            params = ['red_gain', 'green_gain', 'blue_gain']
        elif module_name == 'contrast':
            params = ['contrast']
        elif module_name == 'saturation':
            params = ['saturation']
        elif module_name == 'blacklevel':
            params = ['blacklevel']
        elif module_name == 'gamma':
            params = ['gamma']
        elif module_name == 'denoise':
            params = ['nr_level']
        else:
            params = []  # 其他模块没有参数控件
        
        for param_id in params:
            if hasattr(self, f"{param_id}_slider"):
                slider = getattr(self, f"{param_id}_slider")
                slider.setEnabled(is_enabled)
                self.update_slider_style(param_id, is_enabled)
                
            if hasattr(self, f"{param_id}_entry"):
                getattr(self, f"{param_id}_entry").setEnabled(is_enabled)
            if hasattr(self, f"{param_id}_combo"):
                getattr(self, f"{param_id}_combo").setEnabled(is_enabled)

    def send_module_enable_value(self, module_name, is_enabled):
        """发送模块开关状态到FPGA"""
        if self.ser.isOpen():
            try:
                cmd_byte = self.module_configs[module_name]['cmd']
                value_byte = 1 if is_enabled else 0
                data = bytes([cmd_byte, value_byte])
                self.ser.write(data)
                
                status = "启用" if is_enabled else "禁用"
                self.text_browser.append(f"发送 {self.module_configs[module_name]['name']}{status}命令")
            except Exception as e:
                self.text_browser.append(f"发送模块开关数据失败: {str(e)}")

    def on_parameter_changed(self, param_id, value):
        """普通参数变化时的回调"""
        label = getattr(self, f"{param_id}_value_label")
        entry = getattr(self, f"{param_id}_entry")
        label.setText(str(value))
        entry.setCurrentText(str(value))
        
        # 实时发送到FPGA
        if self.ser.isOpen():
            self.send_parameter_value(param_id, value)

    def on_entry_changed(self, param_id, text):
        """输入框变化时更新滑块"""
        try:
            value = int(text)
            config = self.parameter_configs[param_id]
            if config['range'][0] <= value <= config['range'][1]:
                slider = getattr(self, f"{param_id}_slider")
                slider.setValue(value)
        except ValueError:
            pass

    def send_parameter_value(self, param_id, value):
        """发送参数值到FPGA"""
        if self.ser.isOpen():
            try:
                config = self.parameter_configs[param_id]
                data = bytes([config['cmd'], value])
                self.ser.write(data)
                self.text_browser.append(f"发送 {config['name']}: {value} (0x{value:02X})")
            except Exception as e:
                self.text_browser.append(f"发送数据失败: {str(e)}")

    def on_special_slider_changed(self, param_id, index):
        """特殊参数滑块变化时的回调"""
        config = self.special_parameter_configs[param_id]
        value = config['values'][index]
        label = getattr(self, f"{param_id}_value_label")
        combo = getattr(self, f"{param_id}_combo")
        label.setText(str(value))
        combo.setCurrentIndex(index)
        
        # 实时发送到FPGA
        if self.ser.isOpen():
            self.send_special_parameter_value(param_id, value)

    def on_special_combo_changed(self, param_id, index):
        """特殊参数下拉框变化时的回调"""
        config = self.special_parameter_configs[param_id]
        value = config['values'][index]
        label = getattr(self, f"{param_id}_value_label")
        slider = getattr(self, f"{param_id}_slider")
        label.setText(str(value))
        slider.setValue(index)
        
        # 实时发送到FPGA
        if self.ser.isOpen():
            self.send_special_parameter_value(param_id, value)

    def send_special_parameter_value(self, param_id, value):
        """发送特殊参数值到FPGA"""
        if self.ser.isOpen():
            try:
                config = self.special_parameter_configs[param_id]
                data = bytes([config['cmd'], value])
                self.ser.write(data)
                
                # 特殊显示逻辑
                if param_id == 'gamma':
                    self.text_browser.append(f"发送 Gamma值: {value} (Gamma {value/10:.1f})")
                elif param_id == 'nr_level':
                    level_names = ["关闭", "弱", "中", "强", "最强"]
                    self.text_browser.append(f"发送 降噪等级: {value} ({level_names[value]})")
            except Exception as e:
                self.text_browser.append(f"发送数据失败: {str(e)}")

    def reset_to_default(self):
        """复位所有参数到默认值"""
        if not self.ser.isOpen():
            self.text_browser.append("错误: 请先打开串口")
            return
            
        self.text_browser.append("正在复位到默认值...")
        
        # 重置普通参数
        for param_id, config in self.parameter_configs.items():
            slider = getattr(self, f"{param_id}_slider")
            label = getattr(self, f"{param_id}_value_label")
            entry = getattr(self, f"{param_id}_entry")
            
            default_value = config['default']
            slider.setValue(default_value)
            label.setText(str(default_value))
            entry.setCurrentText(str(default_value))
            
            # 发送默认值到FPGA
            self.send_parameter_value(param_id, default_value)
        
        # 重置特殊参数
        for param_id, config in self.special_parameter_configs.items():
            slider = getattr(self, f"{param_id}_slider")
            label = getattr(self, f"{param_id}_value_label")
            combo = getattr(self, f"{param_id}_combo")
            
            default_value = config['default']
            default_index = config['values'].index(default_value)
            slider.setValue(default_index)
            label.setText(str(default_value))
            combo.setCurrentIndex(default_index)
            
            # 发送默认值到FPGA
            self.send_special_parameter_value(param_id, default_value)
            
        # 复位模块开关状态
        for module_id in self.module_configs.keys():
            if hasattr(self, f"{module_id}_enable_cb"):
                cb = getattr(self, f"{module_id}_enable_cb")
                cb.setChecked(True)  # 默认全部启用
                self.send_module_enable_value(module_id, True)
            
        self.text_browser.append("复位完成！所有参数已设置为默认值")

    # 以下方法保持不变...
    def port_check(self):
        # 检测所有存在的串口
        self.Com_Dict = {}
        port_list = list(serial.tools.list_ports.comports())

        self.uart_combo.clear()
        for port in port_list:
            self.Com_Dict["%s" % port[0]] = "%s" % port[1]
            self.uart_combo.addItem(port[0])

        if len(self.Com_Dict) == 0:
            self.uart_combo.addItem("无串口")
            self.text_browser.append("未检测到串口")

    def port_open(self):
        self.ser.port = self.uart_combo.currentText()
        self.ser.baudrate = int(self.baudrate_combo.currentText())
        self.ser.bytesize = serial.EIGHTBITS
        self.ser.parity = serial.PARITY_NONE
        self.ser.stopbits = serial.STOPBITS_ONE
        self.ser.timeout = 1

        try:
            self.ser.open()
            self.text_browser.append("串口打开成功")
            
            # 更新按钮状态
            self.open_btn.setEnabled(False)
            self.close_btn.setEnabled(True)
            self.reset_btn.setEnabled(True)
            
            # 打开串口后立即发送默认值
            self.text_browser.append("正在初始化默认参数...")
            
            # 发送普通参数默认值
            for param_id, config in self.parameter_configs.items():
                self.send_parameter_value(param_id, config['default'])
            
            # 发送特殊参数默认值
            for param_id, config in self.special_parameter_configs.items():
                self.send_special_parameter_value(param_id, config['default'])
            
            # 发送模块开关默认状态
            for module_id in self.module_configs.keys():
                self.send_module_enable_value(module_id, True)
                
            self.text_browser.append("参数初始化完成")
            
        except Exception as e:
            self.text_browser.append(f"打开串口失败: {str(e)}")

    def port_close(self):
        try:
            self.ser.close()
            self.text_browser.append("串口已关闭")
            
            # 更新按钮状态
            self.open_btn.setEnabled(True)
            self.close_btn.setEnabled(False)
            self.reset_btn.setEnabled(False)
            
        except Exception as e:
            self.text_browser.append(f"关闭串口失败: {str(e)}")

    def closeEvent(self, event):
        # 关闭串口
        if self.ser.isOpen():
            self.ser.close()
        event.accept()

if __name__ == "__main__":
    app = QApplication(sys.argv)
    controller = FPGA_ISP_Controller()
    controller.show()
    sys.exit(app.exec())