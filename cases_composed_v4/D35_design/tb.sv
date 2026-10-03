`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_a;
  logic block1_b;
  logic block2_load;
  logic [510:0] block2_data_hi;
  logic [511:0] block3_data;
  logic block5_bump_right;
  logic block6_c;
  logic block6_d;
  logic [74:0] block7_in_hi;
  logic [1:0] block8_sel_hi;
  logic [3:0] block8_data4;
  logic [2:0] block8_data5_hi;
  logic block9_a;
  logic block9_c;
  logic block9_d;
  logic [6:0] block10_in_hi;
  logic block12_bump_left;
  logic block12_dig;
  wire block12_walk_left;
  wire block12_walk_right;
  wire block12_aaah;
  wire block12_digging;

  // expected outputs {block12_walk_left, block12_walk_right, block12_aaah, block12_digging}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [15:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [15:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block12_walk_left = 0, errortime_block12_walk_left = 0;
  int errors_block12_walk_right = 0, errortime_block12_walk_right = 0;
  int errors_block12_aaah = 0, errortime_block12_aaah = 0;
  int errors_block12_digging = 0, errortime_block12_digging = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block2_load(block2_load),
    .block2_data_hi(block2_data_hi),
    .block3_data(block3_data),
    .block5_bump_right(block5_bump_right),
    .block6_c(block6_c),
    .block6_d(block6_d),
    .block7_in_hi(block7_in_hi),
    .block8_sel_hi(block8_sel_hi),
    .block8_data4(block8_data4),
    .block8_data5_hi(block8_data5_hi),
    .block9_a(block9_a),
    .block9_c(block9_c),
    .block9_d(block9_d),
    .block10_in_hi(block10_in_hi),
    .block12_bump_left(block12_bump_left),
    .block12_dig(block12_dig),
    .block12_walk_left(block12_walk_left),
    .block12_walk_right(block12_walk_right),
    .block12_aaah(block12_aaah),
    .block12_digging(block12_digging)
  );

  initial begin
    reset = 1;
    block1_a = 0;
    block1_b = 0;
    block2_load = 0;
    block2_data_hi = 0;
    block3_data = 0;
    block5_bump_right = 0;
    block6_c = 0;
    block6_d = 0;
    block7_in_hi = 0;
    block8_sel_hi = 0;
    block8_data4 = 0;
    block8_data5_hi = 0;
    block9_a = 0;
    block9_c = 0;
    block9_d = 0;
    block10_in_hi = 0;
    block12_bump_left = 0;
    block12_dig = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_a = $random;
      block1_b = $random;
      block2_load = $random;
      block2_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block3_data = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block5_bump_right = $random;
      block6_c = $random;
      block6_d = $random;
      block7_in_hi = {$random, $random, $random};
      block8_sel_hi = $random;
      block8_data4 = $random;
      block8_data5_hi = $random;
      block9_a = $random;
      block9_c = $random;
      block9_d = $random;
      block10_in_hi = $random;
      block12_bump_left = $random;
      block12_dig = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block12_walk_left}, {3'b0, block12_walk_right}, {3'b0, block12_aaah}, {3'b0, block12_digging}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_a=%h, block1_b=%h, block2_load=%h, block2_data_hi=%h, block3_data=%h, block5_bump_right=%h, block6_c=%h, block6_d=%h, block7_in_hi=%h, block8_sel_hi=%h, block8_data4=%h, block8_data5_hi=%h, block9_a=%h, block9_c=%h, block9_d=%h, block10_in_hi=%h, block12_bump_left=%h, block12_dig=%h. Got block12_walk_left=%h, block12_walk_right=%h, block12_aaah=%h, block12_digging=%h. Expected block12_walk_left=%h, block12_walk_right=%h, block12_aaah=%h, block12_digging=%h.", $time, reset, block1_a, block1_b, block2_load, block2_data_hi, block3_data, block5_bump_right, block6_c, block6_d, block7_in_hi, block8_sel_hi, block8_data4, block8_data5_hi, block9_a, block9_c, block9_d, block10_in_hi, block12_bump_left, block12_dig, block12_walk_left, block12_walk_right, block12_aaah, block12_digging, exp_now[12], exp_now[8], exp_now[4], exp_now[0]);
      end
    end
    if (exp_now[12] !== (exp_now[12] ^ block12_walk_left ^ exp_now[12])) begin
      if (errors_block12_walk_left == 0) errortime_block12_walk_left = $time;
      errors_block12_walk_left++;
    end
    if (exp_now[8] !== (exp_now[8] ^ block12_walk_right ^ exp_now[8])) begin
      if (errors_block12_walk_right == 0) errortime_block12_walk_right = $time;
      errors_block12_walk_right++;
    end
    if (exp_now[4] !== (exp_now[4] ^ block12_aaah ^ exp_now[4])) begin
      if (errors_block12_aaah == 0) errortime_block12_aaah = $time;
      errors_block12_aaah++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block12_digging ^ exp_now[0])) begin
      if (errors_block12_digging == 0) errortime_block12_digging = $time;
      errors_block12_digging++;
    end
    clocks++;
  end

  final begin
    if (errors_block12_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block12_walk_left", errors_block12_walk_left, errortime_block12_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block12_walk_left");
    if (errors_block12_walk_right) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block12_walk_right", errors_block12_walk_right, errortime_block12_walk_right);
    else $display("Hint: Output '%s' has no mismatches.", "block12_walk_right");
    if (errors_block12_aaah) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block12_aaah", errors_block12_aaah, errortime_block12_aaah);
    else $display("Hint: Output '%s' has no mismatches.", "block12_aaah");
    if (errors_block12_digging) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block12_digging", errors_block12_digging, errortime_block12_digging);
    else $display("Hint: Output '%s' has no mismatches.", "block12_digging");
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
