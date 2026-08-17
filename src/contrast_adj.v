module contrast_adj /*#(
    parameter  contrast_level   = 160 //对比度的调节参数，数值示例：128对应1.0
)*/
(
    input                   I_clk  ,
    input                   I_rst_n,
    input  [8:0]            contrast_level , 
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

    reg  [9:0]  R_d[3:0];
    reg  [9:0]  G_d[3:0];
    reg  [9:0]  B_d[3:0];

    wire  [7:0]  R[3:0];
    wire  [7:0]  G[3:0];
    wire  [7:0]  B[3:0];

    reg  [15:0] pixel_shifted_R[3:0];
    reg  [15:0] pixel_shifted_G[3:0];
    reg  [15:0] pixel_shifted_B[3:0];

    reg  [15:0] temp_value_R[3:0];
    reg  [15:0] temp_value_G[3:0];
    reg  [15:0] temp_value_B[3:0];

    // 乘法器相关信号声明 (为每个乘法器创建独立信号)
    wire  [24:0] mult_result_R_0;
    wire  [24:0] mult_result_G_0;
    wire  [24:0] mult_result_B_0;
    wire  mult_valid_R_0;
    wire  mult_valid_G_0;
    wire  mult_valid_B_0;
    
    // 合并所有valid信号
    wire mult_valid_0 = mult_valid_R_0 & mult_valid_G_0 & mult_valid_B_0;

    // 乘法器实例化 (在generate块外实例化，针对i=0的情况)
    signed_multiplier u_mult_R (
        .clk(I_clk),
        .rst_n(I_rst_n),
        .valid_in(I_tvalid),
        .a(pixel_shifted_R[0]),
        .b(contrast_level),
        .valid_out(mult_valid_R_0),
        .result(mult_result_R_0)
    );

    signed_multiplier u_mult_G (
        .clk(I_clk),
        .rst_n(I_rst_n),
        .valid_in(I_tvalid),
        .a(pixel_shifted_G[0]),
        .b(contrast_level),
        .valid_out(mult_valid_G_0),
        .result(mult_result_G_0)
    );

    signed_multiplier u_mult_B (
        .clk(I_clk),
        .rst_n(I_rst_n),
        .valid_in(I_tvalid),
        .a(pixel_shifted_B[0]),
        .b(contrast_level),
        .valid_out(mult_valid_B_0),
        .result(mult_result_B_0)
    );

    assign   rgb888_r[0] = I_tdata_r1[16+:8];
    assign   rgb888_g[0] = I_tdata_r1[8+:8] ;
    assign   rgb888_b[0] = I_tdata_r1[0+:8] ;



/*****************************************************************
                      数据计算                                         
*****************************************************************/


    
    genvar i ;
    generate  for (i = 0;i<1 ;i=i+1 ) begin
    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n) begin
            pixel_shifted_R[i] <= 0;
            pixel_shifted_G[i] <= 0;
            pixel_shifted_B[i] <= 0;
        end
        else if(I_tvalid)begin
            pixel_shifted_R[i] <= {8'd0, rgb888_r[i]} - 16'd128;
            pixel_shifted_G[i] <= {8'd0, rgb888_g[i]} - 16'd128;
            pixel_shifted_B[i] <= {8'd0, rgb888_b[i]} - 16'd128;
        end
    end

    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n) begin
            temp_value_R[i] <= 0;
            temp_value_G[i] <= 0;
            temp_value_B[i] <= 0;
        end
        else if(I_tvalid_r[0] && mult_valid_0)begin
          
            // 使用乘法器的结果进行计算
            temp_value_R[i] <= mult_result_R_0 >>> 7; // 对比度调整，contrast_level是Q0.7格式，需要算术右移7位
            temp_value_G[i] <= mult_result_G_0 >>> 7;
            temp_value_B[i] <= mult_result_B_0 >>> 7;
            
        end
    end

    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n) begin
            R_d[i] <= 0;
            G_d[i] <= 0;
            B_d[i] <= 0;
        end
        else if(I_tvalid_r[1])begin
            R_d[i] <= temp_value_R[i] + 16'd128;// 对比度调整，contrast_level是Q0.7格式，需要算术右移7位
            G_d[i] <= temp_value_G[i] + 16'd128;
            B_d[i] <= temp_value_B[i] + 16'd128;
        end
    end

    assign  R[i] = (R_d[i][9])?0:(R_d[i][8])?255:R_d[i][7:0];
    assign  G[i] = (G_d[i][9])?0:(G_d[i][8])?255:G_d[i][7:0];
    assign  B[i] = (B_d[i][9])?0:(B_d[i][8])?255:B_d[i][7:0];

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

    assign O_tdata = {R[0],G[0],B[0]};

    assign I_tready = O_tready;
endmodule