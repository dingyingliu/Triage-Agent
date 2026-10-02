`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_load;
  logic [511:0] block1_data;
  logic block3_bump_right;
  logic block3_ground;
  logic [253:0] block4_in_hi;
  logic block9_x1;
  logic block10_bump_left;
  logic block11_load;
  logic block11_ena_hi;
  logic [98:0] block11_data_hi;
  wire block10_walk_left;
  wire block10_digging;
  wire [99:0] block11_q;

  // expected outputs {block10_walk_left, block10_digging, block11_q}, one word per sample (both clock edges)
  logic [101:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [101:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block10_walk_left = 0, errortime_block10_walk_left = 0;
  int errors_block10_digging = 0, errortime_block10_digging = 0;
  int errors_block11_q = 0, errortime_block11_q = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_load(block1_load),
    .block1_data(block1_data),
    .block3_bump_right(block3_bump_right),
    .block3_ground(block3_ground),
    .block4_in_hi(block4_in_hi),
    .block9_x1(block9_x1),
    .block10_bump_left(block10_bump_left),
    .block11_load(block11_load),
    .block11_ena_hi(block11_ena_hi),
    .block11_data_hi(block11_data_hi),
    .block10_walk_left(block10_walk_left),
    .block10_digging(block10_digging),
    .block11_q(block11_q)
  );

  initial begin
    reset = 1;
    block1_load = 0;
    block1_data = 0;
    block3_bump_right = 0;
    block3_ground = 0;
    block4_in_hi = 0;
    block9_x1 = 0;
    block10_bump_left = 0;
    block11_load = 0;
    block11_ena_hi = 0;
    block11_data_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_load = $random;
      block1_data = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block3_bump_right = $random;
      block3_ground = $random;
      block4_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random};
      block9_x1 = $random;
      block10_bump_left = $random;
      block11_load = $random;
      block11_ena_hi = $random;
      block11_data_hi = {$random, $random, $random, $random};
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {block10_walk_left, block10_digging, block11_q};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_load=%h, block1_data=%h, block3_bump_right=%h, block3_ground=%h, block4_in_hi=%h, block9_x1=%h, block10_bump_left=%h, block11_load=%h, block11_ena_hi=%h, block11_data_hi=%h. Got block10_walk_left=%h, block10_digging=%h, block11_q=%h. Expected block10_walk_left=%h, block10_digging=%h, block11_q=%h.", $time, reset, block1_load, block1_data, block3_bump_right, block3_ground, block4_in_hi, block9_x1, block10_bump_left, block11_load, block11_ena_hi, block11_data_hi, block10_walk_left, block10_digging, block11_q, exp_now[101], exp_now[100], exp_now[99:0]);
      end
    end
    if (exp_now[101] !== (exp_now[101] ^ block10_walk_left ^ exp_now[101])) begin
      if (errors_block10_walk_left == 0) errortime_block10_walk_left = $time;
      errors_block10_walk_left++;
    end
    if (exp_now[100] !== (exp_now[100] ^ block10_digging ^ exp_now[100])) begin
      if (errors_block10_digging == 0) errortime_block10_digging = $time;
      errors_block10_digging++;
    end
    if (exp_now[99:0] !== (exp_now[99:0] ^ block11_q ^ exp_now[99:0])) begin
      if (errors_block11_q == 0) errortime_block11_q = $time;
      errors_block11_q++;
    end
    clocks++;
  end

  final begin
    if (errors_block10_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block10_walk_left", errors_block10_walk_left, errortime_block10_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block10_walk_left");
    if (errors_block10_digging) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block10_digging", errors_block10_digging, errortime_block10_digging);
    else $display("Hint: Output '%s' has no mismatches.", "block10_digging");
    if (errors_block11_q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block11_q", errors_block11_q, errortime_block11_q);
    else $display("Hint: Output '%s' has no mismatches.", "block11_q");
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
