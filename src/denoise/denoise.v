module denoise_gaussian  #(
    parameter [12:0] IMG_WIDTH  = 640,  // 图像宽度，默认为640
    parameter [12:0] IMG_HEIGHT = 480   // 图像高度，默认为480
)
(
    input                   I_clk  ,    // 输入时钟信号
    input                   I_rst_n,    // 输入复位信号，低电平有效

    input                   I_tlast  ,  // 输入数据行结束标志
    input                   I_tuser  ,  // 输入数据帧头标志
    input [23:0]            I_tdata  ,  // 输入图像数据（单个像素，每个像素24位RGB）
    input                   I_tvalid ,  // 输入数据有效信号
    output                  I_tready ,  // 输入数据准备好信号

    output                  O_tlast  ,  // 输出数据行结束标志
    output                  O_tuser  ,  // 输出数据帧头标志
    output [23:0]           O_tdata  ,  // 输出图像数据（经过高斯滤波处理后的数据）
    output                  O_tvalid ,  // 输出数据有效信号
    input                   O_tready    // 输出数据准备好信号
);

    // 定义一个计算log2的函数，用于计算存储深度
    function integer clog2b(
        input integer depth
    );
        begin
            for(clog2b=0; depth>0; clog2b=clog2b+1)begin
                depth = depth >> 1;
            end
        end    
    endfunction

    localparam IMG_WIDTH_4x = (IMG_WIDTH);  // 图像宽度，因为一次处理1个像素

    wire              line_valid;         // 行有效信号
    wire [24*3-1:0]   last_line_buffer;   // 上一行的像素数据缓存
    wire [24*3-1:0]   cur_line_buffer ;   // 当前行的像素数据缓存
    wire [24*3-1:0]   next_line_buffer;   // 下一行的像素数据缓存

    // 定义矩阵，用于存储3x3窗口的像素数据，处理单个像素，所以矩阵大小为3x3
    reg  [23:0]   matrix00, matrix01, matrix02;
    reg  [23:0]   matrix10, matrix11, matrix12;
    reg  [23:0]   matrix20, matrix21, matrix22;
    wire          tuser,tlast;  // 帧头和行结束标志

    // 实例化行缓冲模块，用于获取上一行和下一行的数据
    image_line_buffer_denoise#(
        .IMG_WIDTH (IMG_WIDTH ) ,
        .IMG_HEIGHT(IMG_HEIGHT)  
    )image_line_buffer_denoise_d(
        /*input                 */.I_clk           (I_clk           ),  // 输入时钟信号
        /*input                 */.I_rst_n         (I_rst_n         ),  // 输入复位信号
                                      .I_tuser         (I_tuser         ),  // 输入帧头标志
                                      .I_tlast         (I_tlast         ),  // 输入行结束标志
        /*input wire            */.I_tvalid        (I_tvalid        ),  // 输入数据有效信号
        /*input wire [23:0]     */.I_tdata         (I_tdata         ),  // 输入图像数据
        /*output   reg          */.O_tlast         (tlast           ),  // 输出行结束标志
                                      .O_tuser         (tuser           ),  // 输出帧头标志
        /*output reg            */.O_tvalid        (line_valid      ),  // 行有效信号
        /*output reg [24*3-1:0] */.last_line_data  (last_line_buffer),  // 上一行数据
        /*output reg [24*3-1:0] */.cur_line_data   (cur_line_buffer ),  // 当前行数据
        /*output reg [24*3-1:0] */.next_line_data  (next_line_buffer)   // 下一行数据
    );

    // 在时钟上升沿将行缓冲的数据赋值给矩阵，用于之后的滤波计算
    always @(posedge I_clk or negedge I_rst_n) begin 
        if(!I_rst_n)begin
            // 重置矩阵元素为0
            {matrix00, matrix01, matrix02} <= 0;
            {matrix10, matrix11, matrix12} <= 0;
            {matrix20, matrix21, matrix22} <= 0;
        end
        else if(line_valid)begin
            // 将行缓冲的数据赋值给矩阵，用于构建3x3的窗口
            {matrix00, matrix01, matrix02} <= last_line_buffer;
            {matrix10, matrix11, matrix12} <= cur_line_buffer ;
            {matrix20, matrix21, matrix22} <= next_line_buffer;
        end
    end

    reg  [3:0]    tlast_d;     // 行结束标志的延迟寄存器，用于同步
    reg  [3:0]    tuser_d;     // 帧头标志的延迟寄存器，用于同步
    reg  [3:0]    tvalid_d;    // 数据有效信号的延迟寄存器，用于同步

    // 定义寄存器，用于存储RGB三个通道的中间计算值
    reg [12:0] R_sum1, G_sum1, B_sum1;
    reg [12:0] R_sum2, G_sum2, B_sum2;
    reg [12:0] R_sum3, G_sum3, B_sum3;
    reg [13:0] R_sum, G_sum, B_sum;
    reg [7:0]  R_new, G_new, B_new;

    // 定义线网，用于存储3x3窗口的RGB像素值
    wire [7:0] R1, G1, B1;
    wire [7:0] R2, G2, B2;
    wire [7:0] R3, G3, B3;
    wire [7:0] R4, G4, B4;
    wire [7:0] R5, G5, B5;
    wire [7:0] R6, G6, B6;
    wire [7:0] R7, G7, B7;
    wire [7:0] R8, G8, B8;
    wire [7:0] R9, G9, B9;

    // 将矩阵中的像素数据拆分为RGB三个通道
    assign {R1, G1, B1} = matrix00;
    assign {R2, G2, B2} = matrix01;
    assign {R3, G3, B3} = matrix02;
    assign {R4, G4, B4} = matrix10;
    assign {R5, G5, B5} = matrix11;
    assign {R6, G6, B6} = matrix12;
    assign {R7, G7, B7} = matrix20;
    assign {R8, G8, B8} = matrix21;
    assign {R9, G9, B9} = matrix22;

    /////////////////////////////矩阵计算
    // 矩阵模板：
    //        1 4 1
    //        4 12 4
    //        1 4 1
    // 这是一个高斯滤波器的核，用于平滑图像，消除噪声
    // 矩阵计算
    always @(posedge I_clk or negedge I_rst_n) begin 
        if(!I_rst_n)begin
            // 重置中间计算结果
            {R_sum1, G_sum1, B_sum1} <= 0;
            {R_sum2, G_sum2, B_sum2} <= 0;
            {R_sum3, G_sum3, B_sum3} <= 0;
        end
        else if(tvalid_d[0])begin
            // 对RGB三个通道分别进行加权求和计算
            R_sum1 <= R1 + {R2,{2{1'b0}}} + R3;  // 第一行：R1 + R2*4 + R3
            R_sum2 <= {R4,{2{1'b0}}} + {R5,{3{1'b0}}} + {R5,{2{1'b0}}} + {R6,{2{1'b0}}};  // 第二行：R4*4 + R5*12 + R6*4
            R_sum3 <= R7 + {R8,{2{1'b0}}} + R9;  // 第三行：R7 + R8*4 + R9

            G_sum1 <= G1 + {G2,{2{1'b0}}} + G3;  // 同上，绿色通道
            G_sum2 <= {G4,{2{1'b0}}} + {G5,{3{1'b0}}} + {G5,{2{1'b0}}} + {G6,{2{1'b0}}};
            G_sum3 <= G7 + {G8,{2{1'b0}}} + G9;

            B_sum1 <= B1 + {B2,{2{1'b0}}} + B3;  // 同上，蓝色通道
            B_sum2 <= {B4,{2{1'b0}}} + {B5,{3{1'b0}}} + {B5,{2{1'b0}}} + {B6,{2{1'b0}}};
            B_sum3 <= B7 + {B8,{2{1'b0}}} + B9;
        end
    end

    // 将三行的结果相加，得到总和
    always @(posedge I_clk or negedge I_rst_n) begin 
        if(!I_rst_n)begin
            {R_sum, G_sum, B_sum} <= 0;
        end 
        else if(tvalid_d[1])begin
            R_sum <= R_sum1 + R_sum2 + R_sum3;
            G_sum <= G_sum1 + G_sum2 + G_sum3;
            B_sum <= B_sum1 + B_sum2 + B_sum3;
        end
    end

    // 将计算结果右移5位（相当于除以32），得到滤波后的像素值
    always @(posedge I_clk or negedge I_rst_n) begin 
        if(!I_rst_n)begin
            {R_new, G_new, B_new} <= 0;
        end
        else if(tvalid_d[2])begin
            R_new <= R_sum[13]?8'hFF:R_sum[12:5];  // 饱和处理，超过255则取255
            G_new <= G_sum[13]?8'hFF:G_sum[12:5];
            B_new <= B_sum[13]?8'hFF:B_sum[12:5];
        end
    end

    // 输出数据，将新的像素值组合成输出数据
    assign O_tdata = {R_new, G_new, B_new};

    // 同步信号，通过延迟寄存器对齐tlast、tuser和tvalid信号
    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n)
            {tlast_d,tuser_d,tvalid_d} <= 0;
        else begin
            tlast_d <= {tlast_d[2:0],tlast};
            tuser_d <= {tuser_d[2:0],tuser};
            tvalid_d <= {tvalid_d[2:0],line_valid};
        end
    end

    // 将同步后的信号赋给输出端口
    assign  O_tlast    = tlast_d[3];   
    assign  O_tuser    = tuser_d[3];   
    assign  O_tvalid   = tvalid_d[3];

    // 输入准备信号与输出准备信号连接
    assign  I_tready = O_tready;

endmodule