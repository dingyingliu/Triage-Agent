module RefModule (
  input [2:0] a,
  output [15:0] q
);
  wire [15:0] w0 = 16'd4658;
  wire [15:0] w1 = 16'd44768;
  wire [15:0] w2 = 16'd10196;
  wire [15:0] w3 = 16'd23054;
  wire [15:0] w4 = 16'd8294;
  wire [15:0] w5 = 16'd25806;
  wire [15:0] w6 = 16'd50470;
  wire [15:0] w7 = 16'd12057;
  assign q = (a == 3'd0) ? w0 :
             (a == 3'd1) ? w1 :
             (a == 3'd2) ? w2 :
             (a == 3'd3) ? w3 :
             (a == 3'd4) ? w4 :
             (a == 3'd5) ? w5 :
             (a == 3'd6) ? w6 : w7;
endmodule
