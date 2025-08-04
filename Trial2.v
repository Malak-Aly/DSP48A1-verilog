module DSP48A1v2(
    //clock and enable signals
    input CLK, CEA, CEB, CEC, CECARRYIN, CED, CEM, CEOPMODE, CEP,
    // Reset signals
    input RSTA, RSTB, RSTC, RSTCARRYIN, RSTD, RSTM, RSTOPMODE, RSTP,
    //control 
    input [7:0] OPMODE,
    //data input ports
    input [17:0] A, B, D, BCIN,
    input [47:0] C,
    input CARRYIN,
    // data output ports
    output wire CARRYOUT,
    output wire [47:0] P,
   output wire [35:0] M,
    output wire CARRYOUTF,
    //cascade ports 
    input [47:0] PCIN,
   output wire [47:0] PCOUT,
    output wire[17:0] BCOUT
);
wire [17:0] A0_out, B0_out, D_out,  A1_OUT, B1_out;
reg [17:0] B_in;
wire[47:0] C_out;
wire[7:0] OPMODE_out;
wire [35:0] M_out;
reg[47:0] X_MUX_out, Z_MUX_out, Adder2_out;
wire[47:0]ConcatenatedSign ;
wire CarryCascade, CYI_out;
reg CYO;
reg[17:0] Adder1_out, Adder1_MUX;
parameter A0REG=0;
parameter A1REG=1;
parameter B0REG=0;
parameter B1REG=1;
parameter CREG=1 ;
parameter DREG =1;
parameter MREG=1; 
parameter PREG=1;
parameter OPMODEREG=1;
parameter CARRYINREG=1;
parameter CARRYOUTREG=1;
parameter CARRYINSEL= "OPMODE5"; //it could also be "CARRYIN".If none of these attributes are found let the output of the mux be 0
parameter B_INPUT= "DIRECT"; //it could also be "CASCADE".If none of these attributes are found let the output of the mux be 0
parameter RSTTYPE= "SYNC"; //it could also be "ASYNC"

always@(*)begin
  if(B_INPUT=="DIRECT")
  B_in= B;
  else if (B_INPUT=="CASCADE") begin
    B_in= BCIN;
  end
  else
  B_in=0;
end

//evaluating inputs A, B, C, D bel instantiation of the module that i created
GrayMux #(.W(18), .REG(A0REG), .rsttype(RSTTYPE)) A0MUX(A,CLK, CEA, RSTA, A0_out);
GrayMux #(.W(18), .REG(B0REG), .rsttype(RSTTYPE)) B0MUX(B_in, CLK, CEB, RSTB, B0_out);
GrayMux #(.W(18), .REG(DREG), .rsttype(RSTTYPE)) DMUX(D, CLK, CED, RSTD, D_out);
GrayMux #(.W(48), .REG(CREG), .rsttype(RSTTYPE)) CMUX(C, CLK, CEC, RSTC, C_out);

// opmode operation (hya aslan register followed by a mux)
GrayMux #(.W(8), .REG(OPMODEREG), .rsttype(RSTTYPE)) OPMODEMUX(OPMODE, CLK, CEOPMODE, RSTOPMODE, OPMODE_out);

// adder1 phase
//el signal el tal3a men el adder esmaha Adder1_out
// el signal el tal3a men el mux esmaha Adder1_MUX
always@(*)begin
   case(OPMODE_out[6]) 
   0: Adder1_out=D_out + B0_out;
   1: Adder1_out= D_out - B0_out;
   endcase
   case(OPMODE_out[4])
   0:  Adder1_MUX= B0_out;
   1:  Adder1_MUX= Adder1_out;
   endcase
end

//second stage of pipelining(evaluating b1 w a1)
GrayMux #(.W(18), .REG(A1REG), .rsttype(RSTTYPE)) A1MUX(A0_out, CLK, CEA, RSTA, A1_OUT);
GrayMux #(.W(18), .REG(B1REG), .rsttype(RSTTYPE)) B1MUX(Adder1_MUX, CLK, CEB, RSTB, B1_out);
assign BCOUT= B1_out;

//Multiplier stage 
assign M = B1_out*A1_OUT;
GrayMux #(.W(36), .REG(MREG), .rsttype(RSTTYPE)) MMUX(M , CLK,CEM, RSTM, M_out);

// X-mux and Z-mux stage
assign ConcatenatedSign={D_out[11:0], A[17:0], B[17:0]};
always@(*)begin
    case(OPMODE_out[1:0])
    0:  X_MUX_out=0;
    1: X_MUX_out= M_out;
    2:  X_MUX_out=P;
    3:  X_MUX_out=ConcatenatedSign;
    endcase
    case(OPMODE_out[3:2])
    0: Z_MUX_out=0;
    1:  Z_MUX_out=PCIN;
    2: Z_MUX_out=P;
    3: Z_MUX_out=C_out;
    endcase
end

//carryin stage
assign CarryCascade=(CARRYINSEL=="OPMODE5")? OPMODE_out[5]: (CARRYINSEL=="CARRYIN")?CARRYIN: 0;
GrayMux #(.W(1), .REG(CARRYINREG), .rsttype(RSTTYPE)) CYIMUX(CarryCascade, CLK,CECARRYIN, RSTCARRYIN, CYI_out);

//POSTADDER SUBTRACTOR
always@(*)begin
    if(~OPMODE_out[7])
      {CYO, Adder2_out}= Z_MUX_out+X_MUX_out +CYI_out;
    else
       {CYO, Adder2_out}= Z_MUX_out-(X_MUX_out+CYI_out);
    
end
GrayMux #(.W(1), .REG(CARRYOUTREG), .rsttype(RSTTYPE)) CYOMUX(CYO, CLK, CECARRYIN, RSTCARRYIN, CARRYOUT);
assign CARRYOUTF= CARRYOUT;
GrayMux #(.W(48), .REG(PREG), .rsttype(RSTTYPE)) PMUX(Adder2_out, CLK, CEP, RSTP, P);
assign PCOUT=P;
endmodule