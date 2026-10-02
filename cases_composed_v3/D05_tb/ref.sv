module ref_block1 (
  input clk,
  input in,
  input areset,
  output out
);

  reg [1:0] cur;
  wire [1:0] nxt;

  assign nxt = {cur, in} == 3'b000 ? 2'd0 :
               {cur, in} == 3'b001 ? 2'd1 :
               {cur, in} == 3'b010 ? 2'd2 :
               {cur, in} == 3'b011 ? 2'd1 :
               {cur, in} == 3'b100 ? 2'd0 :
               {cur, in} == 3'b101 ? 2'd3 :
               {cur, in} == 3'b110 ? 2'd2 :
                                     2'd1;

  always @(posedge clk or posedge areset) begin
    if (areset)
      cur <= 2'd0;
    else
      cur <= nxt;
  end

  assign out = &cur;

endmodule

module ref_block2 (
  input clk,
  input reset,
  output reg [3:0] q
);

  wire [3:0] nxt = reset ? 4'd0 : (q + 4'd1);

  always @(posedge clk)
    q <= nxt;

endmodule

module ref_block3 (
  input [7:0] code,
  output [3:0] out,
  output valid
);

  reg [4:0] res;

  assign {valid, out} = res;

  always @(*) begin
    case (code)
      8'h45:   res = 5'b1_0000;
      8'h16:   res = 5'b1_0001;
      8'h1e:   res = 5'b1_0010;
      8'h26:   res = 5'b1_0011;
      8'h25:   res = 5'b1_0100;
      8'h2e:   res = 5'b1_0101;
      8'h36:   res = 5'b1_0110;
      8'h3d:   res = 5'b1_0111;
      8'h3e:   res = 5'b1_1000;
      8'h46:   res = 5'b1_1001;
      default: res = 5'b0_0000;
    endcase
  end

endmodule

module ref_block4 (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  wire [6:0] ones_count;
  integer idx;
  reg [6:0] acc;

  always @* begin
    acc = 7'd0;
    for (idx = 0; idx < 100; idx = idx + 1)
      acc = acc + {6'd0, in[idx]};
  end

  assign ones_count = acc;

  assign out_and = (ones_count == 7'd100);
  assign out_or  = (ones_count != 7'd0);
  assign out_xor = ones_count[0];

endmodule

module ref_block5 (
  input [3:0] x,
  output logic f
);

  localparam logic [15:0] TBL = 16'hD073;

  assign f = TBL[x];

endmodule

module ref_block6 (
  input clk,
  input [7:0] in,
  input reset,
  output done
);

  reg [3:0] oh;

  wire start = in[3];

  wire [3:0] nxt = {
    oh[2],
    oh[1],
    (oh[0] | oh[3]) & start,
    ((oh[0] | oh[3]) & ~start)
  };

  always @(posedge clk) begin
    if (reset) oh <= 4'b0001;
    else oh <= {nxt[3], nxt[2], nxt[1], nxt[0]};
  end

  assign done = oh[3];

endmodule

module ref_block7 (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [7:0] total;
  wire carry_unused;
  assign {carry_unused, total} = {1'b0, a} + {1'b0, b};
  assign s = total;
  assign overflow = (a[7] & b[7] & ~total[7]) | (~a[7] & ~b[7] & total[7]);

endmodule

module ref_block8 (
  input a,
  input b,
  input c,
  input d,
  output out
);
  assign out = a ^ b ^ c ^ d;
endmodule

module ref_block9 (
  input clk,
  input j,
  input k,
  output reg Q
);

  always @(posedge clk) begin
    case ({j, k})
      2'b00: Q <= Q;
      2'b01: Q <= 1'b0;
      2'b10: Q <= 1'b1;
      2'b11: Q <= ~Q;
    endcase
  end

endmodule

module ref_block10 (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  input ground,
  input dig,
  output walk_left,
  output walk_right,
  output aaah,
  output digging
);

  logic dir = 1'b0;
  logic [1:0] mode = 2'd0;

  logic nd;
  logic [1:0] nm;

  always_comb begin
    nd = dir;
    nm = mode;
    case (mode)
      2'd0: begin
        if (!ground) nm = 2'd1;
        else if (!dig) nm = 2'd2;
        else if (dir ? bump_right : bump_left) begin
          nd = ~dir;
        end
      end
      2'd1: begin
        if (ground) nm = 2'd0;
      end
      default: begin
        if (!ground) nm = 2'd1;
      end
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset) begin
      dir <= 1'b0;
      mode <= 2'd0;
    end else begin
      dir <= nd;
      mode <= nm;
    end
  end

  assign walk_left = (mode == 2'd0) & ~dir;
  assign walk_right = (mode == 2'd0) & dir;
  assign aaah = (mode == 2'd1);
  assign digging = (mode == 2'd2);

endmodule

module RefModule (
  input clk,
  input reset,
  input block1_in,
  input [3:0] block3_code_hi,
  input [98:0] block4_in_hi,
  input [2:0] block5_x_hi,
  input [3:0] block6_in_hi,
  input [7:0] block7_a,
  input [6:0] block7_b_hi,
  input block8_a,
  input block8_c,
  input block8_d,
  input block9_j,
  input block10_bump_right,
  output block9_Q,
  output block10_walk_left,
  output block10_walk_right,
  output block10_aaah,
  output block10_digging
);

  wire block1_out;
  wire [3:0] block2_q;
  wire [3:0] block3_out;
  wire block3_valid;
  wire block4_out_xor;
  wire block5_f;
  wire block6_done;
  wire [7:0] block7_s;
  wire block7_overflow;
  wire block8_out;

  ref_block1 u1 (
    .clk(clk),
    .areset(reset),
    .in(block1_in),
    .out(block1_out)
  );

  ref_block2 u2 (
    .clk(clk),
    .reset(reset),
    .q(block2_q)
  );

  ref_block3 u3 (
    .code({block3_code_hi, block2_q}),
    .out(block3_out),
    .valid(block3_valid)
  );

  ref_block4 u4 (
    .in({block4_in_hi, block3_valid}),
    .out_and(),
    .out_or(),
    .out_xor(block4_out_xor)
  );

  ref_block5 u5 (
    .x({block5_x_hi, block4_out_xor}),
    .f(block5_f)
  );

  ref_block6 u6 (
    .clk(clk),
    .reset(reset),
    .in({block6_in_hi, block3_out}),
    .done(block6_done)
  );

  ref_block7 u7 (
    .a(block7_a),
    .b({block7_b_hi, block6_done}),
    .s(block7_s),
    .overflow(block7_overflow)
  );

  ref_block8 u8 (
    .a(block8_a),
    .b(block7_overflow),
    .c(block8_c),
    .d(block8_d),
    .out(block8_out)
  );

  ref_block9 u9 (
    .clk(clk),
    .j(block9_j),
    .k(block8_out),
    .Q(block9_Q)
  );

  ref_block10 u10 (
    .clk(clk),
    .areset(reset),
    .bump_left(block7_s[0]),
    .bump_right(block10_bump_right),
    .ground(block5_f),
    .dig(block1_out),
    .walk_left(block10_walk_left),
    .walk_right(block10_walk_right),
    .aaah(block10_aaah),
    .digging(block10_digging)
  );

endmodule
