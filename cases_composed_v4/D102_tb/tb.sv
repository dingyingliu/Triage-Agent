`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [15:0] block1_a;
  logic [15:0] block1_b;
  logic [15:0] block1_c;
  logic [15:0] block1_d;
  logic [15:0] block1_e;
  logic [15:0] block1_f;
  logic [15:0] block1_g;
  logic [15:0] block1_h;
  logic [15:0] block1_i;
  logic [3:0] block1_sel;
  logic block2_dig;
  logic [98:0] block3_in_hi;
  logic [7:0] block4_a;
  logic [6:0] block4_b_hi;
  logic block5_y;
  logic [1:0] block7_a_hi;
  logic block9_a;
  logic block9_b;
  logic block9_c;
  wire block2_walk_left;
  wire block2_digging;
  wire [7:0] block6_out;
  wire [15:0] block7_q;
  wire [3:0] block8_q;
  wire block9_out;

  // expected outputs {block2_walk_left, block2_digging, block6_out, block7_q, block8_q, block9_out}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [39:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [39:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block2_walk_left = 0, errortime_block2_walk_left = 0;
  int errors_block2_digging = 0, errortime_block2_digging = 0;
  int errors_block6_out = 0, errortime_block6_out = 0;
  int errors_block7_q = 0, errortime_block7_q = 0;
  int errors_block8_q = 0, errortime_block8_q = 0;
  int errors_block9_out = 0, errortime_block9_out = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block1_c(block1_c),
    .block1_d(block1_d),
    .block1_e(block1_e),
    .block1_f(block1_f),
    .block1_g(block1_g),
    .block1_h(block1_h),
    .block1_i(block1_i),
    .block1_sel(block1_sel),
    .block2_dig(block2_dig),
    .block3_in_hi(block3_in_hi),
    .block4_a(block4_a),
    .block4_b_hi(block4_b_hi),
    .block5_y(block5_y),
    .block7_a_hi(block7_a_hi),
    .block9_a(block9_a),
    .block9_b(block9_b),
    .block9_c(block9_c),
    .block2_walk_left(block2_walk_left),
    .block2_digging(block2_digging),
    .block6_out(block6_out),
    .block7_q(block7_q),
    .block8_q(block8_q),
    .block9_out(block9_out)
  );

  initial begin
    reset = 1;
    block1_a = 0;
    block1_b = 0;
    block1_c = 0;
    block1_d = 0;
    block1_e = 0;
    block1_f = 0;
    block1_g = 0;
    block1_h = 0;
    block1_i = 0;
    block1_sel = 0;
    block2_dig = 0;
    block3_in_hi = 0;
    block4_a = 0;
    block4_b_hi = 0;
    block5_y = 0;
    block7_a_hi = 0;
    block9_a = 0;
    block9_b = 0;
    block9_c = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_a = $random;
      block1_b = $random;
      block1_c = $random;
      block1_d = $random;
      block1_e = $random;
      block1_f = $random;
      block1_g = $random;
      block1_h = $random;
      block1_i = $random;
      block1_sel = $random;
      block2_dig = $random;
      block3_in_hi = {$random, $random, $random, $random};
      block4_a = $random;
      block4_b_hi = $random;
      block5_y = $random;
      block7_a_hi = $random;
      block9_a = $random;
      block9_b = $random;
      block9_c = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block2_walk_left}, {3'b0, block2_digging}, block6_out, block7_q, block8_q, {3'b0, block9_out}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_a=%h, block1_b=%h, block1_c=%h, block1_d=%h, block1_e=%h, block1_f=%h, block1_g=%h, block1_h=%h, block1_i=%h, block1_sel=%h, block2_dig=%h, block3_in_hi=%h, block4_a=%h, block4_b_hi=%h, block5_y=%h, block7_a_hi=%h, block9_a=%h, block9_b=%h, block9_c=%h. Got block2_walk_left=%h, block2_digging=%h, block6_out=%h, block7_q=%h, block8_q=%h, block9_out=%h. Expected block2_walk_left=%h, block2_digging=%h, block6_out=%h, block7_q=%h, block8_q=%h, block9_out=%h.", $time, reset, block1_a, block1_b, block1_c, block1_d, block1_e, block1_f, block1_g, block1_h, block1_i, block1_sel, block2_dig, block3_in_hi, block4_a, block4_b_hi, block5_y, block7_a_hi, block9_a, block9_b, block9_c, block2_walk_left, block2_digging, block6_out, block7_q, block8_q, block9_out, exp_now[36], exp_now[32], exp_now[31:24], exp_now[23:8], exp_now[7:4], exp_now[0]);
      end
    end
    if (exp_now[36] !== (exp_now[36] ^ block2_walk_left ^ exp_now[36])) begin
      if (errors_block2_walk_left == 0) errortime_block2_walk_left = $time;
      errors_block2_walk_left++;
    end
    if (exp_now[32] !== (exp_now[32] ^ block2_digging ^ exp_now[32])) begin
      if (errors_block2_digging == 0) errortime_block2_digging = $time;
      errors_block2_digging++;
    end
    if (exp_now[31:24] !== (exp_now[31:24] ^ block6_out ^ exp_now[31:24])) begin
      if (errors_block6_out == 0) errortime_block6_out = $time;
      errors_block6_out++;
    end
    if (exp_now[23:8] !== (exp_now[23:8] ^ block7_q ^ exp_now[23:8])) begin
      if (errors_block7_q == 0) errortime_block7_q = $time;
      errors_block7_q++;
    end
    if (exp_now[7:4] !== (exp_now[7:4] ^ block8_q ^ exp_now[7:4])) begin
      if (errors_block8_q == 0) errortime_block8_q = $time;
      errors_block8_q++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block9_out ^ exp_now[0])) begin
      if (errors_block9_out == 0) errortime_block9_out = $time;
      errors_block9_out++;
    end
    clocks++;
  end

  final begin
    if (errors_block2_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block2_walk_left", errors_block2_walk_left, errortime_block2_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block2_walk_left");
    if (errors_block2_digging) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block2_digging", errors_block2_digging, errortime_block2_digging);
    else $display("Hint: Output '%s' has no mismatches.", "block2_digging");
    if (errors_block6_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_out", errors_block6_out, errortime_block6_out);
    else $display("Hint: Output '%s' has no mismatches.", "block6_out");
    if (errors_block7_q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_q", errors_block7_q, errortime_block7_q);
    else $display("Hint: Output '%s' has no mismatches.", "block7_q");
    if (errors_block8_q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_q", errors_block8_q, errortime_block8_q);
    else $display("Hint: Output '%s' has no mismatches.", "block8_q");
    if (errors_block9_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_out", errors_block9_out, errortime_block9_out);
    else $display("Hint: Output '%s' has no mismatches.", "block9_out");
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
