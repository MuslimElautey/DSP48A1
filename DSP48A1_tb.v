module DSP48A1_tb();
parameter A0REG=0,A1REG=1,B0REG=0,B1REG=1;
parameter CREG=1,DREG=1,MREG=1,PREG=1,CARRYINREG=1,
CARRYOUTREG=1,OPMODEREG=1;
parameter CARRYINSEL="OPMODE5",B_INPUT="DIRECT",
RSTTYPE="SYNC";

reg [17:0]A,B,D;
reg [47:0]C;
reg CLK,CARRYIN;
reg [7:0]OPMODE;
reg [17:0]BCIN;
reg RSTA,RSTB,RSTM,RSTP,RSTC,RSTD,RSTCARRYIN,RSTOPMODE;
reg CEA,CEB,CEM,CEP,CEC,CED,CECARRYIN,CEOPMODE;
reg [47:0]PCIN;
wire [17:0]BCOUT;
wire [47:0]PCOUT,P;
wire [35:0]M;
wire CARRYOUT,CARRYOUTF;

DSP48A1 #(.A0REG(A0REG),.A1REG(A1REG),.B0REG(B0REG),.B1REG(B1REG),.CREG(CREG),
.DREG(DREG),.MREG(MREG),.PREG(PREG),.CARRYINREG(CARRYINREG),.CARRYOUTREG(CARRYOUTREG),
.OPMODEREG(OPMODEREG),.CARRYINSEL(CARRYINSEL),.B_INPUT(B_INPUT),.RSTTYPE(RSTTYPE))DUT
(.A(A),.B(B),.D(D),.C(C),.CLK(CLK),.CARRYIN(CARRYIN),.OPMODE(OPMODE),.BCIN(BCIN),
.RSTA(RSTA),.RSTB(RSTB),.RSTM(RSTM),.RSTP(RSTP),.RSTC(RSTC),
.RSTD(RSTD),.RSTCARRYIN(RSTCARRYIN),.RSTOPMODE(RSTOPMODE),
.CEA(CEA),.CEB(CEB),.CEM(CEM),.CEP(CEP),.CEC(CEC),.CED(CED),
.CECARRYIN(CECARRYIN),.CEOPMODE(CEOPMODE),.PCIN(PCIN),
.BCOUT(BCOUT),.PCOUT(PCOUT),.P(P),.M(M),.CARRYOUT(CARRYOUT),.CARRYOUTF(CARRYOUTF));

initial begin
    CLK=0;
    forever begin
    #1 CLK=~CLK;
    end
end

initial begin
    RSTA=1;RSTB=1;RSTM=1;RSTP=1;RSTC=1;RSTD=1;
    RSTCARRYIN=1;RSTOPMODE=1;
    A=$random;B=$random;D=$random;C=$random;
    CARRYIN=$random;OPMODE=$random;BCIN=$random;
    CEA=$random;CEB=$random;CEM=$random;CEP=$random;CEC=$random;
    CED=$random;CECARRYIN=$random;CEOPMODE=$random;PCIN=$random;
    @(negedge CLK);
    if(BCOUT!=0||PCOUT!=0||P!=0||M!=0||CARRYOUT!=0||CARRYOUTF!=0)begin
        $display("Reset Error");
        $stop;
    end
    RSTA=0;RSTB=0;RSTM=0;RSTP=0;RSTC=0;RSTD=0;
    RSTCARRYIN=0;RSTOPMODE=0;
    CEA=1;CEB=1;CEM=1;CEP=1;CEC=1;
    CED=1;CECARRYIN=1;CEOPMODE=1;
    OPMODE=8'b11011101;
    A=20;B=10;C=350;D=25;
    BCIN=$random;PCIN=$random;CARRYIN=$random;
    repeat(4)@(negedge CLK);
    if(BCOUT!='hf||M!='h12c||P!='h32||PCOUT!='h32
    ||CARRYOUT!=0||CARRYOUTF!=0)begin
        $display("Path 1 Error");
        $stop;
    end
    OPMODE=8'b00010000;
    repeat(3)@(negedge CLK);
    if(BCOUT!='h23||M!='h2bc||P!='h0||PCOUT!='h0
    ||CARRYOUT!=0||CARRYOUTF!=0)begin
        $display("Path 2 Error");
        $stop;
    end
    OPMODE=8'b00001010;
    repeat(3)@(negedge CLK);
    if(BCOUT!='ha||M!='hc8||P!='h0||PCOUT!='h0
    ||CARRYOUT!=0||CARRYOUTF!=0)begin
        $display("Path 3 Error");
        $stop;
    end
    OPMODE=8'b10100111;
    A=5;B=6;C=350;D=25;PCIN=3000;
    repeat(3)@(negedge CLK);
    if(BCOUT!='h6||M!='h1e||P!='hfe6fffec0bb1||PCOUT!='hfe6fffec0bb1
    ||CARRYOUT!=1||CARRYOUTF!=1)begin
        $display("Path 4 Error");
        $stop;
    end
    $stop;
end
endmodule