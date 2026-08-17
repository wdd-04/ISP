module mwb 
(
    input                   I_clk  ,
    input                   I_rst_n,
    input  [7:0]            red_gain   ,   // 红色增益，Q1.7格式
    input  [7:0]            green_gain ,   // 绿色增益，Q1.7格式  
    input  [7:0]            blue_gain  ,   // 蓝色增益，Q1.7格式
    input                   I_tlast  ,
    input                   I_tuser  ,
    input  [23:0]           I_tdata  ,
    input                   I_tvalid , 
    output                  I_tready ,

    output                  O_tlast  ,
    output                  O_tuser  ,
    output [23:0]           O_tdata  ,
    output                  O_tvalid ,
    input                   O_tready
);

/*****************************************************************
                        24deta to RGB888                                        
*****************************************************************/
    reg  [2:0]          I_tlast_r ;
    reg  [2:0]          I_tuser_r ;
    reg  [2:0]          I_tvalid_r;
    wire [23:0] I_tdata_r1 = I_tdata[23:0] ;

    wire [7:0]  rgb888_r[3:0];
    wire [7:0]  rgb888_g[3:0];
    wire [7:0]  rgb888_b[3:0];

    reg  [15:0]  R_d[3:0];
    reg  [15:0]  G_d[3:0];
    reg  [15:0]  B_d[3:0];

    wire  [7:0]  R[3:0];
    wire  [7:0]  G[3:0];
    wire  [7:0]  B[3:0];

    // 乘法器相关信号声明
    wire  [15:0] mult_result_R_0;
    wire  [15:0] mult_result_G_0;
    wire  [15:0] mult_result_B_0;
    wire  mult_valid_R_0;
    wire  mult_valid_G_0;
    wire  mult_valid_B_0;
    
    // 合并所有valid信号
    wire mult_valid_0 = mult_valid_R_0 & mult_valid_G_0 & mult_valid_B_0;

    // 白平衡乘法器实例化 - 使用无符号乘法器
    unsigned_multiplier u_mult_R (
        .clk(I_clk),
        .rst_n(I_rst_n),
        .valid_in(I_tvalid),
        .a({8'd0, rgb888_r[0]}),  // 将8位RGB扩展到16位
        .b({8'd0, red_gain}),     // 增益信号
        .valid_out(mult_valid_R_0),
        .result(mult_result_R_0)
    );

    unsigned_multiplier u_mult_G (
        .clk(I_clk),
        .rst_n(I_rst_n),
        .valid_in(I_tvalid),
        .a({8'd0, rgb888_g[0]}),
        .b({8'd0, green_gain}),
        .valid_out(mult_valid_G_0),
        .result(mult_result_G_0)
    );

    unsigned_multiplier u_mult_B (
        .clk(I_clk),
        .rst_n(I_rst_n),
        .valid_in(I_tvalid),
        .a({8'd0, rgb888_b[0]}),
        .b({8'd0, blue_gain}),
        .valid_out(mult_valid_B_0),
        .result(mult_result_B_0)
    );

    assign   rgb888_r[0] = I_tdata_r1[16+:8];
    assign   rgb888_g[0] = I_tdata_r1[8+:8] ;
    assign   rgb888_b[0] = I_tdata_r1[0+:8] ;

/*****************************************************************
                      白平衡数据计算                                         
*****************************************************************/
    genvar i ;
    generate  for (i = 0;i<1 ;i=i+1 ) begin
    
    // 白平衡增益计算
    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n) begin
            R_d[i] <= 0;
            G_d[i] <= 0;
            B_d[i] <= 0;
        end
        else if(mult_valid_0)begin
            // 白平衡调整：RGB分量分别乘以对应的增益
            // 增益为Q1.7格式，需要右移7位
            R_d[i] <= mult_result_R_0 >>> 7;
            G_d[i] <= mult_result_G_0 >>> 7;
            B_d[i] <= mult_result_B_0 >>> 7;
        end
    end

    // 输出数据钳位处理
    assign  R[i] = (R_d[i][15:8] != 8'd0) ? 8'd255 : R_d[i][7:0];
    assign  G[i] = (G_d[i][15:8] != 8'd0) ? 8'd255 : G_d[i][7:0];
    assign  B[i] = (B_d[i][15:8] != 8'd0) ? 8'd255 : B_d[i][7:0];

    end
    endgenerate

/*****************************************************************
                             信号同步                                         
*****************************************************************/
    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n)
            {I_tlast_r,I_tuser_r,I_tvalid_r} <= 0;
        else begin
            I_tlast_r <= {I_tlast_r[1:0],I_tlast};
            I_tuser_r <= {I_tuser_r[1:0],I_tuser};
            I_tvalid_r <= {I_tvalid_r[1:0],I_tvalid};
        end
    end

    assign  O_tlast  = I_tlast_r[2];   
    assign  O_tuser  = I_tuser_r[2];   
    assign  O_tvalid = I_tvalid_r[2];
    assign  O_tdata  = {R[0],G[0],B[0]};
    assign  I_tready = O_tready;

endmodule

// 无符号乘法器模块
module unsigned_multiplier (
    input               clk,
    input               rst_n,
    input               valid_in,
    input      [15:0]   a,
    input      [15:0]   b,
    output reg          valid_out,
    output reg [15:0]   result
);

    reg [31:0] mult_temp;
    
    always @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            mult_temp <= 32'd0;
            valid_out <= 1'b0;
            result <= 16'd0;
        end
        else begin
            valid_out <= valid_in;
            if(valid_in) begin
                mult_temp <= a * b;
                result <= mult_temp[15:0];  // 取低16位
            end
        end
    end

endmodule