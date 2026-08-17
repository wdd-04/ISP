`timescale 1ns/1ns
module FPGA_UART_Test
(
	//global clock
    input               pll_inst1_CLKOUT0,  //96MHz
    input               pll_inst1_LOCKED,
	
	//user interface
	input				fpga_rxd,		//pc 2 fpga uart receiver
	output				fpga_txd,		//fpga 2 pc uart transfer
	
	// ISP control outputs
	output reg [8:0]    debugbrightness1 = 9'd20,   // 亮度增加 - 默认值20
	output reg [8:0]    debugbrightness2 = 9'd0,    // 亮度减少 - 默认值0
	output reg [8:0]    debugcontrast    = 9'd160,  // 对比度 - 默认值160
	output reg [8:0]    debugblacklevel  = 9'd15,   // 黑电平 - 默认值15
	output reg [8:0]    debugsat         = 9'd128,  // 饱和度 - 默认值128
	output reg [4:0]    GAMMA_10x        = 5'd22,   // Gamma值 - 默认值22
	output reg [2:0]    nr_level         = 3'd2,    // 降噪等级 - 默认值2

    output reg [8:0]    red_gain         = 8'd0,  // 红色增益 - 默认值128
    output reg [8:0]    green_gain       = 8'd0,  // 绿色增益 - 默认值128
    output reg [8:0]    blue_gain        = 8'd0,  // 蓝色增益 - 默认值128
	
	// ISP模块开关控制
	output reg          brightness_en    = 1'b1,    // 亮度模块使能 - 默认开启
	output reg          contrast_en      = 1'b1,    // 对比度模块使能 - 默认开启
	output reg          saturation_en    = 1'b1,    // 饱和度模块使能 - 默认开启
	output reg          blacklevel_en    = 1'b1,    // 黑电平模块使能 - 默认开启
	output reg          gamma_en         = 1'b1,    // Gamma模块使能 - 默认开启
	output reg          denoise_en       = 1'b1,    // 降噪模块使能 - 默认开启
	output reg          sharpen_en       = 1'b1,    // 锐化模块使能 - 默认开启
    output reg          dpc_en           = 1'b1,    // DPC模块使能 - 默认开启
	output reg          aec_en           = 1'b1,    // AEC模块使能 - 默认开启
	output reg          ee_en            = 1'b1,    // EE模块使能 - 默认开启
    output reg          awb_en           = 1'b1
);

wire    clk_ref = pll_inst1_CLKOUT0;    //96MHz
wire    sys_rst_n = pll_inst1_LOCKED;

//------------------------------------
//Precise clk divider
wire	divide_clken;
integer_divider	
#(
	.DEVIDE_CNT	(52)	//115200bps * 16
)
u_integer_devider
(
	//global
	.clk				(clk_ref),		//96MHz clock
	.rst_n				(sys_rst_n),    //global reset
	
	//user interface
	.divide_clken		(divide_clken)
);

wire	clken_16bps = divide_clken;

//---------------------------------
//Data receive for PC to FPGA.
wire			rxd_flag;
wire	[7:0]	rxd_data;
uart_receiver	u_uart_receiver
(
	//gobal clock
	.clk			(clk_ref),
	.rst_n			(sys_rst_n),
	
	//uart interface
	.clken_16bps	(clken_16bps),	//clk_bps * 16
	.rxd			(fpga_rxd),		//uart txd interface
	
	//user interface
	.rxd_data		(rxd_data),		//uart data receive
	.rxd_flag		(rxd_flag)  	//uart data receive done
);

//---------------------------------
//Data receive for PC to FPGA.
uart_transfer	u_uart_transfer
(
	//gobal clock
	.clk			(clk_ref),
	.rst_n			(sys_rst_n),
	
	//uaer interface
	.clken_16bps	(clken_16bps),	//clk_bps * 16
	.txd			(fpga_txd),  	//uart txd interface
           
	//user interface   
	.txd_en			(1'b0),		    // 不需要发送数据
	.txd_data		(8'h00), 	    // 空数据
	.txd_flag		() 			    //uart data transfer done
);

//---------------------------------
// UART Parameter Control Logic
//---------------------------------
reg [7:0] uart_rx_buffer [0:1];  // 接收缓冲区
reg [2:0] uart_rx_state = 0;

// UART命令解析状态机
always @(posedge clk_ref or negedge sys_rst_n) begin
    if (!sys_rst_n) begin
        uart_rx_state <= 0;
        // 复位时设置为默认值
        debugbrightness1 <= 9'd20;
        debugbrightness2 <= 9'd0;
        debugcontrast <= 9'd160;
        debugblacklevel <= 9'd15;
        debugsat <= 9'd128;
        GAMMA_10x <= 5'd22;
        nr_level <= 3'd2;
        red_gain <= 8'd0;
        green_gain <= 8'd0;
        blue_gain <= 8'd0;
        // ISP模块开关默认值
        brightness_en <= 1'b1;
        contrast_en <= 1'b1;
        saturation_en <= 1'b1;
        blacklevel_en <= 1'b1;
        gamma_en <= 1'b1;
        denoise_en <= 1'b1;
        sharpen_en <= 1'b1;
        dpc_en <= 1'b1;
        aec_en <= 1'b1;
        ee_en <= 1'b1;
        awb_en <= 1'b1;
    end else begin
        case (uart_rx_state)
            // 空闲状态，等待命令
            0: begin
                if (rxd_flag) begin
                    uart_rx_buffer[0] <= rxd_data;
                    uart_rx_state <= 1;
                end
            end
            
            // 接收参数值
            1: begin
                if (rxd_flag) begin
                    uart_rx_buffer[1] <= rxd_data;
                    uart_rx_state <= 2;
                end
            end
            
            // 解析命令并更新参数
            2: begin
                case (uart_rx_buffer[0])
                    8'h42: begin // 'B' - 亮度增加 (debugbrightness1)
                        debugbrightness1 <= {1'b0, uart_rx_buffer[1]};
                    end
                    8'h43: begin // 'C' - 亮度减少 (debugbrightness2)
                        debugbrightness2 <= {1'b0, uart_rx_buffer[1]};
                    end
                    8'h44: begin // 'D' - 对比度 (debugcontrast)
                        debugcontrast <= {1'b0, uart_rx_buffer[1]};
                    end
                    8'h4C: begin // 'L' - 黑电平 (debugblacklevel)
                        debugblacklevel <= {1'b0, uart_rx_buffer[1]};
                    end
                    8'h53: begin // 'S' - 饱和度 (debugsat)
                        debugsat <= {1'b0, uart_rx_buffer[1]};
                    end
                    8'h52: begin // 'R' - 红色增益 (red_gain)
                        red_gain <= {1'b0, uart_rx_buffer[1]};
                    end
                    8'h48: begin // 'G' - 绿色增益 (green_gain)
                        green_gain <= {1'b0, uart_rx_buffer[1]};
                    end
                    8'h55: begin // 'B' - 蓝色增益 (blue_gain)
                        blue_gain <= {1'b0, uart_rx_buffer[1]};
                    end
                    8'h47: begin // 'G' - Gamma值 (GAMMA_10x)
                        // Gamma值范围检查：8,12,14,16,18,20,22,24,26
                        case (uart_rx_buffer[1])
                            8:  GAMMA_10x <= 5'd8;
                            12: GAMMA_10x <= 5'd12;
                            14: GAMMA_10x <= 5'd14;
                            16: GAMMA_10x <= 5'd16;
                            18: GAMMA_10x <= 5'd18;
                            20: GAMMA_10x <= 5'd20;
                            22: GAMMA_10x <= 5'd22;
                            24: GAMMA_10x <= 5'd24;
                            26: GAMMA_10x <= 5'd26;
                            default: GAMMA_10x <= 5'd22; // 默认值
                        endcase
                    end
                    8'h4E: begin // 'N' - 降噪等级 (nr_level)
                        // 降噪等级范围检查：0-4
                        if (uart_rx_buffer[1] <= 4) begin
                            nr_level <= uart_rx_buffer[1][2:0];
                        end else begin
                            nr_level <= 3'd2; // 默认值
                        end
                    end
                    8'h62: begin // 'b' - 亮度模块开关
                        brightness_en <= uart_rx_buffer[1][0];
                    end
                    8'h63: begin // 'c' - 对比度模块开关
                        contrast_en <= uart_rx_buffer[1][0];
                    end
                    8'h73: begin // 's' - 饱和度模块开关
                        saturation_en <= uart_rx_buffer[1][0];
                    end
                    8'h6C: begin // 'l' - 黑电平模块开关
                        blacklevel_en <= uart_rx_buffer[1][0];
                    end
                    8'h67: begin // 'g' - Gamma模块开关
                        gamma_en <= uart_rx_buffer[1][0];
                    end
                    8'h6E: begin // 'n' - 降噪模块开关
                        denoise_en <= uart_rx_buffer[1][0];
                    end
                    8'h70: begin // 'p' - 锐化模块开关
                        sharpen_en <= uart_rx_buffer[1][0];
                    end
                    8'h64: begin // 'd' - DPC模块开关
                        dpc_en <= uart_rx_buffer[1][0];
                    end
                    8'h61: begin // 'a' - AEC模块开关
                        aec_en <= uart_rx_buffer[1][0];
                    end
                    8'h65: begin // 'e' - EE模块开关
                        ee_en <= uart_rx_buffer[1][0];
                    end
                    8'h77: begin // 'w' - AWB使能控制
                        awb_en <= uart_rx_buffer[1][0];
                    end
                    default: begin
                        // 未知命令，忽略
                    end
                endcase
                uart_rx_state <= 0;
            end
            
            default: uart_rx_state <= 0;
        endcase
    end
end

endmodule