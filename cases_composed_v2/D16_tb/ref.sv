
module ref_block1 (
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



module ref_block2 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  assign out = {in[sel*4+3], in[sel*4+2], in[sel*4+1], in[sel*4+0]};

endmodule



module ref_block3 (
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



module ref_block4 (
  input [7:0] in,
  output reg [2:0] pos
);

  always @(*) begin
    casez (in)
      default : pos = 2'h0;
      8'bzzzzzzz1: pos = 3'h0;
      8'bzzzzzz1z: pos = 3'h1;
      8'bzzzzz1zz: pos = 3'h2;
      8'bzzzz1zzz: pos = 3'h3;
      8'bzzz1zzzz: pos = 3'h4;
      8'bzz1zzzzz: pos = 3'h5;
      8'bz1zzzzzz: pos = 3'h6;
      8'b1zzzzzzz: pos = 3'h7;
    endcase
  end

endmodule



module ref_block5 (
  input [2:0] in,
  output [1:0] out
);

  assign out = in[0]+in[1]+in[2];

endmodule



module ref_block6 (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule



module ref_block7 (
  input clk,
  input [7:0] in,
  input reset,
  output done
);

  parameter BYTE1=0, BYTE2=1, BYTE3=2, DONE=3;
  reg [1:0] state;
  reg [1:0] next;

  wire in3 = in[3];

  always_comb begin
    case (state)
      BYTE1: next = in3 ? BYTE2 : BYTE1;
      BYTE2: next = BYTE3;
      BYTE3: next = DONE;
      DONE: next = in3 ? BYTE2 : BYTE1;
    endcase
  end

  always @(posedge clk) begin
    if (reset) state <= BYTE1;
      else state <= next;
  end

  assign done = (state==DONE);

endmodule


module RefModule (
  input clk,
  input reset,
  input block1_x3,
  input block1_x2,
  input block1_x1,
  input [1022:0] block2_in_hi,
  input [7:0] block2_sel,
  input [3:0] block3_code_hi,
  input [3:0] block4_in_hi,
  input [1:0] block5_in_hi,
  input [97:0] block6_in_hi,
  input [4:0] block7_in_hi,
  output block6_out_xor,
  output block7_done
);

  wire block1_f;
  wire [3:0] block2_out;
  wire [3:0] block3_out;
  wire block3_valid;
  wire [2:0] block4_pos;
  wire [1:0] block5_out;

  ref_block1 u1 (
    .x3(block1_x3),
    .x2(block1_x2),
    .x1(block1_x1),
    .f(block1_f)
  );

  ref_block2 u2 (
    .in(~{block2_in_hi, block1_f}),
    .sel(block2_sel),
    .out(block2_out)
  );

  ref_block3 u3 (
    .code({block3_code_hi, block2_out}),
    .out(block3_out),
    .valid(block3_valid)
  );

  ref_block4 u4 (
    .in({block4_in_hi, block3_out}),
    .pos(block4_pos)
  );

  ref_block5 u5 (
    .in({block5_in_hi, block3_valid}),
    .out(block5_out)
  );

  ref_block6 u6 (
    .in({block6_in_hi, block5_out}),
    .out_and(),
    .out_or(),
    .out_xor(block6_out_xor)
  );

  ref_block7 u7 (
    .clk(clk),
    .reset(reset),
    .in({block7_in_hi, block4_pos}),
    .done(block7_done)
  );

endmodule
