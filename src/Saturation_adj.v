`timescale 1ns / 1ps

module Saturation_adj/*#(
parameter [8:0]  ADJUST_VAL = 128 // ���Ͷȵ��ڲ�����9λ��Ĭ��ֵΪ128
) */
(
    input                   I_clk  ,    // ����ʱ���ź�
    input                   I_rst_n,    // ���븴λ�źţ��͵�ƽ��Ч
    input  [8:0]           ADJUST_VAL, // ���Ͷȵ��ڲ�����9λ
    input                   I_tlast  ,  // �н����ź�
    input                   I_tuser  ,  // ֡��ʼ�ź�
    input [23:0]            I_tdata  ,  // �������ݣ��ܹ�����4�����ص�RGBֵ��ÿ������24λ��4*24=96λ
    input                   I_tvalid ,  // ����������Ч�ź�
    output                  I_tready ,  // ��������׼�����ź�

    output                  O_tlast  ,  // ����н����ź�
    output                  O_tuser  ,  // ���֡��ʼ�ź�
    output [23:0]           O_tdata  ,  // �������
    output                  O_tvalid ,  // ���������Ч�ź�
    input                   O_tready   // �������׼�����ź�
);

/*****************************************************************
                        �������96λ�����з�Ϊ4��24λ�����أ��Ա��������                                        
*****************************************************************/
    wire [23:0] I_tdata_r1 = I_tdata[23:0] ;    // ��1����������
 

    // ����RGB888��ʽ�����飬�洢ÿ�����ص�R��G��B����
    wire [7:0]  rgb888_r[3:0];
    wire [7:0]  rgb888_g[3:0];
    wire [7:0]  rgb888_b[3:0];

    // ��ÿ����������ȡR��G��B������ע��λ����λ��
    assign   rgb888_r[0] = I_tdata_r1[16+:8];   // ��1�����ص�R����
    assign   rgb888_g[0] = I_tdata_r1[8+:8] ;   // ��1�����ص�G����
    assign   rgb888_b[0] = I_tdata_r1[0+:8] ;   // ��1�����ص�B����


/*****************************************************************
                        �ź���������                                         
*****************************************************************/
    // �������ֵ���飬ÿ������һ������ֵ
    wire [8:0]   adjust_val[3:0];

    // ������ADJUST_VAL��ֵ��ÿ�����صĵ���ֵ
    assign adjust_val[0] = ADJUST_VAL;
    assign adjust_val[1] = ADJUST_VAL;
    assign adjust_val[2] = ADJUST_VAL;
    assign adjust_val[3] = ADJUST_VAL;
    
    // ��������ͬ���ļĴ������ӳ�����Ŀ����ź�
    reg  [3:0]   I_tlast_r ;
    reg  [3:0]   I_tuser_r ;
    reg  [3:0]   I_tvalid_r;

    // �������ڼ�������Y���м����
    reg  [16:0]  Y_R_m[3:0];
    reg  [17:0]  Y_G_m[3:0];
    reg  [14:0]  Y_B_m[3:0];

    // �������ڴ洢��һ����ˮ�ߵ�RGBֵ
    reg  [7:0]   rgb888_r_r0[3:0];
    reg  [7:0]   rgb888_g_r0[3:0];
    reg  [7:0]   rgb888_b_r0[3:0];
    reg  [8:0]   RGB_C[3:0];
    
    // ����Y�ļ�����
    wire [17:0]  Y_w[3:0];
    reg  [7:0]   Y[3:0];

    // �������ڴ洢�ڶ�����ˮ�ߵ�RGBֵ
    reg  [7:0]   rgb888_r_r1[3:0];
    reg  [7:0]   rgb888_g_r1[3:0];
    reg  [7:0]   rgb888_b_r1[3:0];

    // ����Y_C�ķ���λ�;���ֵ�������жϵ���ֵ������
    reg          Y_C_sign[3:0];
    reg  [7:0]   Y_C_abs[3:0];

    // �������ڴ洢��������ˮ�ߵ��м���
    reg  [16:0]   Y_m[3:0];

    reg  [16:0]   rgb888_r_r2[3:0];
    reg  [16:0]   rgb888_g_r2[3:0];
    reg  [16:0]   rgb888_b_r2[3:0];

    // ����Y_m_s�����ڷ�����չ�ı���
    wire [18:0] Y_m_s[3:0];
    wire [18:0] Y_R_m_s[3:0];
    wire [18:0] Y_G_m_s[3:0];
    wire [18:0] Y_B_m_s[3:0];

    // ���������µ�RGBֵ
    reg  [7:0]  R_new[3:0];
    reg  [7:0]  G_new[3:0];
    reg  [7:0]  B_new[3:0];
    

    // �����������ȼ���ĳ���ϵ��
    parameter C0 = 9'd306;  // 0.299*1024������R����
    parameter C1 = 10'd601; // 0.587*1024������G����
    parameter C2 = 7'd117;  // 0.114*1024������B����

/*****************************************************************
                    ���㲿�֣�ʵ�ֱ��Ͷȵ���                                         
*****************************************************************/

    genvar i;
    generate
        for(i = 0; i < 1; i = i + 1)
        begin: computing
        // ��һ����ˮ�ߣ�����Y�ĸ����ֲ�����RGBֵ
        // Y=0.299*R+0.587*G+0.114*B
        always @(posedge I_clk or negedge I_rst_n) begin
            if(!I_rst_n) begin
                {Y_R_m[i], Y_G_m[i], Y_B_m[i]} <= 0;
                {rgb888_r_r0[i], rgb888_g_r0[i], rgb888_b_r0[i]} <= 0;
                RGB_C[i] <= 0;
            end 
            else if(I_tvalid)begin
                Y_R_m[i] <= rgb888_r[i]*C0; // R��������ϵ��C0
                Y_G_m[i] <= rgb888_g[i]*C1; // G��������ϵ��C1
                Y_B_m[i] <= rgb888_b[i]*C2; // B��������ϵ��C2
                {rgb888_r_r0[i], rgb888_g_r0[i], rgb888_b_r0[i]} <= {rgb888_r[i], rgb888_g[i], rgb888_b[i]};
                RGB_C[i] <= 255 + adjust_val[i]; // ����RGB_C�����ں�������
            end
        end
        // ��Y_R_m��Y_G_m��Y_B_m��ӣ��õ�Y_w
        assign Y_w[i] = Y_R_m[i] + Y_G_m[i] + Y_B_m[i];
    
        // �ڶ�����ˮ�ߣ���Y���н�ȡ����ͬ��RGBֵ�͵���ֵ�ķ��������ֵ
        always @(posedge I_clk or negedge I_rst_n) begin
            if(!I_rst_n) begin
                Y[i] <= 0;
                {rgb888_r_r1[i], rgb888_g_r1[i], rgb888_b_r1[i]} <= 0;
                {Y_C_sign[i], Y_C_abs[i]} <= 0;
            end 
            else if(I_tvalid_r[0])begin
                Y[i] <= Y_w[i][17:10]; // ��ȡY_w�ĸ�λ���õ�Y
                {rgb888_r_r1[i], rgb888_g_r1[i], rgb888_b_r1[i]} <= {rgb888_r_r0[i], rgb888_g_r0[i], rgb888_b_r0[i]};
                Y_C_sign[i] <= adjust_val[i][8]; // �жϵ���ֵ�ķ���λ�����λΪ����
                Y_C_abs[i] <= adjust_val[i][8] ? (~adjust_val[i][7:0] + 1) : adjust_val[i];// ���Ϊ������ȡ����+1������ֱ��ȡֵ
            end
        end   
    
        // ��������ˮ�ߣ�����Y_m��RGB���м�ֵ
        always @(posedge I_clk or negedge I_rst_n) begin
            if(!I_rst_n) begin
                Y_m[i] <= 0;
                {rgb888_r_r2[i], rgb888_g_r2[i], rgb888_b_r2[i]} <= 0;
            end 
            else if(I_tvalid_r[1])begin
                Y_m[i] <= Y[i]*Y_C_abs[i]; // Y���Ե���ֵ�ľ���ֵ
                rgb888_r_r2[i] <= rgb888_r_r1[i]*RGB_C[i]; // R��������RGB_C
                rgb888_g_r2[i] <= rgb888_g_r1[i]*RGB_C[i]; // G��������RGB_C
                rgb888_b_r2[i] <= rgb888_b_r1[i]*RGB_C[i]; // B��������RGB_C
            end
        end
        
        // ���ݵ���ֵ�ķ���λ����Y_mȡ���򱣳ֲ���
        assign Y_m_s[i] = (~Y_C_sign[i]) ? (~{2'b0, Y_m[i]} + 1) : {2'b0, Y_m[i]};
    
        // �����µ�RGB����
        assign Y_R_m_s[i] = Y_m_s[i] + rgb888_r_r2[i];
        assign Y_G_m_s[i] = Y_m_s[i] + rgb888_g_r2[i];
        assign Y_B_m_s[i] = Y_m_s[i] + rgb888_b_r2[i];
    
        // ���ļ���ˮ�ߣ��Լ��������б��ʹ�������ֹ��������õ����յ�RGBֵ
        always @(posedge I_clk or negedge I_rst_n) begin
            if(!I_rst_n) begin
                {R_new[i], G_new[i], B_new[i]} <= 0;
            end 
            else if(I_tvalid_r[2])begin
                // �жϽ���Ƿ�Ϊ��������������вü�
                R_new[i] <= Y_R_m_s[i][18] ? 0 : Y_R_m_s[i][17:16] > 0 ? 255 : Y_R_m_s[i][15:8];
                G_new[i] <= Y_G_m_s[i][18] ? 0 : Y_G_m_s[i][17:16] > 0 ? 255 : Y_G_m_s[i][15:8];
                B_new[i] <= Y_B_m_s[i][18] ? 0 : Y_B_m_s[i][17:16] > 0 ? 255 : Y_B_m_s[i][15:8];
            end
        end       
        end
    endgenerate
    
/*****************************************************************
                    ͬ������Ŀ����źţ�ʹ���ݺͿ����źŶ���                                         
*****************************************************************/

    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n) 
            {I_tlast_r,I_tuser_r,I_tvalid_r} <= 0;
        else begin
            I_tlast_r <= {I_tlast_r[2:0],I_tlast};    // ͬ��I_tlast�ź�
            I_tuser_r <= {I_tuser_r[2:0],I_tuser};    // ͬ��I_tuser�ź�
            I_tvalid_r <= {I_tvalid_r[2:0],I_tvalid}; // ͬ��I_tvalid�ź�
        end
    end

    // ���ͬ���Ŀ����ź�
    assign  O_tlast  = I_tlast_r[3];   
    assign  O_tuser  = I_tuser_r[3];   
    assign  O_tvalid = I_tvalid_r[3];

    // ���µ�RGBֵ��ϳ��������
    assign  O_tdata = {R_new[0],G_new[0],B_new[0]};
    // �����Ҫ��RGB888ת��ΪRGB565������ʹ�����´������ת��
    // assign O_st_data = {R_new[7-:5],G_new[7-:6],B_new[7-:5]};
    // ��������ź�ֱ��������������ź�
    assign  I_tready = O_tready;

endmodule
