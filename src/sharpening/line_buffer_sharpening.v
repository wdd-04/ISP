`timescale 1ns / 1ps

module line_buffer_sharpening#(
    parameter IMG_HEIGHT = 1080,
    parameter IMG_WIDTH  = 1920
)
(
    input                             I_clk  ,
    input                             I_rst_n,
    input                             I_tuser,
    input  wire                       I_valid,
    input  wire      [23:0]           I_data ,    // 修改为24位RGB888数据
    output wire                       O_valid,
    output wire      [23:0]           O_data     // 修改为24位RGB888数据
);

    wire        rd_en;

    reg [10:0]  addra;
    reg [10:0]  addrb;
    reg [23:0]  data_d0;     // 修改为24位
    reg         valid_d0;

    localparam IMG_WIDTH_1x = IMG_WIDTH;  // 修改为单像素处理单位
    
    // 数据和有效信号的寄存，延时一个时钟
    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n) begin
            data_d0  <= 0;
            valid_d0 <= 0;
        end else begin
            data_d0  <= I_data;
            valid_d0 <= I_valid;
        end
    end  

    // 写地址计数器
    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n || I_tuser) begin
            addra <= 0;
        end 
        else if(valid_d0)begin
            addra <= (addra == IMG_WIDTH_1x -1) ? 0 : addra + 1'b1;
        end
    end
    
    // 行结束标志锁存
    reg tlast_lock_d0;
    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n || I_tuser) begin
            tlast_lock_d0 <= 1'b0;
        end
        else if((tlast_lock_d0 == 1'b0) & (addra == IMG_WIDTH_1x -1))
            tlast_lock_d0 <= 1'b1;
    end
    

    assign rd_en = I_valid && tlast_lock_d0 ? 1'b1 : 1'b0;
    
    // 读地址计数器
    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n || I_tuser) begin
            addrb <= 0;
        end else begin
            addrb <= rd_en ? (addrb == IMG_WIDTH_1x - 1) ? 0 : addrb + 1'b1 : addrb;
        end
    end 

    assign O_valid = valid_d0 && tlast_lock_d0 ? 1'b1 : 1'b0;

    // 实例化BRAM IP核(需要修改位宽)
    blk_mem_gen_sharpening blk_mem_gen_sharpening (
      .clk (I_clk  ),     // input wire clka
      .we_a  (valid_d0),    // input wire [0 : 0] wea
      .addr_a(addra  ),     // input wire [10 : 0] addra
      .wdata_a (data_d0),      // input wire [23 : 0] dina
      .addr_b(addrb  ),     // input wire [10 : 0] addrb
      .rdata_b(O_data )        // output wire [23 : 0] doutb
    );

endmodule