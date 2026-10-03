
module ref_block1 (
  input clk,
  input x,
  output z
);

  reg [2:0] s = 0;

  always @(posedge clk) begin
    s <= { s[2] ^ x, ~s[1] & x, ~s[0] | x };
  end

  assign z = ~|s;

endmodule



module ref_block2 (
  input p1a,
  input p1b,
  input p1c,
  input p1d,
  input p1e,
  input p1f,
  output p1y,
  input p2a,
  input p2b,
  input p2c,
  input p2d,
  output p2y
);

  assign p1y = &{p1a, p1b, p1c} | &{p1d, p1e, p1f};
  assign p2y = &{p2a, p2b} | &{p2c, p2d};

endmodule



module ref_block3 (
  input [3:0] x,
  output logic f
);

  always_comb begin
    case (x)
      4'h0: f = 1;
      4'h1: f = 1;
      4'h2: f = 0;
      4'h3: f = 0;
      4'h4: f = 1;
      4'h5: f = 1;
      4'h6: f = 1;
      4'h7: f = 0;
      4'h8: f = 0;
      4'h9: f = 0;
      4'ha: f = 0;
      4'hb: f = 0;
      4'hc: f = 1;
      4'hd: f = 0;
      4'he: f = 1;
      4'hf: f = 1;
    endcase
  end

endmodule



module ref_block4 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  always @(posedge clk) begin
    if (load)
      q <= data;
    else begin
      q <= q[$bits(q)-1:1] ^ {q[$bits(q)-2:0], 1'b0} ;
    end
  end

endmodule



module ref_block5 (
  input clk,
  input [7:0] d,
  input areset,
  output reg [7:0] q
);

  always @(posedge clk, posedge areset)
    if (areset)
      q <= 0;
    else
      q <= d;

endmodule



module ref_block6 (
  input [2:0] a,
  input [2:0] b,
  output [2:0] out_or_bitwise,
  output out_or_logical,
  output [5:0] out_not
);

  assign out_or_bitwise = a | b;
  assign out_or_logical = a || b;
  assign out_not = {~b,~a};

endmodule



module ref_block7 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = a & b;
  always @(*) out_alwaysblock = a & b;

endmodule



module ref_block8 (
  input [7:0] code,
  output reg [3:0] out,
  output reg valid
);

  // uhh.. make a case statement: maps scancode to 0-9, but accidentally
  // infer a latch? and have one of the entries be wrong? (duplicate
  // case, using different base!)

  always @(*) begin
    out = 0;
    valid = 1;
    case (code)
      8'h45: out = 0;
      8'h16: out = 1;
      8'h1e: out = 2;
      8'h26: out = 3;
      8'h25: out = 4;
      8'h2e: out = 5;
      8'h36: out = 6;
      8'h3d: out = 7;
      8'h3e: out = 8;
      8'h46: out = 9;
      default: valid = 0;
    endcase
  end

endmodule



module ref_block9 (
  input x3,
  input x2,
  input x1,
  output f
);

  assign f = ( ~x3 & x2 & ~x1 ) |
        ( ~x3 & x2 & x1 ) |
        ( x3 & ~x2 & x1 ) |
        ( x3 & x2 & x1 ) ;

endmodule



module ref_block10 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  always @(posedge clk) begin
    if (load)
      q <= data;
    else begin
      q <=
      ~((q[$bits(q)-1:1] & q[$bits(q)-1:0] & {q[$bits(q)-2:0], 1'b0}) |
      (~q[$bits(q)-1:1] & ~q[$bits(q)-1:0] & ~{q[$bits(q)-2:0], 1'b0}) |
      (q[$bits(q)-1:1] & ~q[$bits(q)-1:0] & ~{q[$bits(q)-2:0], 1'b0}) )
      ;
    end
  end

endmodule



module ref_block11 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  assign out = {in[sel*4+3], in[sel*4+2], in[sel*4+1], in[sel*4+0]};

endmodule


module RefModule (
  input clk,
  input reset,
  input block1_x,
  input block2_p1c,
  input block2_p1e,
  input block2_p1f,
  input [2:0] block3_x_hi,
  input [510:0] block4_data_hi,
  input [2:0] block6_a,
  input block7_a,
  input [4:0] block8_code_hi,
  input [510:0] block10_data_hi,
  input [1023:0] block11_in,
  output block7_out_alwaysblock,
  output [3:0] block11_out
);

  wire block1_z;
  wire block2_p1y;
  wire block2_p2y;
  wire block3_f;
  wire [511:0] block4_q;
  wire [7:0] block5_q;
  wire [2:0] block6_out_or_bitwise;
  wire block6_out_or_logical;
  wire [5:0] block6_out_not;
  wire block7_out_assign;
  wire [3:0] block8_out;
  wire block8_valid;
  wire block9_f;
  wire [511:0] block10_q;

  ref_block1 u1 (
    .clk(clk),
    .x(block1_x),
    .z(block1_z)
  );

  ref_block2 u2 (
    .p1a(block1_z),
    .p1b(block1_z),
    .p1c(block2_p1c),
    .p1d(block1_z),
    .p1e(block2_p1e),
    .p1f(block2_p1f),
    .p2a(block1_z),
    .p2b(block1_z),
    .p2c(block1_z),
    .p2d(block1_z),
    .p1y(block2_p1y),
    .p2y(block2_p2y)
  );

  ref_block3 u3 (
    .x({block3_x_hi, block2_p1y}),
    .f(block3_f)
  );

  ref_block4 u4 (
    .clk(clk),
    .load(block2_p2y),
    .data({block4_data_hi, block3_f}),
    .q(block4_q)
  );

  ref_block5 u5 (
    .clk(clk),
    .areset(reset),
    .d(block4_q[7:0]),
    .q(block5_q)
  );

  ref_block6 u6 (
    .a(block6_a),
    .b(block5_q[2:0]),
    .out_or_bitwise(block6_out_or_bitwise),
    .out_or_logical(block6_out_or_logical),
    .out_not(block6_out_not)
  );

  ref_block7 u7 (
    .a(block7_a),
    .b(block6_out_or_logical),
    .out_assign(block7_out_assign),
    .out_alwaysblock(block7_out_alwaysblock)
  );

  ref_block8 u8 (
    .code({block8_code_hi, block6_out_or_bitwise}),
    .out(block8_out),
    .valid(block8_valid)
  );

  ref_block9 u9 (
    .x3(block8_out[0]),
    .x2(block8_valid),
    .x1(block7_out_assign),
    .f(block9_f)
  );

  ref_block10 u10 (
    .clk(clk),
    .load(block6_out_not[0]),
    .data({block10_data_hi, block9_f}),
    .q(block10_q)
  );

  ref_block11 u11 (
    .in(block11_in),
    .sel(block10_q[7:0]),
    .out(block11_out)
  );

endmodule
