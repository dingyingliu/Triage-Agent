module TopModule(
  input  [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  reg a_and;
  reg a_or;
  reg a_xor;

  always @* begin
    case (in)
      4'b0000: begin
        a_and = 1'b0;
        a_or  = 1'b0;
        a_xor = 1'b0;
      end
      4'b0001: begin
        a_and = 1'b0;
        a_or  = 1'b1;
        a_xor = 1'b1;
      end
      4'b0010: begin
        a_and = 1'b0;
        a_or  = 1'b1;
        a_xor = 1'b1;
      end
      4'b0011: begin
        a_and = 1'b0;
        a_or  = 1'b1;
        a_xor = 1'b0;
      end
      4'b0100: begin
        a_and = 1'b0;
        a_or  = 1'b1;
        a_xor = 1'b1;
      end
      4'b0101: begin
        a_and = 1'b0;
        a_or  = 1'b1;
        a_xor = 1'b0;
      end
      4'b0110: begin
        a_and = 1'b0;
        a_or  = 1'b1;
        a_xor = 1'b0;
      end
      4'b0111: begin
        a_and = 1'b0;
        a_or  = 1'b1;
        a_xor = 1'b1;
      end
      4'b1000: begin
        a_and = 1'b0;
        a_or  = 1'b1;
        a_xor = 1'b1;
      end
      4'b1001: begin
        a_and = 1'b0;
        a_or  = 1'b1;
        a_xor = 1'b0;
      end
      4'b1010: begin
        a_and = 1'b0;
        a_or  = 1'b1;
        a_xor = 1'b0;
      end
      4'b1011: begin
        a_and = 1'b0;
        a_or  = 1'b1;
        a_xor = 1'b1;
      end
      4'b1100: begin
        a_and = 1'b0;
        a_or  = 1'b1;
        a_xor = 1'b0;
      end
      4'b1101: begin
        a_and = 1'b0;
        a_or  = 1'b1;
        a_xor = 1'b1;
      end
      4'b1110: begin
        a_and = 1'b0;
        a_or  = 1'b1;
        a_xor = 1'b1;
      end
      4'b1111: begin
        a_and = 1'b1;
        a_or  = 1'b1;
        a_xor = 1'b0;
      end
    endcase
  end

  assign out_and = a_and;
  assign out_or  = a_or;
  assign out_xor = a_xor;

endmodule
