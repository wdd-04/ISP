`timescale 1ns/1ps

//`include "ddr3_controller.vh"


module example_top 
(
	////////////////////////////////////////////////////////////////
	//	External Clock & Reset
	//input 			nrst, 			//	Button K2
	input 			clk_24m,			//	24MHz Crystal
	input 			clk_25m,			//	25MHz Crystal 
	
	
	////////////////////////////////////////////////////////////////
	//	System Clock
	output 			sys_pll_rstn_o, 		
	
	input 			clk_sys,			//	Sys PLL 96MHz 
	input 			clk_pixel,			//	Sys PLL 74.25MHz
	input 			clk_pixel_2x,		//	Sys PLL 148.5MHz
	input 			clk_pixel_10x,		//	Sys PLL 742.5MHz
	
	input 			sys_pll_lock,		//	Sys PLL Lock
	
	////////////////////////////////////////////////////////////////
	//	MIPI-DSI Clock & Reset
	output 			dsi_pll_rstn_o,
	
	input 			dsi_refclk_i,		//	48MHz Reference Clock (for DSI PLL)
	input 			dsi_byteclk_i,		//	DSI Byte Clock (1X)
	input 			dsi_serclk_i,		//	DSI Serial Clock (4X 45)
	input 			dsi_txcclk_i,		//	DSI Serial Clock (4X 135)
	
	input 			dsi_pll_lock,
	
	////////////////////////////////////////////////////////////////
	//	DDR Clock
	output 			ddr_pll_rstn_o, 
	
	input 			tdqss_clk,			
	input 			core_clk,			//	DDR PLL 200MHz
	input 			tac_clk,			
	input 			twd_clk,			
	
	input 			ddr_pll_lock,		//	DDR PLL Lock
	
	////////////////////////////////////////////////////////////////
	//	DDR PLL Phase Shift Interface
	output 	[2:0] 	shift,
	output 	[4:0] 	shift_sel,
	output 			shift_ena,
	
	        
	
	////////////////////////////////////////////////////////////////
	//	LVDS Clock
	output 			lvds_pll_rstn_o, 
	
	input 			clk_lvds_1x, 
	input 			clk_lvds_7x, 
	input 			clk_27m, 			//	RGB 1X Clock (16MHz)
	input 			clk_54m, 			//	RGB 2X Clock (32MHz, for export control)
	
	input 			lvds_pll_lock, 
	
	
	
	////////////////////////////////////////////////////////////////
	//	DDR Interface Ports
	output 	[15:0] 	addr,
	output 	[2:0] 	ba,
	output 			we,
	output 			reset,
	output 			ras,
	output 			cas,
	output 			odt,
	output 			cke,
	output 			cs,
	
	//	DQ I/O
	input 	[15:0] 	i_dq_hi,
	input 	[15:0] 	i_dq_lo,
	
	output 	[15:0] 	o_dq_hi,
	output 	[15:0] 	o_dq_lo,
	output 	[15:0] 	o_dq_oe,
	
	//	DM O
	output 	[1:0] 	o_dm_hi,
	output 	[1:0] 	o_dm_lo,
	
	//	DQS I/O
	input 	[1:0] 	i_dqs_hi,
	input 	[1:0] 	i_dqs_lo,
	
	input 	[1:0] 	i_dqs_n_hi,
	input 	[1:0] 	i_dqs_n_lo,
	
	output 	[1:0] 	o_dqs_hi,
	output 	[1:0] 	o_dqs_lo,
	
	output 	[1:0] 	o_dqs_n_hi,
	output 	[1:0] 	o_dqs_n_lo,
	
	output 	[1:0] 	o_dqs_oe,
	output 	[1:0] 	o_dqs_n_oe,
	
	//	CK
	output 			clk_p_hi, 
	output 			clk_p_lo, 
	output 			clk_n_hi, 
	output 			clk_n_lo, 
	
	
	
	////////////////////////////////////////////////////////////////
	//	MIPI-CSI Ctl / I2C
	output 			csi_ctl0_o,
	output 			csi_ctl0_oe,
	input 			csi_ctl0_i,
	
	output 			csi_ctl1_o,
	output 			csi_ctl1_oe,
	input 			csi_ctl1_i,
	
	output 			csi_scl_o,
	output 			csi_scl_oe,
	input 			csi_scl_i,
	
	output 			csi_sda_o,
	output 			csi_sda_oe,
	input 			csi_sda_i,
	
	//	MIPI-CSI RXC 
	input 			csi_rxc_lp_p_i,
	input 			csi_rxc_lp_n_i,
	output 			csi_rxc_hs_en_o,
	output 			csi_rxc_hs_term_en_o,
	input 			csi_rxc_i,
	
	//	MIPI-CSI RXD0
	output 			csi_rxd0_rst_o,
	output 			csi_rxd0_hs_en_o,
	output 			csi_rxd0_hs_term_en_o,
	
	input 			csi_rxd0_lp_p_i,
	input 			csi_rxd0_lp_n_i,
	input 	[7:0] 	csi_rxd0_hs_i,
	
	//	MIPI-CSI RXD1
	output 			csi_rxd1_rst_o,
	output 			csi_rxd1_hs_en_o,
	output 			csi_rxd1_hs_term_en_o,
	
	input 			csi_rxd1_lp_n_i,
	input 			csi_rxd1_lp_p_i,
	input 	[7:0] 	csi_rxd1_hs_i,
	
	//	MIPI-CSI RXD2
	output 			csi_rxd2_rst_o,
	output 			csi_rxd2_hs_en_o,
	output 			csi_rxd2_hs_term_en_o,
	
	input 			csi_rxd2_lp_p_i,
	input 			csi_rxd2_lp_n_i,
	input 	[7:0] 	csi_rxd2_hs_i,
	
	//	MIPI-CSI RXD3
	output 			csi_rxd3_rst_o,
	output 			csi_rxd3_hs_en_o,
	output 			csi_rxd3_hs_term_en_o,
	
	input 			csi_rxd3_lp_p_i,
	input 			csi_rxd3_lp_n_i,
	input 	[7:0] 	csi_rxd3_hs_i,
	
	//output 			csi_rxd0_fifo_rd_o, 
	//input 			csi_rxd0_fifo_empty_i, 
	//output 			csi_rxd1_fifo_rd_o, 
	//input 			csi_rxd1_fifo_empty_i, 
	//output 			csi_rxd2_fifo_rd_o, 
	//input 			csi_rxd2_fifo_empty_i, 
	//output 			csi_rxd3_fifo_rd_o, 
	//input 			csi_rxd3_fifo_empty_i, 
	
	
	
	////////////////////////////////////////////////////////////////
	//	DSI PWM & Reset Control 
	output 			dsi_pwm_o,			//	MIPI-DSI LCD PWM
	output 			dsi_resetn_o,		//	MIPI-DSI LCD Reset
	
	//	MIPI-DSI TXC / TXD
	output 			dsi_txc_rst_o,
	output 			dsi_txc_lp_p_oe,
	output 			dsi_txc_lp_p_o,
	output 			dsi_txc_lp_n_oe,
	output 			dsi_txc_lp_n_o,
	output 			dsi_txc_hs_oe,
	output 	[7:0] 	dsi_txc_hs_o,
	
	output 			dsi_txd0_rst_o,
	output 			dsi_txd0_hs_oe,
	output 	[7:0] 	dsi_txd0_hs_o,
	output 			dsi_txd0_lp_p_oe,
	output 			dsi_txd0_lp_p_o,
	output 			dsi_txd0_lp_n_oe,
	output 			dsi_txd0_lp_n_o,
	
	output 			dsi_txd1_rst_o,
	output 			dsi_txd1_lp_p_oe,
	output 			dsi_txd1_lp_p_o,
	output 			dsi_txd1_lp_n_oe,
	output 			dsi_txd1_lp_n_o,
	output 			dsi_txd1_hs_oe,
	output 	[7:0] 	dsi_txd1_hs_o,
	
	output 			dsi_txd2_rst_o,
	output 			dsi_txd2_lp_p_oe,
	output 			dsi_txd2_lp_p_o,
	output 			dsi_txd2_lp_n_oe,
	output 			dsi_txd2_lp_n_o,
	output 			dsi_txd2_hs_oe,
	output 	[7:0] 	dsi_txd2_hs_o,
	
	output 			dsi_txd3_rst_o,
	output 			dsi_txd3_lp_p_oe,
	output 			dsi_txd3_lp_p_o,
	output 			dsi_txd3_lp_n_oe,
	output 			dsi_txd3_lp_n_o,
	output 			dsi_txd3_hs_oe,
	output 	[7:0] 	dsi_txd3_hs_o,
	
	input 			dsi_txd0_lp_p_i,
	input 			dsi_txd0_lp_n_i,
	input 			dsi_txd1_lp_p_i,
	input 			dsi_txd1_lp_n_i,
	input 			dsi_txd2_lp_p_i,
	input 			dsi_txd2_lp_n_i,
	input 			dsi_txd3_lp_p_i,
	input 			dsi_txd3_lp_n_i,
	
	
	////////////////////////////////////////////////////////////////
	//	UART Interface
	input 		 	uart_rx_i,			//	Support 460800-8-N-1. 
	output 		 	uart_tx_o, 
	
	
	output 	[5:0] 	led_o,			//	
	
	
	////////////////////////////////////////////////////////////////
	//	CMOS Sensor
	output 			cmos_sclk,
	input 			cmos_sdat_IN,
	output 			cmos_sdat_OUT,
	output 			cmos_sdat_OE,
	
	//	CMOS Interface
	input 			cmos_pclk,
	input 			cmos_vsync,
	input 			cmos_href,
	input 	[7:0] 	cmos_data,
	input 			cmos_ctl1,
	output 			cmos_ctl2,
	output 			cmos_ctl3,
	
	
	////////////////////////////////////////////////////////////////
	//	HDMI Interface
	output 			hdmi_txc_oe,
	output 			hdmi_txd0_oe,
	output 			hdmi_txd1_oe,
	output 			hdmi_txd2_oe,
	
	output 			hdmi_txc_rst_o,
	output 			hdmi_txd0_rst_o,
	output 			hdmi_txd1_rst_o,
	output 			hdmi_txd2_rst_o,
	
	output 	[9:0] 	hdmi_txc_o,
	output 	[9:0] 	hdmi_txd0_o,
	output 	[9:0] 	hdmi_txd1_o,
	output 	[9:0] 	hdmi_txd2_o,
	
	
	////////////////////////////////////////////////////////////////
	//	LVDS Interface
	output 			lvds_txc_oe,
	output 	[6:0] 	lvds_txc_o,
	output 			lvds_txc_rst_o,
	
	output 			lvds_txd0_oe,
	output 	[6:0] 	lvds_txd0_o,
	output 			lvds_txd0_rst_o,
	
	output 			lvds_txd1_oe,
	output 	[6:0] 	lvds_txd1_o,
	output 			lvds_txd1_rst_o,
	
	output 			lvds_txd2_oe,
	output 	[6:0] 	lvds_txd2_o,
	output 			lvds_txd2_rst_o,
	
	output 			lvds_txd3_oe,
	output 	[6:0] 	lvds_txd3_o,
	output 			lvds_txd3_rst_o,
	
	
	////////////////////////////////////////////////////////////////
	//	RGB LCD 5Inch 800x480
	output 			lcd_tp_sda_o,		//	TP SDA
	output 			lcd_tp_sda_oe,
	input 			lcd_tp_sda_i,
	
	output 			lcd_tp_scl_o,		//	TP SCL
	output 			lcd_tp_scl_oe,
	input 			lcd_tp_scl_i,
	
	output 			lcd_tp_int_o,		//	TP INT
	output 			lcd_tp_int_oe,
	input 			lcd_tp_int_i,
	
	output 			lcd_tp_rst_o,		//	TP RST
	
	output 			lcd_pwm_o,			//	Backlight
	output 			lcd_blen_o,
	
	//output 			lcd_pclk_o,			//	PCLK & SCK Mux
	output 			lcd_vs_o,			//	VS & SSN Mux. Fixed to 1. Use DE-Only mode. 
	output 			lcd_hs_o,			//	HS. Fixed to 1. Use DE-Only mode. 
	output 			lcd_de_o,			//	DE. 

	output 	[7:0] 	lcd_b7_0_o,			//	B7:B0. 
	output 	[7:0] 	lcd_g7_0_o,			//	G7:G0. Must output 8'hFF when access SPI. 
	output 	[7:0] 	lcd_r7_0_o,			//	R7:R0. 
	
	output 	[7:0] 	lcd_b7_0_oe,		//	B7:B0. 
	output 	[7:0] 	lcd_g7_0_oe,		//	G7:G0. Must output 8'hFF when access SPI. 
	output 	[7:0] 	lcd_r7_0_oe,		//	R7:R0. 

	input 	[7:0] 	lcd_b7_0_i,			//	B7:B0. 
	input 	[7:0] 	lcd_g7_0_i,			//	G7:G0. Must output 8'hFF when access SPI. 
	input 	[7:0] 	lcd_r7_0_i,			//	R7:R0. 
	
	//	SPI Pins
	output 			spi_sck_o, 
	output 			spi_ssn_o		

);
	
	wire 			csi_rxd0_fifo_rd_o; 
	wire 			csi_rxd0_fifo_empty_i = 0;  
	wire 			csi_rxd1_fifo_rd_o;  
	wire 			csi_rxd1_fifo_empty_i = 0;  
	wire 			csi_rxd2_fifo_rd_o;  
	wire 			csi_rxd2_fifo_empty_i = 0;  
	wire 			csi_rxd3_fifo_rd_o;  
	wire 			csi_rxd3_fifo_empty_i = 0;  
	
	
	parameter 	SIM_DATA 	= 0; 
	
	//	Hardware Configuration
	assign clk_p_hi = 1'b0;	//	DDR3 Clock requires 180 degree shifted. 
	assign clk_p_lo = 1'b1;
	assign clk_n_hi = 1'b1;
	assign clk_n_lo = 1'b0; 
	
	//	System Clock Tree Control
	assign sys_pll_rstn_o = 1'b1; 	//	nrst; 	//	Reset whole system when nrst (K2) is pressed. 
	
	assign dsi_pll_rstn_o = sys_pll_lock; 
	assign ddr_pll_rstn_o = sys_pll_lock; 
	assign lvds_pll_rstn_o = sys_pll_lock; 
	
	wire 			w_pll_lock = sys_pll_lock && dsi_pll_lock && ddr_pll_lock && lvds_pll_lock; 
	
	//	Synchronize System Resets. 
	reg 			rstn_sys = 0, rstn_pixel = 0; 
	wire 			rst_sys = ~rstn_sys, rst_pixel = ~rstn_pixel; 
	
	reg 			rstn_dsi_refclk = 0, rstn_dsi_byteclk = 0; 
	wire 			rst_dsi_refclk = ~rstn_dsi_refclk, rst_dsi_byteclk = ~rstn_dsi_byteclk; 
	
	reg 			rstn_lvds_1x = 0; 
	wire 			rst_lvds_1x = ~rstn_lvds_1x; 
	
	reg 			rstn_27m = 0, rstn_54m = 0; 
	wire 			rst_27m = ~rstn_27m, rst_54m = ~rstn_54m; 
	
	//	Clock Gen
	always @(posedge clk_27m or negedge w_pll_lock) begin if(~w_pll_lock) rstn_27m <= 0; else rstn_27m <= 1; end
	always @(posedge clk_54m or negedge w_pll_lock) begin if(~w_pll_lock) rstn_54m <= 0; else rstn_54m <= 1; end
	always @(posedge clk_sys or negedge w_pll_lock) begin if(~w_pll_lock) rstn_sys <= 0; else rstn_sys <= 1; end
	always @(posedge clk_pixel or negedge w_pll_lock) begin if(~w_pll_lock) rstn_pixel <= 0; else rstn_pixel <= 1; end
	always @(posedge dsi_refclk_i or negedge w_pll_lock) begin if(~w_pll_lock) rstn_dsi_refclk <= 0; else rstn_dsi_refclk <= 1; end
	always @(posedge dsi_byteclk_i or negedge w_pll_lock) begin if(~w_pll_lock) rstn_dsi_byteclk <= 0; else rstn_dsi_byteclk <= 1; end
	always @(posedge clk_lvds_1x or negedge w_pll_lock) begin if(~w_pll_lock) rstn_lvds_1x <= 0; else rstn_lvds_1x <= 1; end
	
	
	localparam 	CLOCK_MAIN 	= 96000000; 	//	System clock using 96MHz. 
	
	
	
	
	////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	//	Flash Burner Control
	////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	
	wire 			w_ustick, w_mstick; 
	
	wire  [7:0] 	w_dev_index_o;  
	wire  [7:0] 	w_dev_cmd_o;  
	wire  [31:0] 	w_dev_wdata_o;  
	wire  		w_dev_wvalid_o;  
	wire  		w_dev_rvalid_o;  
	wire 	[31:0] 	w_dev_rdata_i;  
	
	wire 			w_spi_ssn_o, w_spi_sck_o; 
	wire 	[3:0] 	w_spi_data_o, w_spi_data_oe; 
	wire 	[3:0] 	w_spi_data_i; 
	
	//	Flash Control
	reg 			r_flash_en = 0; 		//	0x00:0x00 Enable Flash
	
	always @(posedge clk_sys) begin
		r_flash_en <= (w_dev_wvalid_o && (w_dev_index_o == 8'h00) && (w_dev_cmd_o == 8'h00)) ? w_dev_wdata_o : r_flash_en; 
	end
	
	
	
	
	////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	//	LCD Data Mux
	////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	
	wire 	[7:0] 	w_lcd_b_o, w_lcd_g_o, w_lcd_r_o; 
	
	assign lcd_b7_0_o = r_flash_en ? {4'b0, w_spi_data_o[3:2], 2'b0} : w_lcd_b_o; 
	assign lcd_g7_0_o = r_flash_en ? {6'h0, w_spi_data_o[1:0]} : w_lcd_g_o; 
	assign lcd_r7_0_o = r_flash_en ? {8'h00} : w_lcd_r_o; 
	
	assign lcd_b7_0_oe = r_flash_en ? {4'b0, w_spi_data_oe[3:2], 2'b0} : 8'hFF; 
	assign lcd_g7_0_oe = r_flash_en ? {6'h0, w_spi_data_oe[1:0]} : 8'hFF; 
	assign lcd_r7_0_oe = r_flash_en ? {8'h00} : 8'hFF; 
	
	assign spi_sck_o = w_spi_sck_o; 
	assign spi_ssn_o = w_spi_ssn_o; 
	assign w_spi_data_i = {lcd_b7_0_i[3:2], lcd_g7_0_i[1:0]}; 
	
	
	
	
	
	
	
	////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	//	DDR3 Controller
	////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	wire			w_ddr3_ui_clk = clk_sys;
	wire			w_ddr3_ui_rst = rst_sys;
	wire			w_ddr3_ui_areset = rst_sys;
	wire			w_ddr3_ui_aresetn = rstn_sys;
	

	//	General AXI Interface 
	wire	[3:0] 	w_ddr3_awid;
	wire	[31:0]	w_ddr3_awaddr;
	wire	[7:0]		w_ddr3_awlen;
	wire			w_ddr3_awvalid;
	wire			w_ddr3_awready;
	
	wire 	[3:0]  	w_ddr3_wid;
	wire 	[127:0] 	w_ddr3_wdata;
	wire 	[15:0]	w_ddr3_wstrb;
	wire			w_ddr3_wlast;
	wire			w_ddr3_wvalid;
	wire			w_ddr3_wready;
	
	wire 	[3:0] 	w_ddr3_bid;
	wire 	[1:0] 	w_ddr3_bresp;
	wire			w_ddr3_bvalid;
	wire			w_ddr3_bready;
	
	wire	[3:0] 	w_ddr3_arid;
	wire	[31:0]	w_ddr3_araddr;
	wire	[7:0]		w_ddr3_arlen;
	wire			w_ddr3_arvalid;
	wire			w_ddr3_arready;
	
	wire 	[3:0] 	w_ddr3_rid;
	wire 	[127:0] 	w_ddr3_rdata;
	wire			w_ddr3_rlast;
	wire			w_ddr3_rvalid;
	wire			w_ddr3_rready;
	wire 	[1:0] 	w_ddr3_rresp;
	
	
	//	AXI Interface Request
	wire 	[3:0] 	w_ddr3_aid;
	wire 	[31:0] 	w_ddr3_aaddr;
	wire 	[7:0]  	w_ddr3_alen;
	wire 	[2:0]  	w_ddr3_asize;
	wire 	[1:0]  	w_ddr3_aburst;
	wire 	[1:0]  	w_ddr3_alock;
	wire			w_ddr3_avalid;
	wire			w_ddr3_aready;
	wire			w_ddr3_atype;
	
	wire 			w_ddr3_cal_done, w_ddr3_cal_pass; 
	
	//	Do not issue DDR read / write when ~cal_done. 
	reg 			r_ddr_unlock = 0; 
	always @(posedge w_ddr3_ui_clk or negedge w_ddr3_ui_aresetn) begin
		if(~w_ddr3_ui_aresetn)
			r_ddr_unlock <= 0; 
		else
			r_ddr_unlock <= w_ddr3_cal_done; 
	end
	
	DdrCtrl ddr3_ctl_axi (	
		.core_clk		(core_clk),
		.tac_clk		(tac_clk),
		.twd_clk		(twd_clk),	
		.tdqss_clk		(tdqss_clk),
		
		.reset		(reset),
		.cs			(cs),
		.ras			(ras),
		.cas			(cas),
		.we			(we),
		.cke			(cke),    
		.addr			(addr),
		.ba			(ba),
		.odt			(odt),
		
		.o_dm_hi		(o_dm_hi),
		.o_dm_lo		(o_dm_lo),
		
		.i_dq_hi		(i_dq_hi),
		.i_dq_lo		(i_dq_lo),
		.o_dq_hi		(o_dq_hi),
		.o_dq_lo		(o_dq_lo),
		.o_dq_oe		(o_dq_oe),
		
		.i_dqs_hi		(i_dqs_hi),
		.i_dqs_lo		(i_dqs_lo),
		.i_dqs_n_hi		(i_dqs_n_hi),
		.i_dqs_n_lo		(i_dqs_n_lo),
		.o_dqs_hi		(o_dqs_hi),
		.o_dqs_lo		(o_dqs_lo),
		.o_dqs_n_hi		(o_dqs_n_hi),
		.o_dqs_n_lo		(o_dqs_n_lo),
		.o_dqs_oe		(o_dqs_oe),
		.o_dqs_n_oe		(o_dqs_n_oe),
		
		.clk			(w_ddr3_ui_clk),
		.reset_n		(w_ddr3_ui_aresetn),
		
		.axi_avalid		(w_ddr3_avalid && r_ddr_unlock),	//	Enable command only when unlocked. 
		.axi_aready		(w_ddr3_aready),
		.axi_aaddr		(w_ddr3_aaddr),
		.axi_aid		(w_ddr3_aid),
		.axi_alen		(w_ddr3_alen),
		.axi_asize		(w_ddr3_asize),
		.axi_aburst		(w_ddr3_aburst),
		.axi_alock		(w_ddr3_alock),
		.axi_atype		(w_ddr3_atype),
		
		.axi_wid		(w_ddr3_wid),
		.axi_wvalid		(w_ddr3_wvalid),
		.axi_wready		(w_ddr3_wready),
		.axi_wdata		(w_ddr3_wdata),
		.axi_wstrb		(w_ddr3_wstrb),
		.axi_wlast		(w_ddr3_wlast),
		
		.axi_bvalid		(w_ddr3_bvalid),
		.axi_bready		(w_ddr3_bready),
		.axi_bid		(w_ddr3_bid),
		.axi_bresp		(w_ddr3_bresp),
		
		.axi_rvalid		(w_ddr3_rvalid),
		.axi_rready		(w_ddr3_rready),
		.axi_rdata		(w_ddr3_rdata),
		.axi_rid		(w_ddr3_rid),
		.axi_rresp		(w_ddr3_rresp),
		.axi_rlast		(w_ddr3_rlast),
		
		.shift		(shift),
		.shift_sel		(),
		.shift_ena		(shift_ena),
		
		.cal_ena		(1'b1),
		.cal_done		(w_ddr3_cal_done),
		.cal_pass		(w_ddr3_cal_pass)
	);
	
	assign w_ddr3_bready = 1'b1; 
	assign shift_sel = 5'b00100; 		//	ddr_tac_clk always use PLLOUT[2]. 
	
	
	AXI4_AWARMux #(.AID_LEN(4), .AADDR_LEN(32)) axi4_awar_mux (
		.aclk_i			(w_ddr3_ui_clk), 
		.arst_i			(w_ddr3_ui_rst), 
		
		.awid_i			(w_ddr3_awid),
		.awaddr_i			(w_ddr3_awaddr),
		.awlen_i			(w_ddr3_awlen),
		.awvalid_i			(w_ddr3_awvalid),
		.awready_o			(w_ddr3_awready),
		
		.arid_i			(w_ddr3_arid),
		.araddr_i			(w_ddr3_araddr),
		.arlen_i			(w_ddr3_arlen),
		.arvalid_i			(w_ddr3_arvalid),
		.arready_o			(w_ddr3_arready),
		
		.aid_o			(w_ddr3_aid),
		.aaddr_o			(w_ddr3_aaddr),
		.alen_o			(w_ddr3_alen),
		.atype_o			(w_ddr3_atype),
		.avalid_o			(w_ddr3_avalid),
		.aready_i			(w_ddr3_aready)
	);
	
	assign w_ddr3_asize = 4; 		//	Fixed 128 bits (16 bytes, size = 4)
	assign w_ddr3_aburst = 1; 
	assign w_ddr3_alock = 0; 
	
	//assign led_o[1:0] = {w_ddr3_cal_pass, w_ddr3_cal_done}; 
	
	
	
	
	
	
	
	
	
	////////////////////////////////////////////////////////////////
	//	I2C Config (SC130GS)
	
	//  i2c timing controller module of 16Bit
	wire            [ 7:0]          sc130_i2c_config_index;
	wire            [23:0]          sc130_i2c_config_data;
	wire            [ 7:0]          sc130_i2c_config_size;
	wire                            sc130_i2c_config_done;
	
	i2c_timing_ctrl_16bit
	#(
	    .CLK_FREQ           (CLOCK_MAIN),                              //  100 MHz
	    .I2C_FREQ           (10_000    )                               //  10 KHz(<= 400KHz)
	) u_i2c_timing_ctrl_16bit (
	    //  global clock
	    .clk                (clk_sys                 ),                          //  96MHz
	    .rst_n              (rstn_sys                ),                          //  system reset

	    //  i2c interface
	    .i2c_sclk           (csi_scl_o               ),                          //  i2c clock
	    .i2c_sdat_IN        (csi_sda_i               ),
	    .i2c_sdat_OUT       (csi_sda_o               ),
	    .i2c_sdat_OE        (csi_sda_oe              ),

	    //  i2c config data
	    .i2c_config_index   (sc130_i2c_config_index        ),                          //  i2c config reg index, read 2 reg and write xx reg
	    .i2c_config_data    ({8'h6a, sc130_i2c_config_data}),                     //  i2c config data
	    .i2c_config_size    (sc130_i2c_config_size         ),                          //  i2c config data counte
	    .i2c_config_done    (sc130_i2c_config_done         ),                          //  i2c config timing complete


		.config_clk                        (w_csi_rx_clk                ),
		.config_data                       (config_data               ),
		.config_data_valid                 (config_data_valid         ) 
	
		);
	assign csi_scl_oe = 1; 

	//  I2C Configure Data of SC130GS
	I2C_AD2020_1280960_FPS60_1Lane_Config u_I2C_AD2020_1280960_FPS60_1Lane_Config 
	(
	    .LUT_INDEX  (sc130_i2c_config_index   ),
	    .LUT_DATA   (sc130_i2c_config_data    ),
	    .LUT_SIZE   (sc130_i2c_config_size    )
	);
	


	
	//	Output LED
	reg 	[3:0]		r_cmos_fv_o = 0; 
	reg 	[1:0] 	r_cmos_rx_vsync0_in = 0; 
	always @(posedge cmos_pclk) begin
		r_cmos_rx_vsync0_in <= {r_cmos_rx_vsync0_in, cmos_vsync}; 
		r_cmos_fv_o <= r_cmos_fv_o + ((r_cmos_rx_vsync0_in == 2'b01) ? 1 : 0); 
	end
	// assign led_o[5] = r_cmos_fv_o[3]; 
	assign led_o[5] = csi_rxc_i; 
	
	
	
	
	
	
	
	
	////////////////////////////////////////////////////////////////
	//	System Control. Can be removed for public. 
	
	localparam 	CLK_FREQ 	= 96_000_000; 	//	clk_sys is 96MHz. 
	localparam 	BAUD_RATE 	= 460_800; 		//	Use 460800-8-N-1. 
	
	
	//	SFR I/O Interface
	wire 	[7:0] 	w_sfr_addr_o; 	//	SFR Address (0xFF00 ~ 0xFFFF). 00:Power; 40~5F:Stream0; 60~7F:Stream1. 
	wire 	[7:0] 	w_sfr_wdata_o; 	//	SFR Write Data. 
	wire 			w_sfr_we_o; 		//	SFR WE. 
	reg 	[7:0] 	w_sfr_rdata_i; 	//	Must be valid after sfr_rd_o. 
	wire 			w_sfr_rd_o; 		//	SFR RD. 
	
	
	//	System Control Registers
	reg 			r_dsi_tx_rstn = 0; 	//	DSI TX Reset
	reg 	[7:0] 	r_dsi_pwm = 64; 		//	[6:0]PWM, [7]Pol
	reg 			r_dsi_resetn_o = 0; 	//	DSI Panel Reset
	reg 			r_dsi_data_rstn = 0; 	//	DSI TX Reset
	
	reg 	[3:0] 	r_dsi_lp_p_ovr = 0; 	
	reg 	[3:0] 	r_dsi_lp_n_ovr = 0; 	
	
	
	
	//	AXI-Lite Interface Bridge
	localparam 	CSI_AXILITE_ID 	= 0; 				//	Select DSI_TX when r_axi_sel = DSI_AXILITE_ID. 
	localparam 	DSI_AXILITE_ID 	= 1; 				//	Select DSI_TX when r_axi_sel = DSI_AXILITE_ID. 
	
	reg 	[7:0] 	r_axi_addr = 8'h18; 		//	0xE0 (RW)
	reg 	[31:0] 	r_axi_wdata = 32'h0000000A; 	//	0xE1~0xE4 (RW)
	wire 	[31:0] 	w_axi_rdata; 			//	0xE5~0xE8 (RO)
	reg 	[0:0] 	r_axi_sel = 1; 			//	0xE9[7:2] (RW)
	reg 			r_axi_r1w0 = 0; 			//	0xE9[1] (RW)
	reg 			r_axi_req = 0; 			//	0xE9[0] (WO, Single Cycle)
	reg 			r_axi_req_o = 0; 			//	Delayed of r_axi_req. 
	
	
	//	Buffered AXI Read Data
	reg 	[31:0] 	r_axi_rdata = 0; 		//	Use state machine
	reg 			r_axi_idle = 0; 		//	AXI Idle 
	
	reg 	[3:0] 	rs_axilite = 0; 		//	AXI Access
	wire 	[3:0] 	ws_axilite_idle = 0; 		
	wire 	[3:0] 	ws_axilite_write = 1; 
	wire 	[3:0] 	ws_axilite_read = 2; 
	wire 	[3:0] 	ws_axilite_endread = 3; 
	
	reg 			r_axi_awvalid = 0, r_axi_wvalid = 0, r_axi_arvalid = 0; 
	wire 			w_axi_awready, w_axi_wready, w_axi_arready, w_axi_rvalid; 
	
	
	reg 	[3:0] 	rc_axi_init = 0; 

	always @(posedge clk_sys or posedge rst_sys) begin
		if(rst_sys) begin
			r_dsi_tx_rstn <= 0; 
			r_dsi_pwm <= 64; 
			r_axi_req <= 0; 
			r_dsi_resetn_o <= 0; 
			r_dsi_data_rstn <= 0; 
			
			rs_axilite <= 0; 
			r_axi_awvalid <= 0; 
			r_axi_wvalid <= 0;
			r_axi_arvalid <= 0; 
			
			r_dsi_lp_p_ovr <= 0; 
			r_dsi_lp_n_ovr <= 0; 
			
			rc_axi_init <= 0; 
			r_axi_idle <= 0; 
			
		end else begin
			r_dsi_tx_rstn <= 1; 
			r_dsi_resetn_o <= 1; 
			r_dsi_data_rstn <= 1; 
			
		end
	end
	
	assign dsi_resetn_o = r_dsi_resetn_o; 
	
	assign csi_ctl0_oe = 0; 
	assign csi_ctl1_oe = 0; 
	
	
	PWMLite dsi_pwm (		//	#(.ENABLE_TICK(0), .PWM_BITS(7)) 
		.clk_i			(clk_sys),
		.rst_i			(rst_sys),
		.pwm_i			(r_dsi_pwm[6:0]),
		.pol_i			(r_dsi_pwm[7]), 
		.pwm_o			(dsi_pwm_o)
	);






	////////////////////////////////////////////////////////////////
	//	MIPI CSI RX
	wire                                    empty_o                    ;
wire                                    wr_en                      ;
wire                   [  31:0]         wr_data                    ;
wire                   [   7:0]         rd_data                    ;
wire                                    prepare_vsync              ;
wire                                    prepare_valid              ;
wire                   [   7:0]         prepare_data               ;
wire                   [  10:0]         rd_count                   ;
reg                                     rd_en                      ;
reg                    [  10:0]         pixel_cnt                  ;
	
	//	The CSI RXC shall not be inverted. Data can be inverted with swapped LP data and flipped HS data. 
	// localparam 	CSI_RXD_INV 	= 4'b1111; 
	// localparam 	CSI_RXD_INV 	= 4'b0000; 
	localparam 	CSI_RXD_INV 	= 4'b0000; 
	// localparam 	CSI_RXD_INV 	= 4'b0001; 
	localparam 	CSI_DATA_WIDTH 	= 8; 			
	localparam 	CSI_STRB_WIDTH 	= CSI_DATA_WIDTH / 8; 

	//	Current implementation supports RAW8 only. 
	wire 			w_csi_rx_clk; 

	wire 			w_csi_rx_vsync0, w_csi_rx_hsync0, w_csi_rx_dvalid; 
	wire 	[63:0] 	w_csi_rx_data; 
	wire 	[47:0] 	w_csi_rx_data_rel_raw; 
	
	//	AXI Interface
	wire 	[31:0] 	w_csi_axi_rdata; 
	wire 			w_csi_axi_awready, w_csi_axi_wready, w_csi_axi_arready, w_csi_axi_rvalid; 
	
	
	
	
	
	wire [7:0] data_typer;
	//	Reset pixel 16 cycles after ~vsync. 
	reg 			r_reset_pixen_n = 0; 
	reg 	[1:0] 	r_csi_rx_vsync0_i = 0; 
	reg 	[3:0] 	rc_csi_rx_vsync0_f = 0; 
	always @(posedge w_csi_rx_clk or negedge rstn_sys) begin
		if(~rstn_sys) begin
			r_reset_pixen_n <= 0; 
			r_csi_rx_vsync0_i <= 0; 
			rc_csi_rx_vsync0_f <= 0; 
		end else begin
			r_csi_rx_vsync0_i <= {r_csi_rx_vsync0_i, w_csi_rx_vsync0}; 
			if(r_csi_rx_vsync0_i == 2'b10) 
				rc_csi_rx_vsync0_f <= 1; 
			else
				rc_csi_rx_vsync0_f <= rc_csi_rx_vsync0_f + (|rc_csi_rx_vsync0_f); 
			r_reset_pixen_n <= (&rc_csi_rx_vsync0_f) ? 0 : 1; 
		end
	end

	// `define PRI_IP
	`ifdef PRI_IP
	wire 	[7:0] 	w_mipi_d0 = (CSI_RXD_INV[0] ? 8'hFF : 8'h00) ^ csi_rxd0_hs_i; 
	wire 	[7:0] 	w_mipi_d1 = (CSI_RXD_INV[1] ? 8'hFF : 8'h00) ^ csi_rxd1_hs_i; 
	wire 	[7:0] 	w_mipi_d2 = (CSI_RXD_INV[2] ? 8'hFF : 8'h00) ^ csi_rxd2_hs_i; 
	wire 	[7:0] 	w_mipi_d3 = (CSI_RXD_INV[3] ? 8'hFF : 8'h00) ^ csi_rxd3_hs_i; 
	MIPIRx1LaneFre mipi0_rx (
		.sclk_i			(clk_sys), 
		.srst_i			(rst_sys), 
		
		.mipi_rx_byteclk_i	(csi_rxc_i), 
		.mipi_rx_d0_i		({w_mipi_d0[0], w_mipi_d0[1], w_mipi_d0[2], w_mipi_d0[3], w_mipi_d0[4], w_mipi_d0[5], w_mipi_d0[6], w_mipi_d0[7]}), 
		.mipi_rx_d1_i		({w_mipi_d1[0], w_mipi_d1[1], w_mipi_d1[2], w_mipi_d1[3], w_mipi_d1[4], w_mipi_d1[5], w_mipi_d1[6], w_mipi_d1[7]}), 
		.mipi_rx_d2_i		({w_mipi_d2[0], w_mipi_d2[1], w_mipi_d2[2], w_mipi_d2[3], w_mipi_d2[4], w_mipi_d2[5], w_mipi_d2[6], w_mipi_d2[7]}), 
		.mipi_rx_d3_i		({w_mipi_d3[0], w_mipi_d3[1], w_mipi_d3[2], w_mipi_d3[3], w_mipi_d3[4], w_mipi_d3[5], w_mipi_d3[6], w_mipi_d3[7]}), 
		.mipi_rx_clk_lp_p_i	(csi_rxc_lp_p_i), 
		.mipi_rx_clk_lp_n_i	(csi_rxc_lp_n_i), 
		.mipi_rx_d0_lp_p_i	(CSI_RXD_INV[0] ? csi_rxd0_lp_n_i : csi_rxd0_lp_p_i), 
		.mipi_rx_d0_lp_n_i	(CSI_RXD_INV[0] ? csi_rxd0_lp_p_i : csi_rxd0_lp_n_i), 
		.mipi_rx_rst_o		(), 
		.mipi_rx_rst_n_o		(), 
		.mipi_rx_clk_hs_en_o	(csi_rxc_hs_en_o), 
		.mipi_rx_dat_hs_en_o	(csi_rxd0_hs_en_o), 
		.mipi_rx_clk_term_en_o	(csi_rxc_hs_term_en_o), 
		.mipi_rx_dat_term_en_o	(csi_rxd0_hs_term_en_o), 
		
		.CLK				(w_csi_rx_clk), 
		.VSYNC			(w_csi_rx_vsync0), 
		.HSYNC			(w_csi_rx_hsync0), 
		.DE				(w_csi_rx_dvalid), 
		.DAT				(w_csi_rx_data_rel_raw)
	);
	assign w_csi_rx_data = {2{w_csi_rx_data_rel_raw[47:40], w_csi_rx_data_rel_raw[35:28], w_csi_rx_data_rel_raw[23:16], w_csi_rx_data_rel_raw[11:4]}}; 
	assign {csi_rxd3_hs_en_o, csi_rxd2_hs_en_o, csi_rxd1_hs_en_o} = {3{csi_rxd0_hs_en_o}}; 
	assign {csi_rxd3_hs_term_en_o, csi_rxd2_hs_term_en_o, csi_rxd1_hs_term_en_o} = {3{csi_rxd0_hs_term_en_o}}; 
assign wr_data = {w_csi_rx_data_rel_raw[39:32], w_csi_rx_data_rel_raw[29:22],w_csi_rx_data_rel_raw[19:12], w_csi_rx_data_rel_raw[9:2]} ;

`else
	
	assign w_csi_rx_clk = clk_sys; 
    csi_rx mipi_rx_0(
    .reset_n                           (rstn_sys                  ),
    .clk                               (w_csi_rx_clk              ),
    .reset_byte_HS_n                   (rstn_sys                  ),
    .clk_byte_HS                       (csi_rxc_i                 ),
    .reset_pixel_n                     (r_reset_pixen_n           ),//rstn_sys), 
    .clk_pixel                         (w_csi_rx_clk              ),
    // .Rx_LP_CLK_P                       (    csi_rxc_lp_n_i        ),
    // .Rx_LP_CLK_N                       (    csi_rxc_lp_p_i        ),
    .Rx_LP_CLK_P                       (csi_rxc_lp_p_i         ),
    .Rx_LP_CLK_N                       (csi_rxc_lp_n_i         ),

    .Rx_HS_enable_C                    (csi_rxc_hs_en_o           ),
    .LVDS_termen_C                     (csi_rxc_hs_term_en_o      ),
		
		//	Lane inversion affects HS & LP data only. 
    .Rx_LP_D_P                         ({CSI_RXD_INV[3] ? csi_rxd3_lp_n_i : csi_rxd3_lp_p_i, CSI_RXD_INV[2] ? csi_rxd2_lp_n_i : csi_rxd2_lp_p_i, CSI_RXD_INV[1] ? csi_rxd1_lp_n_i : csi_rxd1_lp_p_i, CSI_RXD_INV[0] ? csi_rxd0_lp_n_i : csi_rxd0_lp_p_i}),
    .Rx_LP_D_N                         ({CSI_RXD_INV[3] ? csi_rxd3_lp_p_i : csi_rxd3_lp_n_i, CSI_RXD_INV[2] ? csi_rxd2_lp_p_i : csi_rxd2_lp_n_i, CSI_RXD_INV[1] ? csi_rxd1_lp_p_i : csi_rxd1_lp_n_i, CSI_RXD_INV[0] ? csi_rxd0_lp_p_i : csi_rxd0_lp_n_i}),
    .Rx_HS_D_0                         ((CSI_RXD_INV[0] ? 8'hFF : 8'h00) ^ csi_rxd0_hs_i),
    .Rx_HS_D_1                         ((CSI_RXD_INV[1] ? 8'hFF : 8'h00) ^ csi_rxd1_hs_i),
    .Rx_HS_D_2                         ((CSI_RXD_INV[2] ? 8'hFF : 8'h00) ^ csi_rxd2_hs_i),
    .Rx_HS_D_3                         ((CSI_RXD_INV[3] ? 8'hFF : 8'h00) ^ csi_rxd3_hs_i),
    .Rx_HS_D_4                         (                          ),
    .Rx_HS_D_5                         (                          ),
    .Rx_HS_D_6                         (                          ),
    .Rx_HS_D_7                         (                          ),
		
    .Rx_HS_enable_D                    ({csi_rxd3_hs_en_o, csi_rxd2_hs_en_o, csi_rxd1_hs_en_o, csi_rxd0_hs_en_o}),
    .LVDS_termen_D                     ({csi_rxd3_hs_term_en_o, csi_rxd2_hs_term_en_o, csi_rxd1_hs_term_en_o, csi_rxd0_hs_term_en_o}),
    .fifo_rd_enable                    ({csi_rxd3_fifo_rd_o, csi_rxd2_fifo_rd_o, csi_rxd1_fifo_rd_o, csi_rxd0_fifo_rd_o}),
    .fifo_rd_empty                     ({csi_rxd3_fifo_empty_i, csi_rxd2_fifo_empty_i, csi_rxd1_fifo_empty_i, csi_rxd0_fifo_empty_i}),
    .DLY_enable_D                      (                          ),
    .DLY_inc_D                         (                          ),
    .u_dly_enable_D                    (0                         ),
    .u_dly_inc_D                       (                          ),
		
    .vsync_vc1                         (                          ),
    .vsync_vc15                        (                          ),
    .vsync_vc12                        (                          ),
    .vsync_vc9                         (                          ),
    .vsync_vc7                         (                          ),
    .vsync_vc14                        (                          ),
    .vsync_vc13                        (                          ),
    .vsync_vc11                        (                          ),
    .vsync_vc10                        (                          ),
    .vsync_vc8                         (                          ),
    .vsync_vc6                         (                          ),
    .vsync_vc4                         (                          ),
    .vsync_vc0                         (w_csi_rx_vsync0           ),
    .vsync_vc5                         (                          ),
    .vsync_vc3                         (                          ),
    .vsync_vc2                         (                          ),
	
    .irq                               (                          ),
		
    .pixel_data_valid                  (w_csi_rx_dvalid           ),
    .pixel_data                        (w_csi_rx_data             ),
    .pixel_per_clk                     (                          ),
    .datatype                          (data_typer                ),
    .shortpkt_data_field               (                          ),
    .word_count                        (                          ),
    .vcx                               (                          ),
    .vc                                (                          ),
    .hsync_vc3                         (                          ),
    .hsync_vc2                         (                          ),
    .hsync_vc8                         (                          ),
    .hsync_vc12                        (                          ),
    .hsync_vc7                         (                          ),
    .hsync_vc10                        (                          ),
    .hsync_vc1                         (                          ),
    .hsync_vc0                         (w_csi_rx_hsync0           ),
    .hsync_vc13                        (                          ),
    .hsync_vc4                         (                          ),
    .hsync_vc11                        (                          ),
    .hsync_vc6                         (                          ),
    .hsync_vc9                         (                          ),
    .hsync_vc15                        (                          ),
    .hsync_vc14                        (                          ),
    .hsync_vc5                         (                          ),
		
    .axi_clk                           (clk_sys                   ),
    .axi_reset_n                       (rstn_sys                  ),
		
    .axi_awaddr                        (r_axi_addr                ),
    .axi_awvalid                       ((r_axi_sel == CSI_AXILITE_ID) && r_axi_awvalid),
    .axi_awready                       (w_csi_axi_awready         ),
	
    .axi_wvalid                        ((r_axi_sel == CSI_AXILITE_ID) && r_axi_wvalid),
    .axi_wdata                         (r_axi_wdata               ),
    .axi_wready                        (w_csi_axi_wready          ),
	
    .axi_bvalid                        (                          ),
    .axi_bready                        (1                         ),
		
    .axi_araddr                        (r_axi_addr                ),
    .axi_arvalid                       ((r_axi_sel == CSI_AXILITE_ID) && r_axi_arvalid),
    .axi_arready                       (w_csi_axi_arready         ),
		
    .axi_rready                        (1                         ),
    .axi_rvalid                        (w_csi_axi_rvalid          ),
    .axi_rdata                         (w_csi_axi_rdata           ) 
		
    );
assign wr_data = {w_csi_rx_data[39:32], w_csi_rx_data[29:22],w_csi_rx_data[19:12], w_csi_rx_data[9:2]} ;

`endif 
	assign csi_rxd0_rst_o = rst_sys; 
	assign csi_rxd1_rst_o = rst_sys; 
	assign csi_rxd2_rst_o = rst_sys; 
	assign csi_rxd3_rst_o = rst_sys; 
	
	
	//	Output LED
	reg 	[5:0]		r_csi_fv_o = 0; 
	reg 	[1:0] 	r_csi_rx_vsync0_in = 0; 
	always @(posedge w_csi_rx_clk) begin
		r_csi_rx_vsync0_in <= {r_csi_rx_vsync0_in, w_csi_rx_vsync0}; 
		r_csi_fv_o <= r_csi_fv_o + ((r_csi_rx_vsync0_in == 2'b01) ? 1 : 0); 
	end
	assign led_o[4] = r_csi_fv_o[5]; 



wire [10:0] cnt_pixel;
wire [10:0] cnt_row;

Row_Line_Counter  u_Row_Line_Counter (
    .Data_clk                          (w_csi_rx_clk               ),
    .Data_rst_n                        (rstn_sys             ),
    .Data_vsync                        (w_csi_rx_vsync0         ),
    .Data_hsync                        (w_csi_rx_hsync0         ),//用于统计行
    .Data_valid                        (w_csi_rx_dvalid         ),//用于统计每一行的像素

    .cnt_pixel                         (cnt_pixel   [10:0]),
    .cnt_row                           (cnt_row     [10:0]) 
);
// =========================================================================================================================================
// data 32 to 8
// ========================================================================================================================================= 

//c1
// assign wr_data = {w_csi_rx_data[9:2], w_csi_rx_data[19:12], w_csi_rx_data[29:22], w_csi_rx_data[39:32]} ;
assign wr_en = w_csi_rx_hsync0 && w_csi_rx_dvalid;

always@(posedge w_csi_rx_clk or negedge rstn_sys)
begin
	if(!rstn_sys)
		begin
			rd_en   <=  'd0 ;
		end
	else if(pixel_cnt == 1279)
		begin
			rd_en   <=  'd0 ;
		end
	else if(rd_count >=1280)
		begin
			rd_en   <=  1;
		end
	else
		begin
			rd_en   <=  rd_en ;
		end
end
always@(posedge w_csi_rx_clk or negedge rstn_sys)
begin
	if(!rstn_sys)
		begin
			pixel_cnt   <=  'd0 ;
		end
	else if(pixel_cnt == 1279)
		begin
			pixel_cnt   <=  'd0 ;
		end
	else if(rd_en)
		begin
			pixel_cnt   <=  pixel_cnt + 1 ;
		end
	else
		begin
			pixel_cnt   <=  'd0 ;
		end
end
//c2
afifo_w32r8_reshape u_afifo_w32r8_reshape
(
	.full_o                            (                          ),
    .rst_busy                          (                          ),
	.empty_o                           (empty_o                   ),
    .a_rst_i                           (~rstn_sys              ),
   
    .wr_clk_i                          (w_csi_rx_clk                ),
    .wdata                             (wr_data                   ),
    .wr_en_i                           (wr_en                     ),
    .wr_datacount_o                    (                          ),
    
    .rd_clk_i                          (w_csi_rx_clk                ),
    .rd_en_i                           (rd_en                     ),
    .rdata                             (rd_data                   ),
    .rd_datacount_o                    (rd_count                  ) 
);
//c3
wire                                    delay_vsync                ;
delay_reg #(.delay_level(1280),.reg_width(1)) DR0(
    .clk                               (w_csi_rx_clk                ),
    .rst                               (~rstn_sys              ),
    .din                               (w_csi_rx_vsync0      ),

    .dout                              (delay_vsync               ) 
);
assign prepare_vsync = delay_vsync;
assign prepare_valid = rd_en;
assign prepare_data = rd_data;
// =========================================================================================================================================
// DPC - 坏点矫正
// =========================================================================================================================================

wire [7:0] dpc_data;
wire dpc_href, dpc_vsync;

wire [7:0] dpc_input_data;
wire dpc_input_href, dpc_input_vsync;

assign dpc_input_data =  prepare_data ; // 如果禁用，则直接传递数据
assign dpc_input_href = prepare_valid;
assign dpc_input_vsync = prepare_vsync;

isp_dpc #(
    .BITS(8),
    .WIDTH(1280),
    .HEIGHT(720),
    .BAYER(0)  // RGGB格式
) u_isp_dpc (
    .pclk       (w_csi_rx_clk),
    .rst_n      (rstn_sys),
    .threshold  (8'd30),  // 设置阈值

    .in_href    (dpc_input_href),
    .in_vsync   (dpc_input_vsync),
    .in_raw     (dpc_input_data),

    .out_href   (dpc_href),
    .out_vsync  (dpc_vsync),
    .out_raw    (dpc_data)
);

// =========================================================================================================================================
// BLC - 黑电平校正
// =========================================================================================================================================

wire [7:0] blc_data;
wire blc_href, blc_vsync;

// 根据blacklevel_en信号决定是否应用黑电平校正
wire [7:0] blc_input_data;
wire blc_input_href, blc_input_vsync;

assign blc_input_data = dpc_en ? dpc_data : dpc_input_data;
assign blc_input_href = dpc_en ? dpc_href : dpc_input_href;
assign blc_input_vsync = dpc_en ? dpc_vsync : dpc_input_vsync;

BLC #(
    .Black_level_offset_r1(8'd15),
    .Black_level_offset_r2(8'd15),
    .Black_level_offset_r3(8'd15)
)  // 黑电平校正偏移值
 u_BLC (
    .I_clk     (w_csi_rx_clk),
    .I_rst_n   (rstn_sys),
    .Black_level_offset_r0(debugblacklevel),  // 黑电平校正偏移值
    .I_tlast   (1'b0),
    .I_tuser   (blc_input_vsync),
    .I_tdata   (blc_input_data),
    .I_tvalid  (blc_input_href),
    .I_tready  (),

    .O_tlast   (),
    .O_tuser   (blc_vsync),
    .O_tdata   (blc_data),
    .O_tvalid  (blc_href),
    .O_tready  (1'b1)
);

// =========================================================================================================================================
// BNR - Bayer噪声降低
// =========================================================================================================================================

wire [7:0] bnr_data;
wire bnr_href, bnr_vsync;

// 根据denoise_en信号决定是否应用降噪
wire [7:0] bnr_input_data;
wire bnr_input_href, bnr_input_vsync;

assign bnr_input_data = blacklevel_en ? blc_data : blc_input_data;
assign bnr_input_href = blacklevel_en ? blc_href : blc_input_href;
assign bnr_input_vsync = blacklevel_en ? blc_vsync : blc_input_vsync;

isp_bnr #(
    .BITS(8),
    .WIDTH(1280),
    .HEIGHT(720),
    .BAYER(0)  // RGGB格式
) u_isp_bnr (
    .pclk       (w_csi_rx_clk),
    .rst_n      (rstn_sys),
    .nr_level   (nr_level),  // 设置降噪等级

    .in_href    (bnr_input_href),
    .in_vsync   (bnr_input_vsync),
    .in_raw     (bnr_input_data),

    .out_href   (bnr_href),
    .out_vsync  (bnr_vsync),
    .out_raw    (bnr_data)
);

// =========================================================================================================================================
// XYCrop
// ========================================================================================================================================= 
wire            XYCrop_frame_vsync; 
wire            XYCrop_frame_href;
wire            XYCrop_frame_de;
wire    [7:0]   XYCrop_frame_Gray;

// 根据aec_en信号选择输入源
wire [7:0] crop_input_data;
wire crop_input_href, crop_input_vsync;

assign crop_input_data = bnr_data;
assign crop_input_href = bnr_href;
assign crop_input_vsync = bnr_vsync;

    Sensor_Image_XYCrop
    #(
    .IMAGE_HSIZE_SOURCE                (1280 / CSI_STRB_WIDTH     ),
    .IMAGE_VSIZE_SOURCE                (960                       ),
    .IMAGE_HSIZE_TARGET                (1280 / CSI_STRB_WIDTH     ),
    .IMAGE_YSIZE_TARGET                (720                       ),
    .PIXEL_DATA_WIDTH                  (8                        ) // 32
    )
    u_Sensor_Image_XYCrop
    (
        //  global clock
    .clk                               (w_csi_rx_clk              ),//  image pixel clock
    .rst_n                             (rstn_sys                  ),//  system reset
        
        //CMOS Sensor interface
    .image_in_vsync                    (crop_input_vsync          ),//H : Data Valid; L : Frame Sync(Set it by register)
    .image_in_href                     (crop_input_href           ),//H : Data vaild, L : Line Sync
    .image_in_de                       (crop_input_href           ),//H : Data Enable, L : Line Sync
    .image_in_data                     (crop_input_data           ),//8 bits cmos data input
        
    .image_out_vsync                   (XYCrop_frame_vsync        ),//H : Data Valid; L : Frame Sync(Set it by register)
    .image_out_href                    (XYCrop_frame_href         ),//H : Data vaild, L : Line Sync
    .image_out_de                      (XYCrop_frame_de           ),//H : Data Enable, L : Line Sync
    .image_out_data                    (XYCrop_frame_Gray         ) //8 bits cmos data input   
    );

    reg         r_XYCrop_frame_vsync = 0; 
    reg         r_XYCrop_frame_href = 0;
    reg         r_XYCrop_frame_de = 0;
    reg [63:0]  r_XYCrop_frame_Gray = 0;
    
    always @(posedge w_csi_rx_clk) begin
        r_XYCrop_frame_vsync <= XYCrop_frame_vsync; 
        r_XYCrop_frame_href <= XYCrop_frame_href;
        r_XYCrop_frame_de <= XYCrop_frame_de;
        r_XYCrop_frame_Gray <= XYCrop_frame_Gray;
    end
    
    //  Data Write Assignment
    wire            cmos_frame_vsync = r_XYCrop_frame_vsync;                     //  cmos frame data vsync valid signal
    wire            cmos_frame_href = r_XYCrop_frame_href && r_XYCrop_frame_de;   //  cmos frame data href vaild  signal
    wire    [7:0]   cmos_frame_Gray = r_XYCrop_frame_Gray; 

// 在适当位置添加以下例化代码（建议放在XYCrop模块之后，Bayer2RGB之前）

// 声明必要的信号
wire [7:0] axis_tdata_raw;
wire axis_tvalid_raw;
wire axis_tuser_raw;
wire axis_tlast_raw;

// 例化 uial2axis 模块
uial2axis #(
    .IMG_WIDTH        (1280),
    .IMG_HEIGHT       (720),
    .INPUT_DATA_WIDTH (8)
) uial2axis_inst (
    // native interface
    .I_native_clk     (w_csi_rx_clk),
    .I_rst_n          (rstn_sys),
    
    .I_data           (cmos_frame_Gray),  // 连接XYCrop输出的灰度数据
    .I_data_valid     (r_XYCrop_frame_href && r_XYCrop_frame_de), // 数据有效信号

    // AXI Stream interface
    .axis_tvalid      (axis_tvalid_raw),
    .axis_tdata       (axis_tdata_raw),
    .axis_tuser       (axis_tuser_raw),
    .axis_tlast       (axis_tlast_raw)
);

// 修改 crop_data 的连接
// 原来的连接：
// assign crop_data = cmos_frame_Gray;
// 修改为使用 AXI Stream 输出的数据：
//wire [7:0] crop_data_input;
//assign crop_data_input = axis_tdata_raw;  // 使用 AXI Stream 数据

// 然后将 crop_data_input 连接到后续模块
// （需要根据实际代码结构调整）



// c1 crop data
wire                                    crop_vsync                 ;
wire                                    crop_valid                 ;
wire                   [   7:0]         crop_data                  ;
assign crop_vsync = r_XYCrop_frame_vsync;
assign crop_valid = cmos_frame_href ;
assign crop_data = axis_tdata_raw;
// =========================================================================================================================================
// P1_Bayer2rgb
// ========================================================================================================================================= 
wire            w_rgb_vsync, w_rgb_hsync, w_rgb_href; 
wire    [7:0]   w_rgb_r, w_rgb_g, w_rgb_b; 
wire [11:0] cnt_bayer_pixel;
wire [11:0] cnt_bayer_row  ;
VIP_RAW8_RGB888 #(.IMG_HDISP(1280), .IMG_VDISP(720)) ori_bayer2rgb (
    .clk                               (w_csi_rx_clk                ),//cmos video pixel clock
    .rst_n                             (rstn_sys               ),//global reset
    
    .mirror                            (2'b11                     ),

        //CMOS YCbCr444 data output
    .per_frame_vsync                   (crop_vsync                ),//Prepared Image data vsync valid signal. Reset on falling edge. 
    .per_frame_hsync                   (crop_valid                ),//Prepared Image data href vaild  signal
    .per_frame_href                    (crop_valid                ),//Prepared Image data href vaild  signal
    .per_img_RAW                       (crop_data                 ),//Prepared Image data 8 Bit RAW Data

    .post_frame_vsync                  (w_rgb_vsync               ),//Processed Image data vsync valid signal
    .post_frame_hsync                  (w_rgb_hsync               ),//Processed Image data href vaild  signal
    .post_frame_href                   (w_rgb_href                ),//Processed Image data href vaild  signal
    .post_img_red                      (w_rgb_r                   ),//Prepared Image green data to be processed 
    .post_img_green                    (w_rgb_g                   ),//Prepared Image green data to be processed
    .post_img_blue                     (w_rgb_b                   ) //Prepared Image blue data to be processed
);

// =========================================================================================================================================
//P2_MWB
// ========================================================================================================================================= 
//c1
wire                                    rgb_vsync                  ;
wire                                    rgb_valid                  ;
wire                   [  23:0]         rgb_data                   ;
wire                   [   7:0]         w_mwb_rgb_r                ;
wire                   [   7:0]         w_mwb_rgb_g                ;
wire                   [   7:0]         w_mwb_rgb_b                ;
wire     [17:0]     w_rgb_r_mult = (w_rgb_r + red_gain) * 409 ; 
wire     [17:0]     w_rgb_b_mult = (w_rgb_b + blue_gain) * 384; 
assign w_mwb_rgb_r = w_rgb_r_mult[17:16] ? 8'hFF : w_rgb_r_mult[15: 8]; 
assign w_mwb_rgb_g = w_rgb_g + green_gain; 
assign w_mwb_rgb_b = w_rgb_b_mult[17:16] ? 8'hFF : w_rgb_b_mult[15: 8]; 
//c2
assign rgb_vsync = w_rgb_vsync;
assign rgb_valid = w_rgb_href;
assign rgb_data = {w_mwb_rgb_r,w_mwb_rgb_g,w_mwb_rgb_b};

// =========================================================================================================================================
// denoise
// ========================================================================================================================================= 

// denoise模块相关信号
wire denoise_tlast;
wire denoise_tuser;
wire [23:0] denoise_tdata;
wire denoise_tvalid;
wire denoise_tready;
wire denoise_i_tready; // denoise 的 I_tready 输出（给上游使用，当前为接收但未使用）

// 根据denoise_en信号决定是否应用降噪
wire denoise_input_vsync, denoise_input_valid;
wire [23:0] denoise_input_data;

// 修改输入源：从WB输出改为AWB输出
assign denoise_input_vsync =  rgb_vsync;
assign denoise_input_valid = rgb_valid;
assign denoise_input_data = awb_en ? rgb_data : {w_rgb_r, w_rgb_g, w_rgb_b};

// 例化 denoise 模块：输入连接 MWB 输出（rgb_*），输出给 AEC
denoise_gaussian #(
    .IMG_WIDTH(1280),
    .IMG_HEIGHT(720)
) u_denoise (
    .I_clk  (w_csi_rx_clk),
    .I_rst_n(rstn_sys),
    .I_tlast(1'b0),
    .I_tuser(denoise_input_vsync),
    .I_tdata(denoise_input_data),
    .I_tvalid(denoise_input_valid),
    .I_tready(denoise_tready),

    .O_tlast(denoise_tlast),
    .O_tuser(denoise_tuser),
    .O_tdata(denoise_tdata),
    .O_tvalid(denoise_tvalid),
    .O_tready(1'b0) // downstream AEC 的 I_tready 信号驱动 denoise 的 O_tready
);

// =========================================================================================================================================
// AEC
// ========================================================================================================================================= 

// AEC模块相关信号
wire aec_tlast;
wire aec_tuser;
wire [23:0] aec_tdata;
wire aec_tvalid;
wire aec_tready;

// 根据brightness_en信号决定AEC模块的输入源
wire aec_input_vsync, aec_input_valid;
wire [23:0] aec_input_data;

assign aec_input_vsync = denoise_en ? denoise_tuser : denoise_input_vsync;
assign aec_input_valid = denoise_en ? denoise_tvalid : denoise_input_valid;
assign aec_input_data = denoise_en ? denoise_tdata : denoise_input_data;

// 例化AEC模块
AEC #(
    .FRAME_SAMPLING(6'd20)  // 根据需要调整采样帧数
) u_AEC (
    .I_clk     (w_csi_rx_clk),   // 使用CSI接收时钟
    .I_rst_n   (rstn_sys),       // 复位信号

    .I_tlast   (aec_input_vsync),  // 来自 denoise 或 rgb 的行结束/帧结束信号
    .I_tuser   (aec_input_vsync),   // 来自 denoise 或 rgb 的帧开始信号
    .I_tdata   (aec_input_data),   // 来自 denoise 或 rgb 的RGB 数据
    .I_tvalid  (aec_input_valid),  // 来自 denoise 或 rgb 的数据有效信号
    .I_tready  (aec_tready),      // AEC 的 I_tready（由下游或保持线驱动）

    .O_tlast   (aec_tlast),      // AEC输出的帧结束信号
    .O_tuser   (aec_tuser),      // AEC输出的帧开始信号
    .O_tdata   (aec_tdata),      // AEC输出的RGB数据
    .O_tvalid  (aec_tvalid),     // AEC输出的数据有效信号
    .O_tready  (denoise_tready)            // 接收端准备就绪信号，这里直接连接高电平
);

// =========================================================================================================================================
// contrast
// ========================================================================================================================================= 

// 声明对比度处理模块所需的信号
wire contrast_tlast;
wire contrast_tuser;
wire [23:0] contrast_tdata;
wire contrast_tvalid;
wire contrast_tready;

// 根据contrast_en信号决定对比度模块的输入源
wire contrast_input_vsync, contrast_input_valid;
wire [23:0] contrast_input_data;

assign contrast_input_vsync = aec_en ? aec_tuser : aec_input_vsync;
assign contrast_input_valid = aec_en ? aec_tvalid : aec_input_valid;
assign contrast_input_data = aec_en ? aec_tdata : aec_input_data;

// 例化对比度调整模块
contrast_adj  /*#(
    .contrast_level(128) 
)*/
    u_contrast_adj (
    .I_clk     (w_csi_rx_clk),     // 使用CSI接收时钟
    .I_rst_n   (rstn_sys),         // 复位信号
    .contrast_level (debugcontrast),
    .I_tlast   (contrast_input_vsync),      // 根据contrast_en选择输入源
    .I_tuser   (contrast_input_vsync),      // 根据contrast_en选择输入源
    .I_tdata   (contrast_input_data),      // 根据contrast_en选择输入源
    .I_tvalid  (contrast_input_valid),     // 根据contrast_en选择输入源
    .I_tready  (contrast_tready),  // 对比度模块的准备就绪信号
    
    .O_tlast   (contrast_tlast),   // 对比度模块输出的帧结束信号
    .O_tuser   (contrast_tuser),   // 对比度模块输出的帧开始信号
    .O_tdata   (contrast_tdata),   // 对比度模块输出的RGB数据
    .O_tvalid  (contrast_tvalid),  // 对比度模块输出的数据有效信号
    .O_tready  (aec_tready)              // 对比度模块的准备就绪信号反馈
);

// =========================================================================================================================================
// 饱和度算法
// ========================================================================================================================================= 

// 首先声明饱和度处理模块所需的信号
wire sat_tlast;
wire sat_tuser;
wire [23:0] sat_tdata;
wire sat_tvalid;
wire sat_tready;

// 根据saturation_en信号决定饱和度模块的输入源
wire sat_input_vsync, sat_input_valid;
wire [23:0] sat_input_data;

assign sat_input_vsync = contrast_en ? contrast_tuser : contrast_input_vsync;
assign sat_input_valid = contrast_en ? contrast_tvalid : contrast_input_valid;
assign sat_input_data = contrast_en ? contrast_tdata : contrast_input_data;

// 例化饱和度调整模块
Saturation_adj /*#(
    .ADJUST_VAL(9'd128)  // 饱和度调整值，可根据需要修改(0-255, 128为原始值)
)*/ u_Saturation_adj (
    .I_clk     (w_csi_rx_clk),        // 使用CSI接收时钟
    .I_rst_n   (rstn_sys),            // 复位信号
    .ADJUST_VAL(debugsat),
    .I_tlast   (sat_input_vsync),    // 根据saturation_en选择输入源
    .I_tuser   (sat_input_vsync),    // 根据saturation_en选择输入源
    .I_tdata   (sat_input_data),    // 根据saturation_en选择输入源
    .I_tvalid  (sat_input_valid),   // 根据saturation_en选择输入源
    .I_tready  (sat_tready),          // 饱和度模块的准备就绪信号
    
    .O_tlast   (sat_tlast),           // 饱和度模块输出的帧结束信号
    .O_tuser   (sat_tuser),           // 饱和度模块输出的帧开始信号
    .O_tdata   (sat_tdata),           // 饱和度模块输出的RGB数据
    .O_tvalid  (sat_tvalid),          // 饱和度模块输出的数据有效信号
    .O_tready  (contrast_tready)                 // 饱和度模块的准备就绪信号反馈
);

// =========================================================================================================================================
// 亮度调节算法
// ========================================================================================================================================= 

// 声明亮度调节模块所需的信号
wire brightness_tlast;
wire brightness_tuser;
wire [23:0] brightness_tdata;
wire brightness_tvalid;
wire brightness_tready;

// 根据brightness_en信号决定亮度模块的输入源
wire brightness_input_vsync, brightness_input_valid;
wire [23:0] brightness_input_data;

assign brightness_input_vsync = saturation_en ? sat_tuser : sat_input_vsync;
assign brightness_input_valid = saturation_en ? sat_tvalid : sat_input_valid;
assign brightness_input_data = saturation_en ? sat_tdata : sat_input_data;

// 例化亮度调节模块
Brightness_adjustment /*#(
    .BRIGHTNESS_ADD(0),      // 亮度增加量
    .BRIGHTNESS_MINUS(0)     // 亮度减少量
)*/ u_Brightness_adjustment (
    .I_clk     (w_csi_rx_clk),           // 使用CSI接收时钟
    .I_rst_n   (rstn_sys),               // 复位信号
    .BRIGHTNESS_ADD(debugbrightness1),      // 亮度增加量
    .BRIGHTNESS_MINUS(debugbrightness2),     // 亮度减少量
    .I_tlast   (brightness_input_vsync),         // 根据brightness_en选择输入源
    .I_tuser   (brightness_input_vsync),         // 根据brightness_en选择输入源
    .I_tdata   (brightness_input_data),         // 根据brightness_en选择输入源
    .I_tvalid  (brightness_input_valid),        // 根据brightness_en选择输入源
    .I_tready  (brightness_tready),      // 亮度调节模块的准备就绪信号
    
    .O_tlast   (brightness_tlast),       // 亮度调节模块输出的帧结束信号
    .O_tuser   (brightness_tuser),       // 亮度调节模块输出的帧开始信号
    .O_tdata   (brightness_tdata),       // 亮度调节模块输出的RGB数据
    .O_tvalid  (brightness_tvalid),      // 亮度调节模块输出的数据有效信号
    .O_tready  (sat_tready)                    // 亮度调节模块的准备就绪信号反馈
);

// =========================================================================================================================================
// Gamma校正算法
// ========================================================================================================================================= 

// 声明gamma校正模块所需的信号
wire gamma_tlast;
wire gamma_tuser;
wire [23:0] gamma_tdata;
wire gamma_tvalid;
wire gamma_tready;

// 根据gamma_en信号决定Gamma模块的输入源
wire gamma_input_vsync, gamma_input_valid;
wire [23:0] gamma_input_data;

assign gamma_input_vsync = brightness_en ? brightness_tuser : brightness_input_vsync;
assign gamma_input_valid = brightness_en ? brightness_tvalid : brightness_input_valid;
assign gamma_input_data = brightness_en ? brightness_tdata : brightness_input_data;

// 例化Gamma校正模块
gamma /*#(
    .GAMMA_10x(5'd22)  // Gamma校正值，22对应2.2的gamma值
)*/ u_gamma (
    .I_clk     (w_csi_rx_clk),           // 使用CSI接收时钟
    .I_rst_n   (rstn_sys),               // 复位信号
    
    .I_tlast   (gamma_input_vsync),       // 根据gamma_en选择输入源
    .I_tuser   (gamma_input_vsync),       // 根据gamma_en选择输入源
    .I_tdata   (gamma_input_data),       // 根据gamma_en选择输入源
    .I_tvalid  (gamma_input_valid),      // 根据gamma_en选择输入源
    .I_tready  (gamma_tready),           // 来自gamma模块的准备就绪信号
    
    .O_tlast   (gamma_tlast),            // Gamma模块输出的帧结束信号
    .O_tuser   (gamma_tuser),            // Gamma模块输出的帧开始信号
    .O_tdata   (gamma_tdata),            // Gamma模块输出的RGB数据
    .O_tvalid  (gamma_tvalid),           // Gamma模块输出的数据有效信号
    .O_tready  (brightness_tready) ,                   // 亮度调节模块的准备就绪信号反馈
    .GAMMA_10x (GAMMA_10x)
);

// =========================================================================================================================================
// 锐化算法 (Sharpening)
// ========================================================================================================================================= 

// 声明锐化模块所需的信号
wire sharpening_tlast;
wire sharpening_tuser;
wire [23:0] sharpening_tdata;
wire sharpening_tvalid;
wire sharpening_tready;

// 根据sharpen_en信号决定锐化模块的输入源
wire sharpen_input_vsync, sharpen_input_valid;
wire [23:0] sharpen_input_data;

assign sharpen_input_vsync = gamma_en ? gamma_tuser : gamma_input_vsync;
assign sharpen_input_valid = gamma_en ? gamma_tvalid : gamma_input_valid;
assign sharpen_input_data = gamma_en ? gamma_tdata : gamma_input_data;

// 例化锐化模块
sharpening #(
    .IMG_WIDTH(1280),
    .IMG_HEIGHT(720)
) u_sharpening (
    .I_clk     (w_csi_rx_clk),           // 使用CSI接收时钟
    .I_rst_n   (rstn_sys),               // 复位信号
    
    .I_tlast   (sharpen_input_vsync),            // 根据sharpen_en选择输入源
    .I_tuser   (sharpen_input_vsync),            // 根据sharpen_en选择输入源
    .I_tdata   (sharpen_input_data),            // 根据sharpen_en选择输入源
    .I_tvalid  (sharpen_input_valid),           // 根据sharpen_en选择输入源
    .I_tready  (sharpening_tready),      // 来自锐化模块的准备就绪信号
    
    .O_tlast   (sharpening_tlast),       // 锐化模块输出的帧结束信号
    .O_tuser   (sharpening_tuser),       // 锐化模块输出的帧开始信号
    .O_tdata   (sharpening_tdata),       // 锐化模块输出的RGB数据
    .O_tvalid  (sharpening_tvalid),      // 锐化模块输出的数据有效信号
    .O_tready  (gamma_tready)                    // Gamma模块的准备就绪信号反馈
);

// =========================================================================================================================================
// CSC - RGB to YUV转换
// =========================================================================================================================================

wire [7:0] csc_y_data, csc_u_data, csc_v_data;
wire csc_href, csc_vsync;

// 最终输出选择：根据sharpen_en选择最终数据源
wire final_vsync, final_valid;
wire [23:0] final_data;

assign final_vsync = sharpen_en ? sharpening_tuser : sharpen_input_vsync;
assign final_valid = sharpen_en ? sharpening_tvalid : sharpen_input_valid;
assign final_data = sharpen_en ? sharpening_tdata : sharpen_input_data;

isp_csc #(
    .BITS(8),
    .WIDTH(1280),
    .HEIGHT(720)
) u_isp_csc (
    .pclk       (w_csi_rx_clk),
    .rst_n      (rstn_sys),
    
    .in_href    (final_valid),
    .in_vsync   (final_vsync),
    .in_r       (final_data[23:16]),
    .in_g       (final_data[15:8]),
    .in_b       (final_data[7:0]),
    
    .out_href   (csc_href),
    .out_vsync  (csc_vsync),
    .out_y      (csc_y_data),
    .out_u      (csc_u_data),
    .out_v      (csc_v_data)
);



// =========================================================================================================================================
// EE - 边缘增强
// =========================================================================================================================================

wire [7:0] ee_y_data, ee_u_data, ee_v_data;
wire ee_href, ee_vsync;

wire ee_input_href, ee_input_vsync;
wire [7:0] ee_input_y_data, ee_input_u_data, ee_input_v_data;

assign ee_input_href = ee_en ? csc_href : csc_href;
assign ee_input_vsync = ee_en ? csc_vsync : csc_vsync;
assign ee_input_y_data = ee_en ? csc_y_data : csc_y_data;
assign ee_input_u_data = ee_en ? csc_u_data : csc_u_data;
assign ee_input_v_data = ee_en ? csc_v_data : csc_v_data;

isp_ee #(
    .BITS(8),
    .WIDTH(1280),
    .HEIGHT(720)
) u_isp_ee (
    .pclk       (w_csi_rx_clk),
    .rst_n      (rstn_sys),
    
    .in_href    (ee_input_href),
    .in_vsync   (ee_input_vsync),
    .in_y       (ee_input_y_data),
    .in_u       (ee_input_u_data),
    .in_v       (ee_input_v_data),
    
    .out_href   (ee_href),
    .out_vsync  (ee_vsync),
    .out_y      (ee_y_data),
    .out_u      (ee_u_data),
    .out_v      (ee_v_data)
);

// =========================================================================================================================================4

wire [8:0] debugbrightness1;
wire [8:0] debugbrightness2;
wire [8:0] debugcontrast;
wire [8:0] debugsat;
wire [8:0] debugblacklevel;	
wire [4:0] GAMMA_10x;	
wire [2:0] nr_level;	
wire [8:0] red_gain;	
wire [8:0] blue_gain;	
wire [8:0] green_gain;	


// 实例化 UART 测试模块
FPGA_UART_Test u_uart_test
(
    //global clock
    .pll_inst1_CLKOUT0         (clk_sys),          // 使用系统时钟
    .pll_inst1_LOCKED          (rstn_sys),         // 使用系统复位
    
    //user interface
    .fpga_rxd                  (uart_rx_i),        // UART 接收
    .fpga_txd                  (uart_tx_o),        // UART 发送
    
    // ISP control outputs
    .debugbrightness1          (debugbrightness1),
    .debugbrightness2          (debugbrightness2),
    .debugcontrast             (debugcontrast),
    .debugblacklevel           (debugblacklevel),
    .debugsat                  (debugsat),
    .GAMMA_10x                 (GAMMA_10x),
    .nr_level                  (nr_level),

	.red_gain				 (red_gain),
	.green_gain				 (green_gain),
	.blue_gain				 (blue_gain),
    
    // ISP模块开关控制
    .brightness_en             (brightness_en),
    .contrast_en               (contrast_en),
    .saturation_en             (saturation_en),
    .blacklevel_en             (blacklevel_en),
    .gamma_en                  (gamma_en),
    .denoise_en                (denoise_en),
    .sharpen_en                (sharpen_en),
	.dpc_en					   (dpc_en),							
	.aec_en				  	   (aec_en),				
	.ee_en					   (ee_en),				
	.awb_en					   (awb_en)				
);

// =========================================================================================================================================
// YUV to RGB 转换
// =========================================================================================================================================

wire [7:0] yuv2rgb_r_data, yuv2rgb_g_data, yuv2rgb_b_data;
wire yuv2rgb_href, yuv2rgb_vsync, yuv2rgb_clken;

wire final_output_href, final_output_vsync;
wire [7:0] final_output_y_data, final_output_u_data, final_output_v_data;

assign final_output_href = ee_en ? ee_href : csc_href;
assign final_output_vsync = ee_en ? ee_vsync : csc_vsync;
assign final_output_y_data = ee_en ? ee_y_data : csc_y_data;
assign final_output_u_data = ee_en ? ee_u_data : csc_u_data;
assign final_output_v_data = ee_en ? ee_v_data : csc_v_data;

Image_YCbCr444_RGB888 u_Image_YCbCr444_RGB888 (
    .clk                (w_csi_rx_clk),
    .rst_n              (rstn_sys),

    .per_frame_vsync    (final_output_vsync),
    .per_frame_href     (final_output_href),
    .per_frame_clken    (1'b1),
    .per_img_Y          (final_output_y_data),
    .per_img_Cb         (final_output_u_data),
    .per_img_Cr         (final_output_v_data),

    .post_frame_vsync   (yuv2rgb_vsync),
    .post_frame_href    (yuv2rgb_href),
    .post_frame_clken   (yuv2rgb_clken),
    .post_img_red       (yuv2rgb_r_data),
    .post_img_green     (yuv2rgb_g_data),
    .post_img_blue      (yuv2rgb_b_data)
);

// =========================================================================================================================================
// DDR Ctrl
// ========================================================================================================================================= 
	wire                            lcd_de;
	wire                            lcd_hs;      
	wire                            lcd_vs;
	wire 					  lcd_request; 
	wire            [7:0]           lcd_red, lcd_red2;
	wire            [7:0]           lcd_green, lcd_green2;
	wire            [7:0]           lcd_blue, lcd_blue2;
	wire            [31:0]          lcd_data;


	assign w_ddr3_awid = 0; 
	assign w_ddr3_wid = 0; 
	
	wire 			w_wframe_vsync; 
	wire 	[7:0] 	w_axi_tp; 
	
	axi4_ctrl #(.C_RD_END_ADDR(1280 * 720 *4), .C_W_WIDTH(32), .C_R_WIDTH(32), .C_ID_LEN(4)) u_axi4_ctrl (

		.axi_clk        (w_ddr3_ui_clk            ),
		.axi_reset      (w_ddr3_ui_rst            ),

		.axi_awaddr     (w_ddr3_awaddr       ),
		.axi_awlen      (w_ddr3_awlen        ),
		.axi_awvalid    (w_ddr3_awvalid      ),
		.axi_awready    (w_ddr3_awready      ),

		.axi_wdata      (w_ddr3_wdata        ),
		.axi_wstrb      (w_ddr3_wstrb        ),
		.axi_wlast      (w_ddr3_wlast        ),
		.axi_wvalid     (w_ddr3_wvalid       ),
		.axi_wready     (w_ddr3_wready       ),

		.axi_bid        (0          ),
		.axi_bresp      (0        ),
		.axi_bvalid     (1       ),

		.axi_arid       (w_ddr3_arid         ),
		.axi_araddr     (w_ddr3_araddr       ),
		.axi_arlen      (w_ddr3_arlen        ),
		.axi_arvalid    (w_ddr3_arvalid      ),
		.axi_arready    (w_ddr3_arready      ),

		.axi_rid        (w_ddr3_rid          ),
		.axi_rdata      (w_ddr3_rdata        ),
		.axi_rresp      (0        ),
		.axi_rlast      (w_ddr3_rlast        ),
		.axi_rvalid     (w_ddr3_rvalid       ),
		.axi_rready     (w_ddr3_rready       ),

		.wframe_pclk    (w_csi_rx_clk          ),
		.wframe_vsync   (yuv2rgb_vsync), // 使用YUV转RGB模块输出的vsync信号
		.wframe_data_en (yuv2rgb_href),  // 使用YUV转RGB模块输出的href信号作为数据使能
		.wframe_data    ({8'b0, yuv2rgb_r_data, yuv2rgb_g_data, yuv2rgb_b_data} ), // 使用YUV转RGB模块输出的RGB数据
		
		.rframe_pclk    (clk_pixel            ),
		.rframe_vsync   (~lcd_vs             ),		//	Reader VSync. Flush on rising edge. Connect to ~EOF. 
		.rframe_data_en (lcd_request             ),
		.rframe_data    (lcd_data           ),
		
		.tp_o 		(w_axi_tp)
	);
	assign led_o[3:0] = w_axi_tp; 
// =========================================================================================================================================
// lcd_driver
// ========================================================================================================================================= 
	
wire [11:0] x_pos;
wire [11:0] y_pos;
wire [23:0] char_data;
wire data_enable;
wire data_enable2;


    lcd_driver u_lcd_driver
    (
	    //  global clock
    .clk                               (clk_pixel                 ),
    .rst_n                             (rstn_pixel                ),
	    
	    //  lcd interface
    .lcd_dclk                          (                          ),
    .lcd_blank                         (                          ),
    .lcd_sync                          (                          ),
    .lcd_request                       (lcd_request               ),//	Request data 1 cycle ahead. 
    .lcd_hs                            (lcd_hs                    ),
    .lcd_vs                            (lcd_vs                    ),
    .lcd_en                            (lcd_de                    ),
    .lcd_rgb                           ({lcd_red2,lcd_green2,lcd_blue2, lcd_red,lcd_green,lcd_blue}),
	    
	    //  user interface
    .lcd_data                          ({lcd_data[23:0] ,lcd_data[23:0]}),
    .lcd_xpos                          (x_pos                     ),
    .lcd_ypos                          (y_pos                     ) 
    );
	
	// wire [23:0] hdmi_data = (data_enable||data_enable2)? char_data : {lcd_red,lcd_green,lcd_blue}    ;
	wire [23:0] hdmi_data =  {lcd_red,lcd_green,lcd_blue}    ;
// =========================================================================================================================================
// BoundCrop
// ========================================================================================================================================= 

wire                                    w_rgb_vs_o, w_rgb_hs_o, w_rgb_de_o;
wire                   [  23:0]         w_rgb_data_o               ;
FrameBoundCrop #(.SKIP_ROWS(4),.SKIP_COLS(2),.TOTAL_ROWS(720),.TOTAL_COLS(1280)) inst_FrameCrop(
    .clk_i                             (clk_pixel                 ),
    .rst_i                             (~rstn_pixel                ),
	
    .hs_i                              (lcd_hs              ),
    .vs_i                              (lcd_vs              ),
    .de_i                              (lcd_de              ),
    .data_i                            (hdmi_data            ),
	
    .vs_o                              (w_rgb_vs_o                ),
    .hs_o                              (w_rgb_hs_o                ),
    .de_o                              (w_rgb_de_o                ),
    .data_o                            (w_rgb_data_o              ) 
);
	
// =========================================================================================================================================
// HDMI Interface
// ========================================================================================================================================= 
	assign hdmi_txd0_rst_o = rst_pixel; 
	assign hdmi_txd1_rst_o = rst_pixel; 
	assign hdmi_txd2_rst_o = rst_pixel; 
	assign hdmi_txc_rst_o = rst_pixel; 
	
	assign hdmi_txd0_oe = 1'b1; 
	assign hdmi_txd1_oe = 1'b1; 
	assign hdmi_txd2_oe = 1'b1; 
	assign hdmi_txc_oe = 1'b1; 
	
	//-------------------------------------
	//Digilent HDMI-TX IP Modified by CB elec.
    rgb2dvi #(.ENABLE_OSERDES(0)) u_rgb2dvi
    (
    .oe_i                              (1                         ),//	Always enable output
    .bitflip_i                         (4'b0000                   ),//	Reverse clock & data lanes. 
		
    .aRst                              (1'b0                      ),
    .aRst_n                            (1'b1                      ),
		
    .PixelClk                          (clk_pixel                 ),//pixel clk = 74.25M
    .SerialClk                         (                          ),//pixel clk *5 = 371.25M
		
    .vid_pVSync                        (w_rgb_vs_o                    ),
    .vid_pHSync                        (w_rgb_hs_o                    ),
    .vid_pVDE                          (w_rgb_de_o                    ),
    .vid_pData                         (w_rgb_data_o),
		
    .txc_o                             (hdmi_txc_o                ),
    .txd0_o                            (hdmi_txd0_o               ),
    .txd1_o                            (hdmi_txd1_o               ),
    .txd2_o                            (hdmi_txd2_o               ) 
    );
		
	

 




	
	
endmodule


