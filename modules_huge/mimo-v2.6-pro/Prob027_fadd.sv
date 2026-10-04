module RefModule (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  wire [1:0] total;
  assign total = {1'b0, a} + {1'b0, b} + {1'b0, cin};
  assign sum = total[0];
  assign cout = total[1];

endmodule
