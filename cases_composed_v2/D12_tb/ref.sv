
module ref_block1 (
  input [15:0] a,
  input [15:0] b,
  input [15:0] c,
  input [15:0] d,
  input [15:0] e,
  input [15:0] f,
  input [15:0] g,
  input [15:0] h,
  input [15:0] i,
  input [3:0] sel,
  output logic [15:0] out
);

  always @(*) begin
    out = '1;
    case (sel)
      4'h0: out = a;
      4'h1: out = b;
      4'h2: out = c;
      4'h3: out = d;
      4'h4: out = e;
      4'h5: out = f;
      4'h6: out = g;
      4'h7: out = h;
      4'h8: out = i;
    endcase
  end

endmodule



module ref_block2 (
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



module ref_block3 (
  input [99:0] in,
  output reg [99:0] out
);

  always_comb
    for (int i=0;i<$bits(out);i++)
      out[i] = in[$bits(out)-i-1];

endmodule



module ref_block4 (
  input clk,
  input j,
  input k,
  output reg Q
);

  always @(posedge clk)
    Q <= j&~Q | ~k&Q;

endmodule



module ref_block5 (
  input clk,
  input reset,
  output reg [3:0] q
);

  always @(posedge clk)
    if (reset)
      q <= 0;
    else
      q <= q+1;

endmodule



module ref_block6 (
  input a,
  input b,
  input c,
  input d,
  input e,
  output [24:0] out
);

  assign out = ~{ {5{a}}, {5{b}}, {5{c}}, {5{d}}, {5{e}} } ^ {5{a,b,c,d,e}};

endmodule



module ref_block7 (
  input x,
  input y,
  output z
);

  assign z = (x^y) & x;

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
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  assign {cout, sum} = a+b+cin;

endmodule



module ref_block10 (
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


module RefModule (
  input clk,
  input reset,
  input [15:0] block1_a,
  input [15:0] block1_b,
  input [15:0] block1_c,
  input [15:0] block1_d,
  input [15:0] block1_e,
  input [15:0] block1_f,
  input [15:0] block1_g,
  input [15:0] block1_h,
  input [15:0] block1_i,
  input [3:0] block1_sel,
  input block2_load,
  input [495:0] block2_data_hi,
  input block4_j,
  input [6:0] block8_code_hi,
  input [6:0] block10_d_hi,
  output block9_cout,
  output [7:0] block10_q
);

  wire [15:0] block1_out;
  wire [511:0] block2_q;
  wire [99:0] block3_out;
  wire block4_Q;
  wire [3:0] block5_q;
  wire [24:0] block6_out;
  wire block7_z;
  wire [3:0] block8_out;
  wire block8_valid;
  wire block9_sum;

  ref_block1 u1 (
    .a(block1_a),
    .b(block1_b),
    .c(block1_c),
    .d(block1_d),
    .e(block1_e),
    .f(block1_f),
    .g(block1_g),
    .h(block1_h),
    .i(block1_i),
    .sel(block1_sel),
    .out(block1_out)
  );

  ref_block2 u2 (
    .clk(clk),
    .load(block2_load),
    .data({block2_data_hi, block1_out}),
    .q(block2_q)
  );

  ref_block3 u3 (
    .in(block2_q[99:0]),
    .out(block3_out)
  );

  ref_block4 u4 (
    .clk(clk),
    .j(block4_j),
    .k(block3_out[0]),
    .Q(block4_Q)
  );

  ref_block5 u5 (
    .clk(clk),
    .reset(reset),
    .q(block5_q)
  );

  ref_block6 u6 (
    .a(block4_Q),
    .b(block5_q[0]),
    .c(block5_q[0]),
    .d(block4_Q),
    .e(block4_Q),
    .out(block6_out)
  );

  ref_block7 u7 (
    .x(block6_out[0]),
    .y(block5_q[0]),
    .z(block7_z)
  );

  ref_block8 u8 (
    .code({block8_code_hi, block7_z}),
    .out(block8_out),
    .valid(block8_valid)
  );

  ref_block9 u9 (
    .a(block8_out[0]),
    .b(block8_valid),
    .cin(block3_out[0]),
    .cout(block9_cout),
    .sum(block9_sum)
  );

  ref_block10 u10 (
    .clk(clk),
    .areset(reset),
    .d(~{block10_d_hi, block9_sum}),
    .q(block10_q)
  );

endmodule
