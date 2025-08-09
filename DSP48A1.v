module DSP48A1(A,B,D,C,CLK,CARRYIN,OPMODE,BCIN,
RSTA,RSTB,RSTM,RSTP,RSTC,RSTD,RSTCARRYIN,RSTOPMODE,
CEA,CEB,CEM,CEP,CEC,CED,CECARRYIN,CEOPMODE,PCIN,
BCOUT,PCOUT,P,M,CARRYOUT,CARRYOUTF);

parameter A0REG=0,A1REG=1,B0REG=0,B1REG=1;
parameter CREG=1,DREG=1,MREG=1,PREG=1,CARRYINREG=1,
CARRYOUTREG=1,OPMODEREG=1;
parameter CARRYINSEL="OPMODE5",B_INPUT="DIRECT",
RSTTYPE="SYNC";

input [17:0]A,B,D;
input [47:0]C;
input CLK,CARRYIN;
input [7:0]OPMODE;
input [17:0]BCIN;
input RSTA,RSTB,RSTM,RSTP,RSTC,RSTD,RSTCARRYIN,RSTOPMODE;
input CEA,CEB,CEM,CEP,CEC,CED,CECARRYIN,CEOPMODE;
input [47:0]PCIN;
output [17:0]BCOUT;
output [47:0]PCOUT,P;
output [35:0]M;
output CARRYOUT,CARRYOUTF;

wire [17:0]A_w0,A_w1,B_w,B_w0,B_w1,D_w;
reg [17:0]B_reg;
reg [17:0]Pre_AS;
wire [17:0]Pre_mux_w;
reg [17:0]Pre_mux_reg;
wire [47:0]C_w;
wire [35:0]Mult;
wire [35:0]M_w;
wire CYI_w,Carry_w,CYO_w;
reg Carry_reg,CYO_reg;
reg [47:0]X_reg,Z_reg;
wire [47:0]Post_AS_w;
reg [47:0]Post_AS_reg;
wire [47:0]P_w;
wire [7:0]OPMODE_w;

always @(*) begin
    if(B_INPUT=="DIRECT")
    B_reg=B;
    else if(B_INPUT=="CASCADE")
    B_reg=BCIN;
    else
    B_reg=0;
end
BLOCK0 #(.RSTTYPE(RSTTYPE),.WIDTH(18)) D0 (.D(D),.CLK(CLK),.CE(CED),.RST(RSTD),.SEL(DREG),.OUT(D_w));
BLOCK0 #(.RSTTYPE(RSTTYPE),.WIDTH(18)) B0 (.D(B_w),.CLK(CLK),.CE(CEB),.RST(RSTB),.SEL(B0REG),.OUT(B_w0));
BLOCK0 #(.RSTTYPE(RSTTYPE),.WIDTH(18)) A0 (.D(A),.CLK(CLK),.CE(CEA),.RST(RSTA),.SEL(A0REG),.OUT(A_w0));
BLOCK0 #(.RSTTYPE(RSTTYPE),.WIDTH(48)) C0 (.D(C),.CLK(CLK),.CE(CEC),.RST(RSTC),.SEL(CREG),.OUT(C_w));
BLOCK0 #(.RSTTYPE(RSTTYPE),.WIDTH(8)) OPMODE0 (.D(OPMODE),.CLK(CLK),.CE(CEOPMODE),.RST(RSTOPMODE),.SEL(OPMODEREG),.OUT(OPMODE_w));

always @(*) begin
    if(OPMODE_w[6])
    Pre_AS=D_w-B_w0;
    else
    Pre_AS=D_w+B_w0;

    if(OPMODE_w[4])
    Pre_mux_reg=Pre_AS;
    else
    Pre_mux_reg=B_w0;
end
BLOCK0 #(.RSTTYPE(RSTTYPE),.WIDTH(18)) B1 (.D(Pre_mux_w),.CLK(CLK),.CE(CEB),.RST(RSTB),.SEL(B1REG),.OUT(B_w1));
BLOCK0 #(.RSTTYPE(RSTTYPE),.WIDTH(18)) A1 (.D(A_w0),.CLK(CLK),.CE(CEA),.RST(RSTA),.SEL(A1REG),.OUT(A_w1));
assign BCOUT=B_w1;
assign Mult=A_w1*B_w1;
BLOCK0 #(.RSTTYPE(RSTTYPE),.WIDTH(36)) M0 (.D(Mult),.CLK(CLK),.CE(CEM),.RST(RSTM),.SEL(MREG),.OUT(M_w));
assign M=M_w;

always @(*) begin
    if(CARRYINSEL=="OPMODE5")
    Carry_reg=OPMODE_w[5];
    else if(CARRYINSEL=="CARRYIN")
    Carry_reg=CARRYIN;
    else
    Carry_reg=0;
end
BLOCK0 #(.RSTTYPE(RSTTYPE),.WIDTH(1)) CYI (.D(Carry_w),.CLK(CLK),.CE(CECARRYIN),.RST(RSTCARRYIN),.SEL(CARRYINREG),.OUT(CYI_w));
always @(*) begin
    case (OPMODE_w[1:0])
        0:X_reg=0;
        1:X_reg=M_w;
        2:X_reg=P_w;
        3:X_reg={D[11:0],A[17:0],B[17:0]};
    endcase

    case (OPMODE_w[3:2])
        0:Z_reg=0;
        1:Z_reg=PCIN;
        2:Z_reg=P_w;
        3:Z_reg=C_w;
    endcase
end
always @(*) begin
    if(OPMODE_w[7])
    {CYO_reg,Post_AS_reg}=(Z_reg-(X_reg+CYI_w));
    else
    {CYO_reg,Post_AS_reg}=(Z_reg+X_reg+CYI_w);
end

BLOCK0 #(.RSTTYPE(RSTTYPE),.WIDTH(1)) CYO (.D(CYO_w),.CLK(CLK),.CE(CECARRYIN),.RST(RSTCARRYIN),.SEL(CARRYOUTREG),.OUT(CARRYOUT));
assign CARRYOUTF=CARRYOUT;

BLOCK0 #(.RSTTYPE(RSTTYPE),.WIDTH(48)) P0 (.D(Post_AS_w),.CLK(CLK),.CE(CEP),.RST(RSTP),.SEL(PREG),.OUT(P_w));
assign B_w=B_reg;
assign Pre_mux_w=Pre_mux_reg;
assign Carry_w=Carry_reg;
assign CYO_w=CYO_reg;
assign Post_AS_w=Post_AS_reg;
assign P=P_w;
assign PCOUT=P_w;
endmodule