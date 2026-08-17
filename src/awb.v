module awb_combined  #(   
    parameter IMG_HEIGHT = 1080,   // 图像高度参数，默认值为1080
    parameter IMG_WIDTH  = 1920,   // 图像宽度参数，默认值为1920
    parameter ALPHA = 32'd32768    // α=0.5 in Q16.16 (0.5 * 65536 = 32768)
) 
(
    input                   I_clk  ,    // 输入时钟信号
    input                   I_rst_n,    // 输入复位信号，低电平有效

    input                   I_tlast  ,  // 行结束信号
    input                   I_tuser  ,  // 帧开始信号
    input [23:0]            I_tdata  ,  // 输入数据，RGB值，每个像素24位
    input                   I_tvalid ,  // 输入数据有效信号
    output                  I_tready ,  // 输入数据准备好信号

    output                  O_tlast  ,  // 输出行结束信号
    output                  O_tuser  ,  // 输出帧开始信号
    output [23:0]           O_tdata  ,  // 输出数据
    output                  O_tvalid ,  // 输出数据有效信号
    input                   O_tready    // 输出数据准备好信号
);

// 寄存器定义
reg         I_tvalid_r0,I_tvalid_r1,I_tvalid_r2,I_tvalid_r3,I_tvalid_r4; 
reg  [23:0] I_tdata_d0,I_tdata_d1,I_tdata_d2,I_tdata_d3;

// 累加RGB通道的数值，用于计算平均值（灰度世界部分）
reg  [31:0] sum_r, sum_g, sum_b;
reg  [31:0] pixel_count;  // 像素计数

// 最大值统计（完美反射部分）
reg  [7:0] max_r, max_g, max_b;

wire  [7:0] rgb888_r_d0, rgb888_g_d0, rgb888_b_d0;
wire  [7:0] rgb888_r_d1, rgb888_g_d1, rgb888_b_d1;
wire  [7:0] rgb888_r_d2, rgb888_g_d2, rgb888_b_d2;

// 对输入数据和有效信号进行寄存，形成流水线
always @(posedge I_clk or negedge I_rst_n) begin
    if (!I_rst_n) begin
        I_tdata_d0  <= 0;
        I_tdata_d1  <= 0;
        I_tdata_d2  <= 0;
        I_tdata_d3  <= 0;
        {I_tvalid_r0,I_tvalid_r1,I_tvalid_r2} <= 0;
    end else begin
        I_tdata_d0  <= I_tdata;
        I_tdata_d1  <= I_tdata_d0;
        I_tdata_d2  <= I_tdata_d1;
        I_tdata_d3  <= I_tdata_d2;
        I_tvalid_r0 <= I_tvalid;
        I_tvalid_r1 <= I_tvalid_r0;
        I_tvalid_r2 <= I_tvalid_r1;
    end
end

assign rgb888_r_d0 = I_tdata_d0[23:16];
assign rgb888_g_d0 = I_tdata_d0[15:8];
assign rgb888_b_d0 = I_tdata_d0[7:0];

assign rgb888_r_d1 = I_tdata_d1[23:16];
assign rgb888_g_d1 = I_tdata_d1[15:8];
assign rgb888_b_d1 = I_tdata_d1[7:0];

assign rgb888_r_d2 = I_tdata_d2[23:16];
assign rgb888_g_d2 = I_tdata_d2[15:8];
assign rgb888_b_d2 = I_tdata_d2[7:0];

// 像素计数
always @(posedge I_clk or negedge I_rst_n) begin
    if (!I_rst_n || I_tuser) begin
        pixel_count <= 0;
    end else if (I_tvalid_r0) begin
        pixel_count <= pixel_count + 1;
    end
end

// 累加RGB值（灰度世界部分）
always @(posedge I_clk or negedge I_rst_n) begin
    if (!I_rst_n || I_tuser) begin
        sum_r <= 0;
        sum_g <= 0;
        sum_b <= 0;
    end else if (I_tvalid_r0) begin
        sum_r <= sum_r + {24'h0, rgb888_r_d0};
        sum_g <= sum_g + {24'h0, rgb888_g_d0};
        sum_b <= sum_b + {24'h0, rgb888_b_d0};
    end
end

// 最大值统计（完美反射部分）
always @(posedge I_clk or negedge I_rst_n) begin
    if (!I_rst_n || I_tuser) begin
        max_r <= 0;
        max_g <= 0;
        max_b <= 0;
    end else if (I_tvalid_r0) begin
        if (rgb888_r_d0 > max_r) max_r <= rgb888_r_d0;
        if (rgb888_g_d0 > max_g) max_g <= rgb888_g_d0;
        if (rgb888_b_d0 > max_b) max_b <= rgb888_b_d0;
    end
end

// 计算平均值 - 使用除法器
wire avg_done;
wire [79:0] avg_r_data, avg_g_data, avg_b_data;

div_gen_awb div_avg_r (
    .aclk(I_clk),
    .s_axis_divisor_tvalid(I_tlast),
    .s_axis_divisor_tdata(pixel_count),
    .s_axis_dividend_tvalid(I_tlast),
    .s_axis_dividend_tdata(sum_r),
    .m_axis_dout_tvalid(avg_done),
    .m_axis_dout_tdata(avg_r_data)
);

div_gen_awb div_avg_g (
    .aclk(I_clk),
    .s_axis_divisor_tvalid(I_tlast),
    .s_axis_divisor_tdata(pixel_count),
    .s_axis_dividend_tvalid(I_tlast),
    .s_axis_dividend_tdata(sum_g),
    .m_axis_dout_tvalid(),
    .m_axis_dout_tdata(avg_g_data)
);

div_gen_awb div_avg_b (
    .aclk(I_clk),
    .s_axis_divisor_tvalid(I_tlast),
    .s_axis_divisor_tdata(pixel_count),
    .s_axis_dividend_tvalid(I_tlast),
    .s_axis_dividend_tdata(sum_b),
    .m_axis_dout_tvalid(),
    .m_axis_dout_tdata(avg_b_data)
);

// 提取平均值（Q16.16格式）
wire [31:0] avg_r, avg_g, avg_b;
assign avg_r = avg_r_data[47:16];
assign avg_g = avg_g_data[47:16];
assign avg_b = avg_b_data[47:16];

// 计算K_ave = (avg_r + avg_g + avg_b) / 3
wire [31:0] sum_avg;
wire k_ave_done;
wire [79:0] k_ave_data;

assign sum_avg = avg_r + avg_g + avg_b;

div_gen_awb div_k_ave (
    .aclk(I_clk),
    .s_axis_divisor_tvalid(avg_done),
    .s_axis_divisor_tdata(32'd3),
    .s_axis_dividend_tvalid(avg_done),
    .s_axis_dividend_tdata(sum_avg),
    .m_axis_dout_tvalid(k_ave_done),
    .m_axis_dout_tdata(k_ave_data)
);

wire [31:0] K_ave;
assign K_ave = k_ave_data[47:16];

// 计算K_max = (max_r + max_g + max_b) / 3
wire [31:0] sum_max;
wire k_max_done;
wire [79:0] k_max_data;

assign sum_max = {24'h0, max_r} + {24'h0, max_g} + {24'h0, max_b};

div_gen_awb div_k_max (
    .aclk(I_clk),
    .s_axis_divisor_tvalid(avg_done),
    .s_axis_divisor_tdata(32'd3),
    .s_axis_dividend_tvalid(avg_done),
    .s_axis_dividend_tdata(sum_max),
    .m_axis_dout_tvalid(k_max_done),
    .m_axis_dout_tdata(k_max_data)
);

wire [31:0] K_max;
assign K_max = k_max_data[47:16];

// 增益计算模块 - 使用正确的结合公式
wire [31:0] gain_r, gain_g, gain_b;
wire gain_valid;

gain_calculator_combined gain_calc (
    .clk(I_clk),
    .rst_n(I_rst_n),
    .valid(k_ave_done & k_max_done),
    .avg_r(avg_r),
    .avg_g(avg_g),
    .avg_b(avg_b),
    .max_r({24'h0, max_r}),
    .max_g({24'h0, max_g}),
    .max_b({24'h0, max_b}),
    .K_ave(K_ave),
    .K_max(K_max),
    .alpha(ALPHA),
    .gain_r(gain_r),
    .gain_g(gain_g),
    .gain_b(gain_b),
    .valid_out(gain_valid)
);

// 应用增益到像素数据
reg [31:0] corrected_r, corrected_g, corrected_b;
reg corrected_valid;

always @(posedge I_clk or negedge I_rst_n) begin
    if (!I_rst_n) begin
        corrected_r <= 0;
        corrected_g <= 0;
        corrected_b <= 0;
        corrected_valid <= 0;
    end else if (gain_valid && I_tvalid_r2) begin
        // 使用乘法应用增益
        corrected_r <= (gain_r * {24'h0, rgb888_r_d2}) >> 16;
        corrected_g <= (gain_g * {24'h0, rgb888_g_d2}) >> 16;
        corrected_b <= (gain_b * {24'h0, rgb888_b_d2}) >> 16;
        corrected_valid <= 1;
    end else begin
        corrected_valid <= 0;
    end
end

// 截断处理
wire [7:0] final_r, final_g, final_b;
assign final_r = (corrected_r[31:24] != 0) ? 8'hFF : corrected_r[23:16];
assign final_g = (corrected_g[31:24] != 0) ? 8'hFF : corrected_g[23:16];
assign final_b = (corrected_b[31:24] != 0) ? 8'hFF : corrected_b[23:16];

// 同步信号处理
reg I_tuser_r0, I_tuser_r1, I_tuser_r2, I_tuser_r3, I_tuser_r4;
reg I_tlast_r0, I_tlast_r1, I_tlast_r2, I_tlast_r3, I_tlast_r4;

always @(posedge I_clk or negedge I_rst_n) begin
    if(!I_rst_n) begin
        I_tvalid_r3 <= 0;
        I_tvalid_r4 <= 0;
        I_tuser_r0 <= 0; I_tuser_r1 <= 0; I_tuser_r2 <= 0; I_tuser_r3 <= 0; I_tuser_r4 <= 0;
        I_tlast_r0 <= 0; I_tlast_r1 <= 0; I_tlast_r2 <= 0; I_tlast_r3 <= 0; I_tlast_r4 <= 0;
    end else begin
        I_tvalid_r3 <= corrected_valid;
        I_tvalid_r4 <= I_tvalid_r3;
        I_tuser_r0 <= I_tuser; I_tuser_r1 <= I_tuser_r0; 
        I_tuser_r2 <= I_tuser_r1; I_tuser_r3 <= I_tuser_r2; I_tuser_r4 <= I_tuser_r3;
        I_tlast_r0 <= I_tlast; I_tlast_r1 <= I_tlast_r0;
        I_tlast_r2 <= I_tlast_r1; I_tlast_r3 <= I_tlast_r2; I_tlast_r4 <= I_tlast_r3;
    end
end

// 输出信号
assign O_tlast  = I_tlast_r4;
assign O_tuser  = I_tuser_r4;
assign O_tvalid = I_tvalid_r4;
assign O_tdata  = O_tvalid ? {final_r, final_g, final_b} : 0;
assign I_tready = O_tready;

endmodule

// 正确的增益计算模块 - 使用结合公式
module gain_calculator_combined (
    input clk,
    input rst_n,
    input valid,
    input [31:0] avg_r, avg_g, avg_b,
    input [31:0] max_r, max_g, max_b,
    input [31:0] K_ave, K_max,
    input [31:0] alpha,  // α参数，Q16.16格式
    output reg [31:0] gain_r, gain_g, gain_b,
    output reg valid_out
);

// 状态机
reg [3:0] state;
parameter IDLE = 0, 
          CALC_NUM_R = 1, CALC_DEN_R = 2, CALC_GAIN_R = 3,
          CALC_NUM_G = 4, CALC_DEN_G = 5, CALC_GAIN_G = 6,
          CALC_NUM_B = 7, CALC_DEN_B = 8, CALC_GAIN_B = 9,
          DONE = 10;

// 中间计算结果
reg [31:0] numerator_r, numerator_g, numerator_b;
reg [31:0] denominator_r, denominator_g, denominator_b;

// 除法器信号
wire div_done_num_r, div_done_den_r, div_done_gain_r;
wire div_done_num_g, div_done_den_g, div_done_gain_g;
wire div_done_num_b, div_done_den_b, div_done_gain_b;
wire [79:0] div_out_num_r, div_out_den_r, div_out_gain_r;
wire [79:0] div_out_num_g, div_out_den_g, div_out_gain_g;
wire [79:0] div_out_num_b, div_out_den_b, div_out_gain_b;
reg div_valid_num_r, div_valid_den_r, div_valid_gain_r;
reg div_valid_num_g, div_valid_den_g, div_valid_gain_g;
reg div_valid_num_b, div_valid_den_b, div_valid_gain_b;

// 计算分子: α*K_ave + (1-α)*K_max
wire [31:0] one_minus_alpha;
wire [31:0] alpha_k_ave, one_minus_alpha_k_max;
wire [31:0] numerator_target;

assign one_minus_alpha = 32'h10000 - alpha; // 1-α in Q16.16

// 分子计算: α*K_ave + (1-α)*K_max
assign alpha_k_ave = (alpha * K_ave) >> 16;
assign one_minus_alpha_k_max = (one_minus_alpha * K_max) >> 16;
assign numerator_target = alpha_k_ave + one_minus_alpha_k_max;

// 红色通道分母: α*avg_r + (1-α)*max_r
wire [31:0] den_r_target, den_g_target, den_b_target;
assign den_r_target = ((alpha * avg_r) >> 16) + ((one_minus_alpha * max_r) >> 16);
assign den_g_target = ((alpha * avg_g) >> 16) + ((one_minus_alpha * max_g) >> 16);
assign den_b_target = ((alpha * avg_b) >> 16) + ((one_minus_alpha * max_b) >> 16);

// 红色通道增益计算除法器
div_gen_awb div_gain_r (
    .aclk(clk),
    .s_axis_divisor_tvalid(div_valid_gain_r),
    .s_axis_divisor_tdata(denominator_r),
    .s_axis_dividend_tvalid(div_valid_gain_r),
    .s_axis_dividend_tdata(numerator_r),
    .m_axis_dout_tvalid(div_done_gain_r),
    .m_axis_dout_tdata(div_out_gain_r)
);

// 绿色通道增益计算除法器
div_gen_awb div_gain_g (
    .aclk(clk),
    .s_axis_divisor_tvalid(div_valid_gain_g),
    .s_axis_divisor_tdata(denominator_g),
    .s_axis_dividend_tvalid(div_valid_gain_g),
    .s_axis_dividend_tdata(numerator_g),
    .m_axis_dout_tvalid(div_done_gain_g),
    .m_axis_dout_tdata(div_out_gain_g)
);

// 蓝色通道增益计算除法器
div_gen_awb div_gain_b (
    .aclk(clk),
    .s_axis_divisor_tvalid(div_valid_gain_b),
    .s_axis_divisor_tdata(denominator_b),
    .s_axis_dividend_tvalid(div_valid_gain_b),
    .s_axis_dividend_tdata(numerator_b),
    .m_axis_dout_tvalid(div_done_gain_b),
    .m_axis_dout_tdata(div_out_gain_b)
);

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        state <= IDLE;
        gain_r <= 32'h10000;
        gain_g <= 32'h10000;
        gain_b <= 32'h10000;
        valid_out <= 0;
        numerator_r <= 0; numerator_g <= 0; numerator_b <= 0;
        denominator_r <= 0; denominator_g <= 0; denominator_b <= 0;
        {div_valid_num_r, div_valid_den_r, div_valid_gain_r} <= 0;
        {div_valid_num_g, div_valid_den_g, div_valid_gain_g} <= 0;
        {div_valid_num_b, div_valid_den_b, div_valid_gain_b} <= 0;
    end else begin
        case (state)
            IDLE: begin
                if (valid) begin
                    state <= CALC_NUM_R;
                    // 设置红色通道的分子分母
                    numerator_r <= numerator_target;
                    denominator_r <= den_r_target;
                    div_valid_gain_r <= 1;
                end
                valid_out <= 0;
            end
            
            CALC_NUM_R: begin
                div_valid_gain_r <= 0;
                if (div_done_gain_r) begin
                    gain_r <= div_out_gain_r[47:16];
                    state <= CALC_NUM_G;
                    numerator_g <= numerator_target;
                    denominator_g <= den_g_target;
                    div_valid_gain_g <= 1;
                end
            end
            
            CALC_NUM_G: begin
                div_valid_gain_g <= 0;
                if (div_done_gain_g) begin
                    gain_g <= div_out_gain_g[47:16];
                    state <= CALC_NUM_B;
                    numerator_b <= numerator_target;
                    denominator_b <= den_b_target;
                    div_valid_gain_b <= 1;
                end
            end
            
            CALC_NUM_B: begin
                div_valid_gain_b <= 0;
                if (div_done_gain_b) begin
                    gain_b <= div_out_gain_b[47:16];
                    state <= DONE;
                end
            end
            
            DONE: begin
                valid_out <= 1;
                state <= IDLE;
            end
        endcase
    end
end

endmodule