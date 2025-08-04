module GrayMux(D,clk, cen, rst, Q);
parameter W=18;
parameter REG=1;
parameter rsttype="SYNC";
input [W-1:0] D;
output reg [W-1:0] Q;
input clk, cen, rst;
generate
    if(REG)begin
        if(rsttype=="SYNC")begin
            always@(posedge clk)begin
                if(rst)
                Q<=0;
                else if(cen)
                Q<=D;
            end
        end
        else if(rsttype=="ASYNC")begin
            always@(posedge clk or posedge rst)begin
                if(rst)
                Q<=0;
                else if(cen)
                Q<=D;
            end
        end
    end
    else begin
        always@(*)begin
        Q=D;
        end
    end
endgenerate
endmodule 