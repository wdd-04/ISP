module AEC #(
    parameter [6:0]  FRAME_SAMPLING = 6'd20      // ����֡�������ڼ���ƽ�����ȵ�֡��
)
(
    input                   I_clk  ,             // ����ʱ���ź�
    input                   I_rst_n,             // ���븴λ�źţ��͵�ƽ��Ч

    input                   I_tlast  ,           // �����н����ź�
    input                   I_tuser  ,           // ����֡��ʼ�ź�
    input  [23:0]           I_tdata  ,           // �����������ݣ�һ��4�����أ�ÿ������24λRGB��
    input                   I_tvalid ,           // ����������Ч�ź�
    output                  I_tready ,           // ��������׼�����ź�

    output                  O_tlast  ,           // ����н����ź�
    output                  O_tuser  ,           // ���֡��ʼ�ź�
    output [23:0]           O_tdata  ,           // ����������ݣ�����������ݣ�
    output                  O_tvalid ,           // ���������Ч�ź�
    input                   O_tready             // �������׼�����ź�
);
/*****************************************************************
                        24λ����ת��ΪRGB888��ʽ                                        
*****************************************************************/

// �������96λ���ݲ��Ϊ4��24λ��������
wire [23:0] I_tdata_r1 = I_tdata[23:0] ;


// ����RGB888��ʽ�����飬�洢ÿ�����ص�RGBֵ
wire [7:0]  rgb888_r[3:0];
wire [7:0]  rgb888_g[3:0];
wire [7:0]  rgb888_b[3:0];

// ��ȡÿ�����صĺ졢�̡���������ɫ����
assign   rgb888_r[0] = I_tdata_r1[16+:8];   // ��1�����صĺ�ɫ����
assign   rgb888_g[0] = I_tdata_r1[8+:8] ;   // ��1�����ص���ɫ����
assign   rgb888_b[0] = I_tdata_r1[0+:8] ;   // ��1�����ص���ɫ����



/*****************************************************************
                        �ź�����������������                                          
*****************************************************************/
        
reg    [8:0]            I_tlast_r    ;     // �н����źżĴ���������ͬ���ӳ�
reg    [8:0]            I_tuser_r    ;     // ֡��ʼ�źżĴ���������ͬ���ӳ�
reg    [8:0]            I_tvalid_r   ;     // ������Ч�źżĴ���������ͬ���ӳ�
        
localparam      N = 1;                      // ����������һ�δ���4�����أ�����0~3��
reg   [17:0] 	Y_red[N:0]  ,U_red[N:0]  ,V_red[N:0]  ;          // ��ɫ������Ӧ��YUVֵ
reg   [17:0]	Y_green[N:0],U_green[N:0],V_green[N:0];          // ��ɫ������Ӧ��YUVֵ
reg   [17:0]	Y_blue[N:0] ,U_blue[N:0] ,V_blue[N:0] ;          // ��ɫ������Ӧ��YUVֵ

reg		[17:0]	Y_r0[N:0];       // ��ʱ�洢�����Yֵ
reg		[17:0]	U_r0[N:0];       // ��ʱ�洢�����Uֵ
reg		[17:0]	V_r0[N:0];       // ��ʱ�洢�����Vֵ

reg		[7:0]	Y[N:0];          // �洢���յ�Y����
reg	    [9:0]	Y_d0[N:0];       // �������Yֵ�����ܳ���8λ����Ҫ�ض�
reg	    [7:0]	Y_d1[N:0];       // �ضϺ��Yֵ
reg		[7:0]	U[N:0];          // �洢���յ�U����
reg		[7:0]	V[N:0];          // �洢���յ�V����

reg [17:0] Y_m[N:0];          // Y��������ϵ�����ֵ������YUVתRGB
reg [18:0] R_V_m[N:0];        // V��������ϵ�����ֵ�����ڼ���R
reg [16:0] G_U_m[N:0];        // U��������ϵ�����ֵ�����ڼ���G
reg [17:0] G_V_m[N:0];        // V��������ϵ�����ֵ�����ڼ���G
reg [18:0] B_U_m[N:0];        // U��������ϵ�����ֵ�����ڼ���B

reg [19:0] R_s[N:0];          // ����õ���Rֵ
reg [19:0] G_s[N:0];          // ����õ���Gֵ
reg [19:0] B_s[N:0];          // ����õ���Bֵ

reg [7:0] R[N:0];             // ���յ�R����
reg [7:0] G[N:0];             // ���յ�G����
reg [7:0] B[N:0];             // ���յ�B����

reg [31:0]  pixel_cnt[N:0];   // ���ؼ����������ڼ���ƽ������
reg [39:0]  Y_count[N:0];     // �ۼƵ�Yֵ�����ڼ���ƽ������

reg [31:0]  pixel_cnt_d1[N:0]; // �м�֡�����ؼ�����
reg [39:0]  Y_count_d1[N:0];   // �м�֡��Yֵ�ۼ�

wire [71:0] dout[N:0];         // ������������
wire [7:0]  Y_avg[N:0];        // ����õ���ƽ������

reg [6:0] v_cnt;               // ֡������
parameter d0 = 11'd1436;       // 1.402 * 1024������YUV��RGB��ת��
parameter d1 = 9'd352;         // 0.344 * 1024������YUV��RGB��ת��
parameter d2 = 10'd731;        // 0.714 * 1024������YUV��RGB��ת��
parameter d3 = 11'd1814;       // 1.772 * 1024������YUV��RGB��ת��
parameter R_BASE = 18'd183763; // 1.402 * 128 * 1024������YUV��RGB��ת����׼
parameter G_BASE = 18'd138674; // 1.058 * 128 * 1024������YUV��RGB��ת����׼
parameter B_BASE = 18'd232260; // 1.772 * 128 * 1024������YUV��RGB��ת����׼

parameter C0 = 9'd306;         // 0.299 * 1024������RGB��YUV��ת��
parameter C1 = 10'd601;        // 0.587 * 1024������RGB��YUV��ת��
parameter C2 = 7'd117;         // 0.114 * 1024������RGB��YUV��ת��
parameter C3 = 8'd173;         // 0.169 * 1024������RGB��YUV��ת��
parameter C4 = 9'd339;         // 0.331 * 1024������RGB��YUV��ת��
parameter C5 = 10'd512;        // 0.5 * 1024������RGB��YUV��ת��
parameter C6 = 10'd512;        // 0.5 * 1024������RGB��YUV��ת��
parameter C7 = 9'd429;         // 0.419 * 1024������RGB��YUV��ת��
parameter C8 = 7'd83;          // 0.081 * 1024������RGB��YUV��ת��
parameter BASE = 128*1024;     // ��׼ֵ������YUV��ƫ�Ƶ���

/*****************************************************************
                            RGBתYUV                                          
*****************************************************************/
genvar i;
generate for (i = 0;i<1 ;i=i+1 ) begin   // ��4�����طֱ���д���

    // ��һ��������RGB��������Ӧ��YUVֵ
    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n) begin
            Y_red  [i] <= 0;
            Y_green[i] <= 0;
            Y_blue [i] <= 0;
            U_red  [i] <= 0;
            U_green[i] <= 0;
            U_blue [i] <= 0;
            V_red  [i] <= 0;
            V_green[i] <= 0;
            V_blue [i] <= 0;
        end
        else if(I_tvalid)begin
            Y_red  [i] <= rgb888_r[i] * C0;    // ��ɫ������Y�Ĺ���
            Y_green[i] <= rgb888_g[i] * C1;    // ��ɫ������Y�Ĺ���
            Y_blue [i] <= rgb888_b[i] * C2;    // ��ɫ������Y�Ĺ���

            U_red  [i] <= rgb888_r[i] * C3;    // ��ɫ������U�Ĺ���
            U_green[i] <= rgb888_g[i] * C4;    // ��ɫ������U�Ĺ���
            U_blue [i] <= rgb888_b[i] * C5;    // ��ɫ������U�Ĺ���
            
            V_red  [i] <= rgb888_r[i] * C6;    // ��ɫ������V�Ĺ���
            V_green[i] <= rgb888_g[i] * C7;    // ��ɫ������V�Ĺ���
            V_blue [i] <= rgb888_b[i] * C8;    // ��ɫ������V�Ĺ���
        end
    end

    // �ڶ������ۼӼ���õ�YUV����ʱֵ
    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n) begin
            Y_r0[i]   <= 18'd0 ;
            U_r0[i]   <= 18'd0 ;
            V_r0[i]   <= 18'd0 ;
        end 
        else if(I_tvalid_r[0])begin
            Y_r0[i] <= Y_red[i]  + Y_green[i] + Y_blue[i] ;                   // ����Yֵ
            U_r0[i] <= U_blue[i] - U_red[i]   - U_green[i] + BASE;           // ����Uֵ��������ƫ����
            V_r0[i] <= V_red[i]  - V_green[i] - V_blue[i]  + BASE;           // ����Vֵ��������ƫ����
        end
    end

    // ���������ضϵõ����յ�8λYUVֵ
    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n) begin
            Y[i] <= 0;
            U[i] <= 0;
            V[i] <= 0;
        end
        else if(I_tvalid_r[1])begin
            Y[i] <= Y_r0[i][17:10];       // ȡ��λ���õ�8λ��Yֵ
            U[i] <= U_r0[i][17:10];       // ȡ��λ���õ�8λ��Uֵ
            V[i] <= V_r0[i][17:10];       // ȡ��λ���õ�8λ��Vֵ
        end
    end

/*****************************************************************
                        ���ȼ������ع����                                          
*****************************************************************/

    // ���Ĳ�������ƽ�����ȣ��������ع����
    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n)begin
            pixel_cnt[i] <= 0;
            Y_count  [i] <= 0;
        end
        else if (v_cnt == FRAME_SAMPLING)begin
            // ��֡�������ﵽ�趨ֵʱ�������ۼƵ���������������ֵ
            pixel_cnt[i] <= pixel_cnt_d1[i];
            Y_count  [i] <= Y_count_d1  [i];
        end
        else if(I_tvalid_r[2])begin
            // �ۼ���������������ֵ
            pixel_cnt[i] <= pixel_cnt[i] + 1;
            Y_count  [i] <= Y_count[i] + Y[i];
        end
    end

    // ���岽����֡�������ﵽһ��ʱ�������м���ۼ�ֵ
    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n)begin
            pixel_cnt_d1[i] <= 0;
            Y_count_d1  [i] <= 0;
        end
        else if(v_cnt == (FRAME_SAMPLING>>1))begin
            pixel_cnt_d1[i] <= 0;
            Y_count_d1  [i] <= 0;
        end
        else if(I_tvalid_r[2])begin
            pixel_cnt_d1[i] <= pixel_cnt_d1[i] + 1;
            Y_count_d1  [i] <= Y_count_d1[i] + Y[i];
        end
    end

    // ������������IP�ˣ����г������㣬����ƽ������
    divider_aec divider_aec_inst (
      .clk(I_clk),               	// ����ʱ��
	  .reset(!I_rst_n),
      //.start(I_tvalid_r[3]),    	// ������Ч�ź�
      .denom(pixel_cnt[i]), 	// ����������������
      .numer(Y_count[i]),    	// �������������ۼ�ֵ��
      .quotient(dout[i])            // ������ݣ��̼�������
    );

    // ���߲����ӳ��������������ȡƽ������ֵ
    assign Y_avg[i] = dout[i][39:32];   // ƽ������

    // �ڰ˲�������ƽ�����ȵ�����ǰ���ص�����
// 优化的梯度设置，高光减少更多，低光增加更少，实现更平滑的过渡
always @(posedge I_clk or negedge I_rst_n) begin
    if(!I_rst_n)begin
        Y_d0[i] <= 0;
    end
    else if(I_tvalid_r[4])begin
        if(Y[i] > 240)begin
            Y_d0[i] <= Y[i] - 70;       // 高光区域减少更多
        end
        else if(Y[i] > 235)begin
            Y_d0[i] <= Y[i] - 65;
        end
        else if(Y[i] > 230)begin
            Y_d0[i] <= Y[i] - 60;
        end
        else if(Y[i] > 225)begin
            Y_d0[i] <= Y[i] - 55;
        end
        else if(Y[i] > 220)begin
            Y_d0[i] <= Y[i] - 50;
        end
        else if(Y[i] > 215)begin
            Y_d0[i] <= Y[i] - 45;
        end
        else if(Y[i] > 210)begin
            Y_d0[i] <= Y[i] - 40;
        end
        else if(Y[i] > 205)begin
            Y_d0[i] <= Y[i] - 35;
        end
        else if(Y[i] > 200)begin
            Y_d0[i] <= Y[i] - 30;
        end
        else if(Y[i] > 195)begin
            Y_d0[i] <= Y[i] - 25;
        end
        else if(Y[i] > 190)begin
            Y_d0[i] <= Y[i] - 20;
        end
        else if(Y[i] > 185)begin
            Y_d0[i] <= Y[i] - 15;
        end
        else if(Y[i] > 180)begin
            Y_d0[i] <= Y[i] - 10;
        end
        else if(Y[i] > 175)begin
            Y_d0[i] <= Y[i] - 5;
        end
        else if(Y[i] < 15)begin
            Y_d0[i] <= Y[i] + 25;       // 低光区域增加较少
        end
        else if(Y[i] < 20)begin
            Y_d0[i] <= Y[i] + 22;
        end
        else if(Y[i] < 25)begin
            Y_d0[i] <= Y[i] + 20;
        end
        else if(Y[i] < 30)begin
            Y_d0[i] <= Y[i] + 18;
        end
        else if(Y[i] < 35)begin
            Y_d0[i] <= Y[i] + 16;
        end
        else if(Y[i] < 40)begin
            Y_d0[i] <= Y[i] + 14;
        end
        else if(Y[i] < 45)begin
            Y_d0[i] <= Y[i] + 12;
        end
        else if(Y[i] < 50)begin
            Y_d0[i] <= Y[i] + 10;
        end
        else if(Y[i] < 55)begin
            Y_d0[i] <= Y[i] + 8;
        end
        else if(Y[i] < 60)begin
            Y_d0[i] <= Y[i] + 6;
        end
        else if(Y[i] < 65)begin
            Y_d0[i] <= Y[i] + 4;
        end
        else if(Y[i] < 70)begin
            Y_d0[i] <= Y[i] + 2;
        end
        else begin
            Y_d0[i] <= Y[i];
        end
    end
end
    // �ھŲ�����ֹ�����������ֵ��������нضϴ���
    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n)begin
            Y_d1[i] <= 0;
        end
        else begin
            Y_d1[i] <= (Y_d0[i][9]) ? 0:((Y_d0[i][8])?255:Y_d0[i]);
        end
    end

/*****************************************************************
                            YUVתRGB                                          
*****************************************************************/

    // ��ʮ��������YUVת����RGB����ĳ˻�
    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n)begin
            Y_m[i]   <= 0;
            R_V_m[i] <= 0;
            G_U_m[i] <= 0;
            G_V_m[i] <= 'b0;
            B_U_m[i] <= 'b0;
        end else begin
            if(I_tvalid_r[5]) begin
                Y_m[i]   <= {Y_d1[i],10'b0};          // Y����10λ�����󾫶�
                R_V_m[i] <= V[i]*d0;                 // V����ϵ�������ڼ���R
                G_U_m[i] <= U[i]*d1;                 // U����ϵ�������ڼ���G
                G_V_m[i] <= V[i]*d2;                 // V����ϵ�������ڼ���G
                B_U_m[i] <= U[i]*d3;                 // U����ϵ�������ڼ���B
            end
        end
    end

    // ��ʮһ�������ݹ�ʽ����R��G��Bֵ
    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n)begin
            {R_s[i], G_s[i], B_s[i]} <= 0;
        end 
        else if(I_tvalid_r[6]) begin
            R_s[i] <= Y_m[i] + R_V_m[i] - R_BASE;       // ����Rֵ
            G_s[i] <= Y_m[i] - G_U_m[i] - G_V_m[i] + G_BASE; // ����Gֵ
            B_s[i] <= Y_m[i] + B_U_m[i] - B_BASE;        // ����Bֵ
        end
    end

    // ��ʮ�������ضϴ������õ�8λRGBֵ
    always @(posedge I_clk or negedge I_rst_n) begin
        if(!I_rst_n)begin
            {R[i], G[i], B[i]} <= 0;
        end 
        else if(I_tvalid_r[7]) begin
            R[i] <= R_s[i][19] ? 'b0 : R_s[i][18] ? 'd255 : R_s[i][17:10];
            G[i] <= G_s[i][19] ? 'b0 : G_s[i][18] ? 'd255 : G_s[i][17:10];
            B[i] <= B_s[i][19] ? 'b0 : B_s[i][18] ? 'd255 : B_s[i][17:10];
        end
    end
end
endgenerate

/*****************************************************************
                            ֡������                                           
*****************************************************************/

// ֡�����������ڴﵽһ����֡��������ع����
always @(posedge I_clk or negedge I_rst_n) begin
    if(!I_rst_n)begin
        v_cnt <= 0;
    end
    else if(I_tuser)begin
        v_cnt <= v_cnt + 1;
    end
    else if(v_cnt == FRAME_SAMPLING)
        v_cnt <= 0;
end

/*****************************************************************
                            �ź�ͬ��                                           
*****************************************************************/

// �������ź��ӳ٣���ƥ�䴦�����ݵ��ӳ�
always @(posedge I_clk or negedge I_rst_n) begin
    if(!I_rst_n)
        {I_tlast_r,I_tuser_r,I_tvalid_r} <= 0;
    else begin
        I_tlast_r <= {I_tlast_r[7:0],I_tlast};
        I_tuser_r <= {I_tuser_r[7:0],I_tuser};
        I_tvalid_r <= {I_tvalid_r[7:0],I_tvalid};
    end
end

/*****************************************************************
                            ����˿ڸ�ֵ                                           
*****************************************************************/

// ���ӳ�ͬ������źŸ�ֵ������˿�
assign  O_tlast  = I_tlast_r[8];   
assign  O_tuser  = I_tuser_r[8];   
assign  O_tvalid = I_tvalid_r[8];

// ƴ�Ӵ������RGB���ݣ�����������
assign O_tdata = {
                  R[0],G[0],B[0]};

// ����׼���ź������׼���ź�����
assign I_tready = O_tready;

        
endmodule
