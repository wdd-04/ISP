`timescale 1ns / 1ps
module sharpening  #(   
    parameter [12:0] IMG_WIDTH  = 640,     // 图像宽度，默认640
    parameter [12:0] IMG_HEIGHT = 480      // 图像高度，默认480
) 
(
    input                   I_clk  ,       // 输入时钟信号
    input                   I_rst_n,       // 复位信号，低电平有效

    input                   I_tlast  ,     // 输入图像行结束信号
    input                   I_tuser  ,     // 输入图像帧开始信号
    input [23:0]            I_tdata  ,     // 输入数据，24位，包含1个像素，RGB888格式
    input                   I_tvalid ,     // 输入数据有效信号
    output                  I_tready ,     // 输入数据准备好接收信号

    output                  O_tlast  ,     // 输出图像行结束信号
    output                  O_tuser  ,     // 输出图像帧开始信号
    output [23:0]           O_tdata  ,     // 输出数据，24位，包含1个像素，RGB888格式
    output                  O_tvalid ,     // 输出数据有效信号
    input                   O_tready        // 输出数据准备好发送信号
);

    // 函数：计算给定深度所需的最小位宽，类似于对数函数log2
    function integer clog2b(
        input integer depth
    );
        begin
            for(clog2b=0; depth>0; clog2b=clog2b+1)begin
                depth = depth >> 1; // 右移一位，相当于除以2
            end
        end    
    endfunction

    // 定义局部参数
    localparam MATRIX_WIDTH = IMG_WIDTH-1;    // 卷积矩阵的宽度
    localparam IMG_WIDTH_4x = IMG_WIDTH;      // 图像宽度

    // 定义中间寄存器用于存储卷积计算的结果
    reg [9:0] R_sum1, G_sum1, B_sum1;   // 存储第一部分的累加结果
    reg [9:0] R_sum2, G_sum2, B_sum2;   // 存储第二部分的累加结果
    reg [9:0] R_sum3, G_sum3, B_sum3;   // 存储第三部分的累加结果
    reg [7:0] R5_d0, G5_d0, B5_d0;      // 存储中心像素的RGB值

    // 定义用于存储卷积结果的线网
    wire [11:0] R_sum_d, G_sum_d, B_sum_d;  // 存储卷积计算的结果

    // 定义行缓冲相关信号
    wire              line_valid;             // 行有效信号
    wire [24*3-1:0]   last_line_buffer;       // 上一行的像素数据缓存
    wire [24*3-1:0]   cur_line_buffer ;       // 当前行的像素数据缓存
    wire [24*3-1:0]   next_line_buffer;       // 下一行的像素数据缓存

    // 定义用于存储卷积核各个像素值的线网
    wire [7:0] R1, G1, B1;    // 卷积核位置1的RGB值
    wire [7:0] R2, G2, B2;    // 卷积核位置2的RGB值
    wire [7:0] R3, G3, B3;    // 卷积核位置3的RGB值
    wire [7:0] R4, G4, B4;    // 卷积核位置4的RGB值
    wire [7:0] R5, G5, B5;    // 卷积核位置5（中心像素）的RGB值
    wire [7:0] R6, G6, B6;    // 卷积核位置6的RGB值
    wire [7:0] R7, G7, B7;    // 卷积核位置7的RGB值
    wire [7:0] R8, G8, B8;    // 卷积核位置8的RGB值
    wire [7:0] R9, G9, B9;    // 卷积核位置9的RGB值

    // 定义控制信号的延时寄存器
    reg            valid_d0,valid_d1,valid_d2,valid_d3; // 有效信号的延时寄存器
    reg   [7:0]    R,G,B;                // 输出的RGB值
    reg   [11:0]   R_sum, G_sum, B_sum;  // 卷积计算的中间结果
    wire  [23:0]   rgb_data;             // 输出的RGB数据

    // 定义矩阵缓存寄存器，用于存储卷积矩阵的像素值
    reg  [23:0]   matrix00, matrix01, matrix02;
    reg  [23:0]   matrix10, matrix11, matrix12;
    reg  [23:0]   matrix20, matrix21, matrix22;
    wire          tuser,tlast; // 帧开始和行结束信号

    // 实例化行缓冲器模块，用于缓存图像数据，提供卷积计算所需的像素数据
    image_line_buffer_sharpening#(
        .IMG_WIDTH (IMG_WIDTH ) ,
        .IMG_HEIGHT(IMG_HEIGHT)  
    )image_line_buffer_sharpening(
        /*input                 */.I_clk           (I_clk           ), // 时钟信号
        /*input                 */.I_rst_n         (I_rst_n         ), // 复位信号
                                      .I_tuser         (I_tuser         ), // 输入帧开始信号
                                      .I_tlast         (I_tlast         ), // 输入行结束信号
        /*input wire            */.I_tvalid        (I_tvalid        ), // 数据有效信号
        /*input wire [23:0]     */.I_tdata         (I_tdata         ), // 输入数据
        /*output   reg          */.O_tlast         (tlast           ), // 输出行结束信号
                                      .O_tuser         (tuser           ), // 输出帧开始信号
        /*output reg            */.O_tvalid        (line_valid      ), // 行有效信号
        /*output reg [24*3-1:0] */.last_line_data  (last_line_buffer), // 上一行的数据
        /*output reg [24*3-1:0] */.cur_line_data   (cur_line_buffer ), // 当前行的数据
        /*output reg [24*3-1:0] */.next_line_data  (next_line_buffer)  // 下一行的数据
    );

    // 在时钟的上升沿，对矩阵缓存进行更新
    always @(posedge I_clk or negedge I_rst_n) begin 
        if(!I_rst_n)begin
            // 复位时，清零矩阵缓存
            {matrix00, matrix01, matrix02} <= 0;
            {matrix10, matrix11, matrix12} <= 0;
            {matrix20, matrix21, matrix22} <= 0;
        end
        else if(line_valid)begin
            // 当行有效时，更新矩阵缓存
            {matrix00, matrix01, matrix02} <= last_line_buffer;
            {matrix10, matrix11, matrix12} <= cur_line_buffer ;
            {matrix20, matrix21, matrix22} <= next_line_buffer;
        end
    end

    // 将矩阵缓存的数据解析为各个像素的RGB值，供卷积计算使用
    assign {R1, G1, B1} = matrix00;
    assign {R2, G2, B2} = matrix01;
    assign {R3, G3, B3} = matrix02;
    assign {R4, G4, B4} = matrix10;
    assign {R5, G5, B5} = matrix11;
    assign {R6, G6, B6} = matrix12;
    assign {R7, G7, B7} = matrix20;
    assign {R8, G8, B8} = matrix21;
    assign {R9, G9, B9} = matrix22;

    // 卷积矩阵计算
    always @(posedge I_clk or negedge I_rst_n) begin 
        if(!I_rst_n)begin
            // 复位时，清零所有寄存器
            {R_sum1, G_sum1, B_sum1} <= 0;
            {R_sum2, G_sum2, B_sum2} <= 0;
            {R_sum3, G_sum3, B_sum3} <= 0;
            {R5_d0, G5_d0, B5_d0} <= 0;
        end
        else if(valid_d0)begin
            // 计算卷积矩阵的累加值
            R_sum1 <= R1 + R4 + R7;
            R_sum2 <= R2 + R8;
            R_sum3 <= R3 + R6 + R9;
            
            G_sum1 <= G1 + G4 + G7;
            G_sum2 <= G2 + G8;
            G_sum3 <= G3 + G6 + G9;
            
            B_sum1 <= B1 + B4 + B7;
            B_sum2 <= B2 + B8;
            B_sum3 <= B3 + B6 + B9;
            {R5_d0, G5_d0, B5_d0} <= {R5, G5, B5}; // 存储中心像素的RGB值
        end
    end
    
    // 计算卷积结果
    assign R_sum_d = {R5_d0,3'd0} - (R_sum1 + R_sum2 + R_sum3);
    assign G_sum_d = {G5_d0,3'd0} - (G_sum1 + G_sum2 + G_sum3);
    assign B_sum_d = {B5_d0,3'd0} - (B_sum1 + B_sum2 + B_sum3);

    // 将卷积结果与中心像素叠加，形成锐化效果
    always @(posedge I_clk or negedge I_rst_n) begin 
        if(!I_rst_n)begin
            {R_sum, G_sum, B_sum} <= 0;
        end 
        else if(valid_d1) begin
            R_sum <= R5_d0 + {{3{R_sum_d[11]}}, R_sum_d[11:3]};
            G_sum <= G5_d0 + {{3{G_sum_d[11]}}, G_sum_d[11:3]};
            B_sum <= B5_d0 + {{3{B_sum_d[11]}}, B_sum_d[11:3]};
        end 
    end
    
    // 对结果进行饱和处理，限制在0-255之间
    always @(posedge I_clk or negedge I_rst_n) begin 
        if(!I_rst_n)begin
            {R, G, B} <= 0;
        end 
        else if(valid_d2) begin
            R <= (R_sum[11]) ? 0 : (R_sum[10:8]) ? 255 : R_sum[7:0];
            G <= (G_sum[11]) ? 0 : (G_sum[10:8]) ? 255 : G_sum[7:0];
            B <= (B_sum[11]) ? 0 : (B_sum[10:8]) ? 255 : B_sum[7:0];
        end
    end

    // 将处理后的RGB数据拼接成输出数据
    assign  rgb_data = {R,G,B};

    // 控制信号的延时，保证数据和控制信号同步
    always @(posedge I_clk or negedge I_rst_n) begin 
        if(!I_rst_n)begin
            valid_d0 <= 0;
            valid_d1 <= 0;
            valid_d2 <= 0;
            valid_d3 <= 0;
        end
        else begin
            valid_d0 <= line_valid;
            valid_d1 <= valid_d0;
            valid_d2 <= valid_d1;
            valid_d3 <= valid_d2;
        end
    end

    // 行结束和帧开始信号的延时，同步到输出数据
    reg  tlast_d0, tlast_d1, tlast_d2, tlast_d3;
    reg  tuser_d0, tuser_d1, tuser_d2, tuser_d3;
    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n) begin
            {tlast_d0, tlast_d1, tlast_d2, tlast_d3} <= 0;
            {tuser_d0, tuser_d1, tuser_d2, tuser_d3} <= 0;
        end
        else begin
            tlast_d0 <= tlast;
            tlast_d1 <= tlast_d0;
            tlast_d2 <= tlast_d1;
            tlast_d3 <= tlast_d2;
            
            tuser_d0 <= tuser;
            tuser_d1 <= tuser_d0;
            tuser_d2 <= tuser_d1;
            tuser_d3 <= tuser_d2;
        end
    end

    // 输出处理后的数据和控制信号
    assign  O_tdata  = rgb_data;         // 输出数据
    assign  O_tlast  = tlast_d3;         // 输出行结束信号
    assign  O_tuser  = tuser_d3;         // 输出帧开始信号
    assign  O_tvalid = valid_d3;         // 输出数据有效信号

    assign  I_tready = O_tready;         // 输入准备好信号与输出准备好信号一致

endmodule