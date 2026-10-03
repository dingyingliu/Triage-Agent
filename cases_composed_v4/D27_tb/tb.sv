`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [3:0] block1_x;
  logic block2_x3;
  logic block2_x2;
  logic block3_a;
  logic [98:0] block5_in_hi;
  logic block6_predict_valid;
  logic block6_train_mispredicted;
  logic [30:0] block6_train_history_hi;
  logic block7_c;
  logic block8_bump_left;
  logic block8_dig;
  logic [6:0] block10_in_hi;
  logic [246:0] block11_in_hi;
  wire block8_walk_right;
  wire block8_aaah;
  wire block9_z;
  wire [7:0] block11_out;

  // expected outputs {block8_walk_right, block8_aaah, block9_z, block11_out}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [19:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [19:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block8_walk_right = 0, errortime_block8_walk_right = 0;
  int errors_block8_aaah = 0, errortime_block8_aaah = 0;
  int errors_block9_z = 0, errortime_block9_z = 0;
  int errors_block11_out = 0, errortime_block11_out = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_x(block1_x),
    .block2_x3(block2_x3),
    .block2_x2(block2_x2),
    .block3_a(block3_a),
    .block5_in_hi(block5_in_hi),
    .block6_predict_valid(block6_predict_valid),
    .block6_train_mispredicted(block6_train_mispredicted),
    .block6_train_history_hi(block6_train_history_hi),
    .block7_c(block7_c),
    .block8_bump_left(block8_bump_left),
    .block8_dig(block8_dig),
    .block10_in_hi(block10_in_hi),
    .block11_in_hi(block11_in_hi),
    .block8_walk_right(block8_walk_right),
    .block8_aaah(block8_aaah),
    .block9_z(block9_z),
    .block11_out(block11_out)
  );

  initial begin
    reset = 1;
    block1_x = 0;
    block2_x3 = 0;
    block2_x2 = 0;
    block3_a = 0;
    block5_in_hi = 0;
    block6_predict_valid = 0;
    block6_train_mispredicted = 0;
    block6_train_history_hi = 0;
    block7_c = 0;
    block8_bump_left = 0;
    block8_dig = 0;
    block10_in_hi = 0;
    block11_in_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_x = $random;
      block2_x3 = $random;
      block2_x2 = $random;
      block3_a = $random;
      block5_in_hi = {$random, $random, $random, $random};
      block6_predict_valid = $random;
      block6_train_mispredicted = $random;
      block6_train_history_hi = $random;
      block7_c = $random;
      block8_bump_left = $random;
      block8_dig = $random;
      block10_in_hi = $random;
      block11_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random};
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block8_walk_right}, {3'b0, block8_aaah}, {3'b0, block9_z}, block11_out};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_x=%h, block2_x3=%h, block2_x2=%h, block3_a=%h, block5_in_hi=%h, block6_predict_valid=%h, block6_train_mispredicted=%h, block6_train_history_hi=%h, block7_c=%h, block8_bump_left=%h, block8_dig=%h, block10_in_hi=%h, block11_in_hi=%h. Got block8_walk_right=%h, block8_aaah=%h, block9_z=%h, block11_out=%h. Expected block8_walk_right=%h, block8_aaah=%h, block9_z=%h, block11_out=%h.", $time, reset, block1_x, block2_x3, block2_x2, block3_a, block5_in_hi, block6_predict_valid, block6_train_mispredicted, block6_train_history_hi, block7_c, block8_bump_left, block8_dig, block10_in_hi, block11_in_hi, block8_walk_right, block8_aaah, block9_z, block11_out, exp_now[16], exp_now[12], exp_now[8], exp_now[7:0]);
      end
    end
    if (exp_now[16] !== (exp_now[16] ^ block8_walk_right ^ exp_now[16])) begin
      if (errors_block8_walk_right == 0) errortime_block8_walk_right = $time;
      errors_block8_walk_right++;
    end
    if (exp_now[12] !== (exp_now[12] ^ block8_aaah ^ exp_now[12])) begin
      if (errors_block8_aaah == 0) errortime_block8_aaah = $time;
      errors_block8_aaah++;
    end
    if (exp_now[8] !== (exp_now[8] ^ block9_z ^ exp_now[8])) begin
      if (errors_block9_z == 0) errortime_block9_z = $time;
      errors_block9_z++;
    end
    if (exp_now[7:0] !== (exp_now[7:0] ^ block11_out ^ exp_now[7:0])) begin
      if (errors_block11_out == 0) errortime_block11_out = $time;
      errors_block11_out++;
    end
    clocks++;
  end

  final begin
    if (errors_block8_walk_right) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_walk_right", errors_block8_walk_right, errortime_block8_walk_right);
    else $display("Hint: Output '%s' has no mismatches.", "block8_walk_right");
    if (errors_block8_aaah) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_aaah", errors_block8_aaah, errortime_block8_aaah);
    else $display("Hint: Output '%s' has no mismatches.", "block8_aaah");
    if (errors_block9_z) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_z", errors_block9_z, errortime_block9_z);
    else $display("Hint: Output '%s' has no mismatches.", "block9_z");
    if (errors_block11_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block11_out", errors_block11_out, errortime_block11_out);
    else $display("Hint: Output '%s' has no mismatches.", "block11_out");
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
