module DSP48A1_tb();
reg clk, ceA, ceB, ceC, ceCARRYIN, ceD, ceM, ceOPMODE, ceP, rstA, rstB, rstC, rstCARRYIN, rstD, rstM, rstOPMODE, rstP , carryin;
reg[17:0]a, b, d, bcin;
reg[7:0]opmode;
reg[47:0]c, pcin;
wire[17:0]bcout; 
wire[47:0] p, pcout;
wire[35:0]m;
wire carryout, carryoutf;
DSP48A1v2 DUT(clk, ceA, ceB, ceC, ceCARRYIN, ceD, ceM, ceOPMODE, ceP, 
rstA, rstB, rstC, rstCARRYIN, rstD, rstM, rstOPMODE, rstP,
opmode, a, b, d, bcin, c, carryin, carryout, p, m, carryoutf, 
pcin, pcout, bcout);

initial begin
    clk=0;
    forever begin
        #1 clk=~clk;
    end
end

initial begin

    //initialization
    rstA=1;
    rstB=1;
    rstC=1;
    rstD=1;
    rstM=1;
    rstCARRYIN=1;
    rstOPMODE=1;
    rstP=1;

    opmode=$random;
    a=$random;
    b=$random;
    bcin=$random;
    c=$random;
    d=$random;
    pcin=$random;
    @(negedge clk);
    if({carryout, p, m, carryoutf,pcout, bcout}!=0)begin
        $display("RESET ERROR");
        $stop;
    end


    //verifying dsp path1
    {rstA, rstB, rstC, rstD, rstM, rstCARRYIN, rstOPMODE, rstP}=8'b00000000;
    {ceA, ceB, ceC, ceCARRYIN, ceD, ceM, ceOPMODE, ceP}=8'hffffffff;
    opmode=8'b11011101;
    a=20;
    b=10;
    c=350;
    d=25;
    bcin=$random;
    pcin=$random;
    carryin=$random;
    repeat(4)@(negedge clk);
    if(bcout!= 18'hf || m!=36'h12c || p!=48'h32 || pcout!=p || carryout!=0 || carryoutf!= carryout)begin
        $display("DSP PATH1 ERROR");
        $stop;
    end

    //verifying the second path
    opmode=8'b00010000;
    a=20;
    b=10;
    c=350;
    d=25;
    bcin=$random;
    pcin=$random;
    carryin=$random;
    repeat(3)@(negedge clk);
    if(bcout!= 18'h23 || m!=36'h2bc || p!=0 || pcout!=p || carryout!=0 || carryoutf!= carryout)begin
        $display("DSP PATH2 ERROR");
        $stop;
    end

    //verifying the third path
    opmode=8'b00001010;
    a=20;
    b=10;
    c=350;
    d=25;
    bcin=$random;
    pcin=$random;
    carryin=$random;
    repeat(3)@(negedge clk);
     if(bcout!= 18'ha || m!=36'hc8 || p!=0 || pcout!=p || carryout!=0 || carryoutf!= carryout)begin
        $display("DSP PATH 3 ERROR");
        $stop;
     end

     //verifying the 4th path
     opmode=8'b10100111;
     a=5;
     b=6;
     c=350;
     d=25;
     pcin=3000;
     bcin=$random;
     carryin=$random;
     repeat(3)@(negedge clk);
     if(bcout!= 18'h6 || m!=36'h1e || p!=48'hfe6fffec0bb1 || pcout!=p || carryout!=1 || carryoutf!= carryout)begin
        $display("DSP 4TH PATH ERROR");
        $stop;
     end
     $stop;
end
endmodule