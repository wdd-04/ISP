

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




//____________________RAW(BGGR) 2 RGB888_______________
wire rgb_vsync;
wire rgb_href ;
wire [7:0] rgb_red  ;
wire [7:0] rgb_green;
wire [7:0] rgb_blue ;
raw8_2_rgb888#(
	.H_SIZE(IMG_HDISP),    
	.V_SIZE(IMG_VDISP)
)  raw8_2_rgb888_u1
(
    //global clock
.I_clk     (clk    			),      
.I_rst_n   (rst_n  			),      
.I_raw_vs  (per_frame_vsync 		),      
.I_raw_de  (per_frame_href		),      
.I_raw_data(per_img_raw		),     
.O_rgb_vs  (rgb_vsync),  
.O_rgb_de  (rgb_href ),  
.O_rgb_r   (rgb_red  	),  
.O_rgb_g   (rgb_green  ),  
.O_rgb_b   (rgb_blue   )
);

//___________________rgb2yuv_________________
wire 	   csc_href; 	 
wire 	   csc_vsync;	 
wire [7:0] csc_y ;	 	 
wire [7:0] csc_u ;	 	 
wire [7:0] csc_v ;  	 
isp_csc #(
	.BITS  (8),
	.WIDTH (IMG_HDISP),
	.HEIGHT(IMG_VDISP) 
) isp_csc_u1
(
	.pclk     (clk     	 ),
	.rst_n	 (rst_n	 	 ),
	.in_href (rgb_href	 ),
	.in_vsync(rgb_vsync	 ),
	.in_r	 (rgb_red  	 ),
	.in_g	 (rgb_green	 ),
	.in_b	 (rgb_blue 	 ),
	.out_href (csc_href 	 ),
	.out_vsync(csc_vsync	 ),
	.out_y	 (csc_y	 	 ),
	.out_u	 (csc_u	 	 ),
	.out_v    (csc_v   	 )
);

//____________________ee_______________________
wire ee_href;
wire ee_vsync;
wire [7:0] ee_y;
wire [7:0] ee_u;
wire [7:0] ee_v;
isp_ee#(
	.BITS  (8  ),
	.WIDTH (IMG_HDISP ),
	.HEIGHT(IMG_VDISP)
) isp_ee_u1
(
	.pclk		(clk),
	.rst_n		(rst_n),
	.in_href	(csc_href),
	.in_vsync	(csc_vsync),
	.in_y		(csc_y),
	.in_u		(csc_u),
	.in_v		(csc_v),
	.out_href	(ee_href),
	.out_vsync	(ee_vsync),
	.out_y		(ee_y),
	.out_u		(ee_u),
	.out_v		(ee_v)
);




//____________________yuv2rgb_______________________
	
Image_YCbCr444_RGB888 u_Image_YCbCr444_RGB888
(
	.clk             (clk             ),  
	.rst_n			 (rst_n			 ),	
	.per_frame_vsync (ee_vsync ),	
	.per_frame_href	 (ee_href	 ),	
	.per_frame_clken ( per_frame_clken),	
	.per_img_Y		 (ee_y		 ),	
	.per_img_Cb		 (ee_u		 ),	
	.per_img_Cr		 (ee_v		 ),	
	.post_frame_vsync(post_frame_vsync),	
	.post_frame_href (post_frame_href ),	
	.post_frame_clken(post_frame_clken),	
	.post_img_red	 (post_img_red	 ),	
	.post_img_green	 (post_img_green	 ),	
	.post_img_blue	 (post_img_blue	 )	
);





endmodule
