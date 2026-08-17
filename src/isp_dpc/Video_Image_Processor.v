

`timescale 1ns/1ns
module TOP
(
	//global clock
	input				clk,  				//cmos video pixel clock
	input				rst_n,				//global reset

	//Image data prepred to be processd
	input				per_frame_vsync,	//Prepared Image data vsync valid signal
	input				per_frame_href,		//Prepared Image data href vaild  signal
	input				per_frame_clken,	//Prepared Image data output/capture enable clock
	input 		[3:0]	per_img_mode,		// 
	input		[7:0]	per_img_raw,		//Prepared Image red data to be processed
	input		[7:0]	per_img_red,		//Prepared Image red data to be processed
	input		[7:0]	per_img_green,		//Prepared Image green data to be processed
	input		[7:0]	per_img_blue,		//Prepared Image blue data to be processed

	//Image data has been processd
	output				post_frame_vsync,	//Processed Image data vsync valid signal
	output				post_frame_href,	//Processed Image data href vaild  signal
	output				post_frame_clken,	//Processed Image data output/capture enable clock
	output 		[3:0]	post_img_mode,		// 0 for YCbCr, 1 for rgb 2 for raw......
	output		[7:0]	post_img_Y,			//Processed Image brightness output
	output		[7:0]	post_img_Cb,			//Processed Image blue shading output
	output		[7:0]	post_img_Cr,			//Processed Image red shading output
	output		[7:0]	post_img_red,
	output		[7:0]	post_img_green,
	output		[7:0]	post_img_blue,
	output		[7:0]	post_img_raw,
	output 				post_img_bit
);

parameter IMG_HDISP=1920;
parameter IMG_VDISP=1080;
parameter IMG_HBLANLK=11'd5;
parameter DELAY_NUM=IMG_HBLANLK;
parameter BAYER =3 ;//0:RGGB 1:GRBG 2:GBRG 3:BGGR

assign post_img_mode = 1; 

//____________________________dpc__________________
wire [7:0] threshold; //dpc阈值:越小,检测越松,坏点检测数越多
assign threshold = 128;


wire dpc_href;	
wire dpc_vsync;	
wire [7:0] dpc_raw;

isp_dpc #(
	.BITS	(8),
	.WIDTH 	(IMG_HDISP),
	.HEIGHT	(IMG_VDISP),
	.BAYER	(BAYER) 
) isp_dpc_u1
(
	.pclk		(clk		),
	.rst_n		(rst_n		),
	.threshold	(threshold	), 
	.in_href	(per_frame_href	),
	.in_vsync	(per_frame_vsync	),
	.in_raw		(per_img_raw		),
	.out_href	(dpc_href	),
	.out_vsync	(dpc_vsync	),
	.out_raw	(dpc_raw	)
);




//____________________RAW(BGGR) 2 RGB888_______________
raw8_2_rgb888#(
	.H_SIZE(IMG_HDISP),    
	.V_SIZE(IMG_VDISP)
)  raw8_2_rgb888_u1
(
    //global clock
.I_clk     (clk    			),      
.I_rst_n   (rst_n  			),      
.I_raw_vs  (dpc_vsync 		),      
.I_raw_de  (dpc_href		),      
.I_raw_data(dpc_raw		),     
.O_rgb_vs  (post_frame_vsync),  
.O_rgb_de  (post_frame_href ),  
.O_rgb_r   (post_img_red  	),  
.O_rgb_g   (post_img_green  ),  
.O_rgb_b   (post_img_blue   )
);







endmodule
