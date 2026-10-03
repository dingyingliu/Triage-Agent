`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [2:0] block1_in;
  logic [13:0] block2_a_hi;
  logic [13:0] block2_b_hi;
  logic [15:0] block2_c;
  logic [15:0] block2_d;
  logic [13:0] block2_e_hi;
  logic [13:0] block2_f_hi;
  logic [15:0] block2_g;
  logic [13:0] block2_h_hi;
  logic [15:0] block2_i;
  logic [3:0] block2_sel;
  logic [15:0] block3_in_hi;
  logic [6:0] block6_in_hi;
  logic block7_ground;
  logic block7_dig;
  logic [6:0] block9_in_hi;
  logic block11_in2;
  logic [6:0] block12_in_hi;
  wire block5_out_nand;
  wire block5_out_xnor;
  wire block5_out_anotb;
  wire block7_walk_left;
  wire [7:0] block12_out;

  // expected outputs {block5_out_nand, block5_out_xnor, block5_out_anotb, block7_walk_left, block12_out}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [23:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [23:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block5_out_nand = 0, errortime_block5_out_nand = 0;
  int errors_block5_out_xnor = 0, errortime_block5_out_xnor = 0;
  int errors_block5_out_anotb = 0, errortime_block5_out_anotb = 0;
  int errors_block7_walk_left = 0, errortime_block7_walk_left = 0;
  int errors_block12_out = 0, errortime_block12_out = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block2_a_hi(block2_a_hi),
    .block2_b_hi(block2_b_hi),
    .block2_c(block2_c),
    .block2_d(block2_d),
    .block2_e_hi(block2_e_hi),
    .block2_f_hi(block2_f_hi),
    .block2_g(block2_g),
    .block2_h_hi(block2_h_hi),
    .block2_i(block2_i),
    .block2_sel(block2_sel),
    .block3_in_hi(block3_in_hi),
    .block6_in_hi(block6_in_hi),
    .block7_ground(block7_ground),
    .block7_dig(block7_dig),
    .block9_in_hi(block9_in_hi),
    .block11_in2(block11_in2),
    .block12_in_hi(block12_in_hi),
    .block5_out_nand(block5_out_nand),
    .block5_out_xnor(block5_out_xnor),
    .block5_out_anotb(block5_out_anotb),
    .block7_walk_left(block7_walk_left),
    .block12_out(block12_out)
  );

  initial begin
    reset = 1;
    block1_in = 0;
    block2_a_hi = 0;
    block2_b_hi = 0;
    block2_c = 0;
    block2_d = 0;
    block2_e_hi = 0;
    block2_f_hi = 0;
    block2_g = 0;
    block2_h_hi = 0;
    block2_i = 0;
    block2_sel = 0;
    block3_in_hi = 0;
    block6_in_hi = 0;
    block7_ground = 0;
    block7_dig = 0;
    block9_in_hi = 0;
    block11_in2 = 0;
    block12_in_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in = $random;
      block2_a_hi = $random;
      block2_b_hi = $random;
      block2_c = $random;
      block2_d = $random;
      block2_e_hi = $random;
      block2_f_hi = $random;
      block2_g = $random;
      block2_h_hi = $random;
      block2_i = $random;
      block2_sel = $random;
      block3_in_hi = $random;
      block6_in_hi = $random;
      block7_ground = $random;
      block7_dig = $random;
      block9_in_hi = $random;
      block11_in2 = $random;
      block12_in_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block5_out_nand}, {3'b0, block5_out_xnor}, {3'b0, block5_out_anotb}, {3'b0, block7_walk_left}, block12_out};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_in=%h, block2_a_hi=%h, block2_b_hi=%h, block2_c=%h, block2_d=%h, block2_e_hi=%h, block2_f_hi=%h, block2_g=%h, block2_h_hi=%h, block2_i=%h, block2_sel=%h, block3_in_hi=%h, block6_in_hi=%h, block7_ground=%h, block7_dig=%h, block9_in_hi=%h, block11_in2=%h, block12_in_hi=%h. Got block5_out_nand=%h, block5_out_xnor=%h, block5_out_anotb=%h, block7_walk_left=%h, block12_out=%h. Expected block5_out_nand=%h, block5_out_xnor=%h, block5_out_anotb=%h, block7_walk_left=%h, block12_out=%h.", $time, reset, block1_in, block2_a_hi, block2_b_hi, block2_c, block2_d, block2_e_hi, block2_f_hi, block2_g, block2_h_hi, block2_i, block2_sel, block3_in_hi, block6_in_hi, block7_ground, block7_dig, block9_in_hi, block11_in2, block12_in_hi, block5_out_nand, block5_out_xnor, block5_out_anotb, block7_walk_left, block12_out, exp_now[20], exp_now[16], exp_now[12], exp_now[8], exp_now[7:0]);
      end
    end
    if (exp_now[20] !== (exp_now[20] ^ block5_out_nand ^ exp_now[20])) begin
      if (errors_block5_out_nand == 0) errortime_block5_out_nand = $time;
      errors_block5_out_nand++;
    end
    if (exp_now[16] !== (exp_now[16] ^ block5_out_xnor ^ exp_now[16])) begin
      if (errors_block5_out_xnor == 0) errortime_block5_out_xnor = $time;
      errors_block5_out_xnor++;
    end
    if (exp_now[12] !== (exp_now[12] ^ block5_out_anotb ^ exp_now[12])) begin
      if (errors_block5_out_anotb == 0) errortime_block5_out_anotb = $time;
      errors_block5_out_anotb++;
    end
    if (exp_now[8] !== (exp_now[8] ^ block7_walk_left ^ exp_now[8])) begin
      if (errors_block7_walk_left == 0) errortime_block7_walk_left = $time;
      errors_block7_walk_left++;
    end
    if (exp_now[7:0] !== (exp_now[7:0] ^ block12_out ^ exp_now[7:0])) begin
      if (errors_block12_out == 0) errortime_block12_out = $time;
      errors_block12_out++;
    end
    clocks++;
  end

  final begin
    if (errors_block5_out_nand) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_out_nand", errors_block5_out_nand, errortime_block5_out_nand);
    else $display("Hint: Output '%s' has no mismatches.", "block5_out_nand");
    if (errors_block5_out_xnor) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_out_xnor", errors_block5_out_xnor, errortime_block5_out_xnor);
    else $display("Hint: Output '%s' has no mismatches.", "block5_out_xnor");
    if (errors_block5_out_anotb) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_out_anotb", errors_block5_out_anotb, errortime_block5_out_anotb);
    else $display("Hint: Output '%s' has no mismatches.", "block5_out_anotb");
    if (errors_block7_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_walk_left", errors_block7_walk_left, errortime_block7_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block7_walk_left");
    if (errors_block12_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block12_out", errors_block12_out, errortime_block12_out);
    else $display("Hint: Output '%s' has no mismatches.", "block12_out");
    $display("Hint: Total mismatched samples is %1d out of %1d samples\n", errors, clocks);
    if (errors) $display("SIMULATION FAILED - %0d MISMATCHES DETECTED, FIRST AT TIME %0d", errors, errortime);
    else $display("SIMULATION PASSED");
    $display("Simulation finished at %0d ps", $time);
    $display("Mismatches: %1d in %1d samples", errors, clocks);
  end

  initial begin
    #1000000
    $display("TIMEOUT");
    $finish();
  end

endmodule
