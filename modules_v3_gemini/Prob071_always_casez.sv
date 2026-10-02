module RefModule (
  input [7:0] in,
  output [2:0] pos
);

  assign pos[0] = in[0] ? 1'b0 :
                  in[1] ? 1'b1 :
                  in[2] ? 1'b0 :
                  in[3] ? 1'b1 :
                  in[4] ? 1'b0 :
                  in[5] ? 1'b1 :
                  in[6] ? 1'b0 :
                  in[7] ? 1'b1 : 1'b0;

  assign pos[1] = (in[1:0] != 2'b00) ? 1'b0 :
                  (in[3:2] != 2'b00) ? 1'b1 :
                  (in[5:4] != 2'b00) ? 1'b0 :
                  (in[7:6] != 2'b00) ? 1'b1 : 1'b0;

  assign pos[2] = (in[3:0] != 4'b0000) ? 1'b0 :
                  (in[7:4] != 4'b0000) ? 1'b1 : 1'b0;

endmodule
