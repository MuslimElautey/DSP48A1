module BLOCK0(D,CLK,CE,RST,SEL,OUT);
parameter RSTTYPE="SYNC";
parameter WIDTH=18;
input [WIDTH-1:0]D;
input CLK,CE,RST,SEL;
output reg [WIDTH-1:0]OUT;
reg [WIDTH-1:0]Q;
generate
    if(RSTTYPE=="SYNC")begin
        always @(posedge CLK) begin
            if(RST)
            Q<=0;
            else if(CE)
            Q<=D;
        end
        always @(*) begin
            if(SEL)
            OUT=Q;
            else
            OUT=D;
        end
    end
    else if (RSTTYPE=="ASYNC") begin
        always @(posedge CLK or posedge RST) begin
            if(RST)
            Q<=0;
            else if(CE)
            Q<=D;
        end
        always @(*) begin
            if(SEL)
            OUT=Q;
            else
            OUT=D;
        end
    end
endgenerate 
endmodule