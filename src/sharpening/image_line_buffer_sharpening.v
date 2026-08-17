`timescale 1ns / 1ps

module image_line_buffer_sharpening#(
    parameter IMG_HEIGHT = 1080,
    parameter IMG_WIDTH  = 1920
)
(
    input                 I_clk     ,
    input                 I_rst_n   ,
    
    input                 I_tuser   ,
    input                 I_tlast   ,
    input                 I_tvalid  ,
    input   [23:0]        I_tdata   ,
    
    output                O_tlast   ,
    output                O_tuser   ,
    output                O_tvalid  ,

    output     [24*3-1:0] last_line_data,
    output     [24*3-1:0] cur_line_data ,
    output     [24*3-1:0] next_line_data
);

    wire [0:0]  valid [2:0];
    wire [23:0] data  [2:0];

    reg [13:0]  h_cnt;
    reg [13:0]  v_cnt;

    reg         tlast_d0,tlast_d1,tlast_d2;     // tlast信号延迟寄存器
    reg         tuser_d0,tuser_d1,tuser_d2;     // 帧起始信号延迟寄存器

    assign valid[0] = I_tvalid;
    assign data[0]  = I_tdata;
    parameter IMG_WIDTH_1x = IMG_WIDTH;

    reg             valid_d0,valid_d1,valid_d2;     // 有效信号延迟寄存器
    reg  [23:0]     data_d0_d,data_d0;              // 数据延迟寄存器
    reg  [23:0]     data_d1;
    
    wire [23:0]     data_d2;

    reg [24*1-1:0]  last_line_buffer[2:0];
    reg [24*1-1:0]  cur_line_buffer [2:0];
    reg [24*1-1:0]  next_line_buffer[2:0];

    ///边界处理及三行缓存
    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n) begin
            {last_line_buffer[0],last_line_buffer[1],last_line_buffer[2]} <= 'b0;
            {cur_line_buffer[0],cur_line_buffer[1],cur_line_buffer[2]}    <= 'b0;
            {next_line_buffer[0],next_line_buffer[1],next_line_buffer[2]} <= 'b0;
        end else if(valid_d1) begin
            if(v_cnt == 0) begin
                if(h_cnt == 0)begin
                    {last_line_buffer[0],last_line_buffer[1],last_line_buffer[2]} <={{24{1'b0}}, data_d0, data_d0} ;
                    {cur_line_buffer[0],cur_line_buffer[1],cur_line_buffer[2]}    <={{24{1'b0}}, data_d0, data_d0} ;
                    {next_line_buffer[0],next_line_buffer[1],next_line_buffer[2]} <={{24{1'b0}}, data_d0, data_d0} ;
                end
                else if(h_cnt == (IMG_WIDTH_1x - 1))begin
                    {last_line_buffer[0],last_line_buffer[1],last_line_buffer[2]} <={next_line_buffer[1],next_line_buffer[2],next_line_buffer[2]};
                    {cur_line_buffer[0] ,cur_line_buffer[1] ,cur_line_buffer[2] } <={next_line_buffer[1],next_line_buffer[2],next_line_buffer[2]};
                    {next_line_buffer[0],next_line_buffer[1],next_line_buffer[2]} <={next_line_buffer[1],next_line_buffer[2],next_line_buffer[2]};
                end
                else begin
                    {last_line_buffer[0],last_line_buffer[1],last_line_buffer[2]} <={next_line_buffer[1],next_line_buffer[2],data_d0};
                    {cur_line_buffer[0],cur_line_buffer[1],cur_line_buffer[2]}    <={next_line_buffer[1],next_line_buffer[2],data_d0};
                    {next_line_buffer[0],next_line_buffer[1],next_line_buffer[2]} <={next_line_buffer[1],next_line_buffer[2],data_d0};
                end
            end else if(v_cnt == 1) begin
                if(h_cnt == 0)begin
                    {last_line_buffer[0],last_line_buffer[1],last_line_buffer[2]} <={{24{1'b0}},data_d1, data_d1};
                    {cur_line_buffer[0],cur_line_buffer[1],cur_line_buffer[2]}    <={{24{1'b0}},data_d1, data_d1};
                    {next_line_buffer[0],next_line_buffer[1],next_line_buffer[2]} <={{24{1'b0}},data_d0, data_d0};
                end
                else if(h_cnt == (IMG_WIDTH_1x - 1))begin
                    {last_line_buffer[0],last_line_buffer[1],last_line_buffer[2]} <={cur_line_buffer [1],cur_line_buffer[2],cur_line_buffer[2]};
                    {cur_line_buffer[0],cur_line_buffer[1],cur_line_buffer[2]}    <={cur_line_buffer [1] ,cur_line_buffer[2],cur_line_buffer[2]};
                    {next_line_buffer[0],next_line_buffer[1],next_line_buffer[2]} <={next_line_buffer[1],next_line_buffer[2],next_line_buffer[2]};
                end
                else begin
                    {last_line_buffer[0],last_line_buffer[1],last_line_buffer[2]} <={cur_line_buffer [1],cur_line_buffer [2],data_d1};
                    {cur_line_buffer[0],cur_line_buffer[1],cur_line_buffer[2]}    <={cur_line_buffer [1],cur_line_buffer [2],data_d1};
                    {next_line_buffer[0],next_line_buffer[1],next_line_buffer[2]} <={next_line_buffer[1],next_line_buffer[2],data_d0};
                end 
            end else begin
                if(h_cnt == 0)begin
                    {last_line_buffer[0],last_line_buffer[1],last_line_buffer[2]} <= {{24{1'b0}}, data_d2, data_d2};
                    {cur_line_buffer[0],cur_line_buffer[1],cur_line_buffer[2]}    <= {{24{1'b0}}, data_d1, data_d1};
                    {next_line_buffer[0],next_line_buffer[1],next_line_buffer[2]} <= {{24{1'b0}}, data_d0, data_d0};
                end
                else if(h_cnt == (IMG_WIDTH_1x - 1))begin
                    {last_line_buffer[0],last_line_buffer[1],last_line_buffer[2]} <= {last_line_buffer[1],last_line_buffer[2],last_line_buffer[2]};
                    {cur_line_buffer[0],cur_line_buffer[1],cur_line_buffer[2]}    <= {cur_line_buffer[1] ,cur_line_buffer[2] ,cur_line_buffer[2]};
                    {next_line_buffer[0],next_line_buffer[1],next_line_buffer[2]} <= {next_line_buffer[1],next_line_buffer[2],next_line_buffer[2]};
                end
                else begin
                    {last_line_buffer[0],last_line_buffer[1],last_line_buffer[2]} <={last_line_buffer[1],last_line_buffer[2],data_d2};
                    {cur_line_buffer[0],cur_line_buffer[1],cur_line_buffer[2]}    <={cur_line_buffer[1] ,cur_line_buffer[2] ,data_d1};
                    {next_line_buffer[0],next_line_buffer[1],next_line_buffer[2]} <={next_line_buffer[1],next_line_buffer[2],data_d0};
                end
            end
        end 
        else begin
            {last_line_buffer[0],last_line_buffer[1],last_line_buffer[2]} <= 'd0;
            {cur_line_buffer[0],cur_line_buffer[1],cur_line_buffer[2]}    <= 'd0;
            {next_line_buffer[0],next_line_buffer[1],next_line_buffer[2]} <= 'd0;
        end
    end 

    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n || I_tuser) begin
            h_cnt <= 0;
            v_cnt <= 0;
        end else begin
            h_cnt    <= valid_d1 ? ((h_cnt == IMG_WIDTH_1x - 1) ? 0 : h_cnt + 1) : h_cnt;
            v_cnt    <= valid_d1 &&(h_cnt == IMG_WIDTH_1x - 1) ? ((v_cnt == IMG_HEIGHT - 1) ? 0 : v_cnt + 1) : v_cnt;
        end
    end
    
    //获取3个3x1窗口需要的关键寄存器
    assign    last_line_data  = {last_line_buffer[0],last_line_buffer[1],last_line_buffer[2]};
    assign    cur_line_data   = {cur_line_buffer[0],cur_line_buffer[1],cur_line_buffer[2]};
    assign    next_line_data  = {next_line_buffer[0],next_line_buffer[1],next_line_buffer[2]};

    // 通过级联的方式使用两个line_buffer_defog实例来实现3x1窗口数据缓存
    genvar i;
    generate
        for(i=1; i<3; i=i+1)
        begin: two_line_buffer  // 模块例化为two_line_buffer
            line_buffer_sharpening #(
                .IMG_HEIGHT (IMG_HEIGHT),
                .IMG_WIDTH  (IMG_WIDTH )
            ) line_buffer_sharpening_r (
                .I_clk     ( I_clk      ),    // 时钟信号
                .I_rst_n   ( I_rst_n    ),    // 复位信号，低电平有效
                .I_tuser   ( (i==1)?(I_tuser & valid[0]):(data[i-1][23] & valid[i-1])), // 控制帧起始信号
                .I_valid   ( valid[i-1] ),    // 输入有效信号
                .I_data    ( data[i-1]  ),    // 输入数据
                .O_valid   ( valid[i]   ),    // 输出有效信号
                .O_data    ( data[i]    )     // 输出数据
            );           
        end        
    endgenerate

    // 数据BRAM中每个像素数据都需要延迟一个时钟，因此需要将这些数据进行延迟处理，data[0]延迟2个时钟，data[1]延迟1个时钟
    always @(posedge I_clk or negedge I_rst_n) begin
        if (!I_rst_n) begin
            data_d0_d <= 0;
            data_d0   <= 0;
            data_d1   <= 0;
            valid_d0  <= 0;
            valid_d1  <= 0;
        end
        else begin
            valid_d0  <= valid[0];
            valid_d1  <= valid_d0;
            data_d0_d <= data[0];
            data_d0   <= data_d0_d;
            data_d1   <= data[1];
        end
    end
    assign data_d2 = data[2];

    // 对tuser和tlast信号进行同步处理，保证时钟域数据和控制信号已经同步
    always @(posedge I_clk or negedge I_rst_n) begin
        if (!I_rst_n) begin
            tlast_d0 <= 0;
            tlast_d1 <= 0;
            tlast_d2 <= 0;
            tuser_d0 <= 0;
            tuser_d1 <= 0;
            tuser_d2 <= 0;
            valid_d2 <= 0;
        end
        else begin
            tlast_d0 <= I_tlast;
            tlast_d1 <= tlast_d0;
            tlast_d2 <= tlast_d1;
            tuser_d0 <= I_tuser;
            tuser_d1 <= tuser_d0;
            tuser_d2 <= tuser_d1;
            valid_d2 <= valid_d1;
        end
    end

    // 输出同步后的控制信号
    assign O_tuser  = tuser_d2;
    assign O_tlast  = tlast_d2;
    assign O_tvalid = valid_d2;

endmodule