module RefModule (
  input [2:0] a,
  output wire [15:0] q
);

  assign q = (a == 3'd0) ? 16'd4658 :
             (a == 3'd1) ? 16'd44768 :
             (a == 3'd2) ? 16'd10196 :
             (a == 3'd3) ? 16'd23054 :
             (a == 3'd4) ? 16'd8294 :
             (a == 3'd5) ? 16'd25806 :
             (a == 3'd6) ? 16'd50470 :
                           16'd12057;

endmodule
