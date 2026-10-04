module RefModule (
  input a,
  input b,
  input c,
  input d,
  output out
);

  wire [3:0] sel;
  assign sel = {a, b, c, d};

  assign out = (sel == 4'h1) | (sel == 4'h2) | (sel == 4'h4) | (sel == 4'h7) |
               (sel == 4'h8) | (sel == 4'hd) | (sel == 4'he) | (sel == 4'hb);

endmodule
