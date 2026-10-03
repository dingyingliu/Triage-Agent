`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_in;
  logic [14:0] block2_a_hi;
  logic [15:0] block2_b;
  logic [14:0] block2_c_hi;
  logic [15:0] block2_d;
  logic [14:0] block2_e_hi;
  logic [14:0] block2_f_hi;
  logic [15:0] block2_g;
  logic [14:0] block2_h_hi;
  logic [14:0] block2_i_hi;
  logic [3:0] block2_sel;
  logic [83:0] block3_in_hi;
  logic block6_ground;
  wire block6_walk_left;
  wire block6_walk_right;
  wire block8_out;

  // expected outputs {block6_walk_left, block6_walk_right, block8_out}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [11:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [11:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block6_walk_left = 0, errortime_block6_walk_left = 0;
  int errors_block6_walk_right = 0, errortime_block6_walk_right = 0;
  int errors_block8_out = 0, errortime_block8_out = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block2_a_hi(block2_a_hi),
    .block2_b(block2_b),
    .block2_c_hi(block2_c_hi),
    .block2_d(block2_d),
    .block2_e_hi(block2_e_hi),
    .block2_f_hi(block2_f_hi),
    .block2_g(block2_g),
    .block2_h_hi(block2_h_hi),
    .block2_i_hi(block2_i_hi),
    .block2_sel(block2_sel),
    .block3_in_hi(block3_in_hi),
    .block6_ground(block6_ground),
    .block6_walk_left(block6_walk_left),
    .block6_walk_right(block6_walk_right),
    .block8_out(block8_out)
  );

  initial begin
    reset = 1;
    block1_in = 0;
    block2_a_hi = 0;
    block2_b = 0;
    block2_c_hi = 0;
    block2_d = 0;
    block2_e_hi = 0;
    block2_f_hi = 0;
    block2_g = 0;
    block2_h_hi = 0;
    block2_i_hi = 0;
    block2_sel = 0;
    block3_in_hi = 0;
    block6_ground = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in = $random;
      block2_a_hi = $random;
      block2_b = $random;
      block2_c_hi = $random;
      block2_d = $random;
      block2_e_hi = $random;
      block2_f_hi = $random;
      block2_g = $random;
      block2_h_hi = $random;
      block2_i_hi = $random;
      block2_sel = $random;
      block3_in_hi = {$random, $random, $random};
      block6_ground = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block6_walk_left}, {3'b0, block6_walk_right}, {3'b0, block8_out}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_in=%h, block2_a_hi=%h, block2_b=%h, block2_c_hi=%h, block2_d=%h, block2_e_hi=%h, block2_f_hi=%h, block2_g=%h, block2_h_hi=%h, block2_i_hi=%h, block2_sel=%h, block3_in_hi=%h, block6_ground=%h. Got block6_walk_left=%h, block6_walk_right=%h, block8_out=%h. Expected block6_walk_left=%h, block6_walk_right=%h, block8_out=%h.", $time, reset, block1_in, block2_a_hi, block2_b, block2_c_hi, block2_d, block2_e_hi, block2_f_hi, block2_g, block2_h_hi, block2_i_hi, block2_sel, block3_in_hi, block6_ground, block6_walk_left, block6_walk_right, block8_out, exp_now[8], exp_now[4], exp_now[0]);
      end
    end
    if (exp_now[8] !== (exp_now[8] ^ block6_walk_left ^ exp_now[8])) begin
      if (errors_block6_walk_left == 0) errortime_block6_walk_left = $time;
      errors_block6_walk_left++;
    end
    if (exp_now[4] !== (exp_now[4] ^ block6_walk_right ^ exp_now[4])) begin
      if (errors_block6_walk_right == 0) errortime_block6_walk_right = $time;
      errors_block6_walk_right++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block8_out ^ exp_now[0])) begin
      if (errors_block8_out == 0) errortime_block8_out = $time;
      errors_block8_out++;
    end
    clocks++;
  end

  final begin
    if (errors_block6_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_walk_left", errors_block6_walk_left, errortime_block6_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block6_walk_left");
    if (errors_block6_walk_right) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_walk_right", errors_block6_walk_right, errortime_block6_walk_right);
    else $display("Hint: Output '%s' has no mismatches.", "block6_walk_right");
    if (errors_block8_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out", errors_block8_out, errortime_block8_out);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out");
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
