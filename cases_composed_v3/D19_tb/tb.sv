`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [1:0] block1_A;
  logic [1:0] block1_B;
  logic [15:0] block2_a;
  logic [14:0] block2_b_hi;
  logic [15:0] block2_c;
  logic [14:0] block2_d_hi;
  logic [14:0] block2_e_hi;
  logic [14:0] block2_f_hi;
  logic [15:0] block2_g;
  logic [14:0] block2_h_hi;
  logic [15:0] block2_i;
  logic [2:0] block2_sel_hi;
  logic block3_too_hot;
  logic block3_fan_on;
  logic [6:0] block4_in_hi;
  logic block5_p1a;
  logic block5_p1c;
  logic block6_in2;
  logic block7_predict_valid;
  logic block7_train_mispredicted;
  logic block7_train_taken;
  logic [30:0] block7_train_history_hi;
  logic block8_b;
  logic block8_cin;
  logic block9_dig;
  logic [98:0] block10_in_hi;
  wire block9_walk_left;
  wire block9_walk_right;
  wire block9_aaah;
  wire block10_out_xor;

  // expected outputs {block9_walk_left, block9_walk_right, block9_aaah, block10_out_xor}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [15:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [15:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block9_walk_left = 0, errortime_block9_walk_left = 0;
  int errors_block9_walk_right = 0, errortime_block9_walk_right = 0;
  int errors_block9_aaah = 0, errortime_block9_aaah = 0;
  int errors_block10_out_xor = 0, errortime_block10_out_xor = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_A(block1_A),
    .block1_B(block1_B),
    .block2_a(block2_a),
    .block2_b_hi(block2_b_hi),
    .block2_c(block2_c),
    .block2_d_hi(block2_d_hi),
    .block2_e_hi(block2_e_hi),
    .block2_f_hi(block2_f_hi),
    .block2_g(block2_g),
    .block2_h_hi(block2_h_hi),
    .block2_i(block2_i),
    .block2_sel_hi(block2_sel_hi),
    .block3_too_hot(block3_too_hot),
    .block3_fan_on(block3_fan_on),
    .block4_in_hi(block4_in_hi),
    .block5_p1a(block5_p1a),
    .block5_p1c(block5_p1c),
    .block6_in2(block6_in2),
    .block7_predict_valid(block7_predict_valid),
    .block7_train_mispredicted(block7_train_mispredicted),
    .block7_train_taken(block7_train_taken),
    .block7_train_history_hi(block7_train_history_hi),
    .block8_b(block8_b),
    .block8_cin(block8_cin),
    .block9_dig(block9_dig),
    .block10_in_hi(block10_in_hi),
    .block9_walk_left(block9_walk_left),
    .block9_walk_right(block9_walk_right),
    .block9_aaah(block9_aaah),
    .block10_out_xor(block10_out_xor)
  );

  initial begin
    reset = 1;
    block1_A = 0;
    block1_B = 0;
    block2_a = 0;
    block2_b_hi = 0;
    block2_c = 0;
    block2_d_hi = 0;
    block2_e_hi = 0;
    block2_f_hi = 0;
    block2_g = 0;
    block2_h_hi = 0;
    block2_i = 0;
    block2_sel_hi = 0;
    block3_too_hot = 0;
    block3_fan_on = 0;
    block4_in_hi = 0;
    block5_p1a = 0;
    block5_p1c = 0;
    block6_in2 = 0;
    block7_predict_valid = 0;
    block7_train_mispredicted = 0;
    block7_train_taken = 0;
    block7_train_history_hi = 0;
    block8_b = 0;
    block8_cin = 0;
    block9_dig = 0;
    block10_in_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_A = $random;
      block1_B = $random;
      block2_a = $random;
      block2_b_hi = $random;
      block2_c = $random;
      block2_d_hi = $random;
      block2_e_hi = $random;
      block2_f_hi = $random;
      block2_g = $random;
      block2_h_hi = $random;
      block2_i = $random;
      block2_sel_hi = $random;
      block3_too_hot = $random;
      block3_fan_on = $random;
      block4_in_hi = $random;
      block5_p1a = $random;
      block5_p1c = $random;
      block6_in2 = $random;
      block7_predict_valid = $random;
      block7_train_mispredicted = $random;
      block7_train_taken = $random;
      block7_train_history_hi = $random;
      block8_b = $random;
      block8_cin = $random;
      block9_dig = $random;
      block10_in_hi = {$random, $random, $random, $random};
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block9_walk_left}, {3'b0, block9_walk_right}, {3'b0, block9_aaah}, {3'b0, block10_out_xor}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_A=%h, block1_B=%h, block2_a=%h, block2_b_hi=%h, block2_c=%h, block2_d_hi=%h, block2_e_hi=%h, block2_f_hi=%h, block2_g=%h, block2_h_hi=%h, block2_i=%h, block2_sel_hi=%h, block3_too_hot=%h, block3_fan_on=%h, block4_in_hi=%h, block5_p1a=%h, block5_p1c=%h, block6_in2=%h, block7_predict_valid=%h, block7_train_mispredicted=%h, block7_train_taken=%h, block7_train_history_hi=%h, block8_b=%h, block8_cin=%h, block9_dig=%h, block10_in_hi=%h. Got block9_walk_left=%h, block9_walk_right=%h, block9_aaah=%h, block10_out_xor=%h. Expected block9_walk_left=%h, block9_walk_right=%h, block9_aaah=%h, block10_out_xor=%h.", $time, reset, block1_A, block1_B, block2_a, block2_b_hi, block2_c, block2_d_hi, block2_e_hi, block2_f_hi, block2_g, block2_h_hi, block2_i, block2_sel_hi, block3_too_hot, block3_fan_on, block4_in_hi, block5_p1a, block5_p1c, block6_in2, block7_predict_valid, block7_train_mispredicted, block7_train_taken, block7_train_history_hi, block8_b, block8_cin, block9_dig, block10_in_hi, block9_walk_left, block9_walk_right, block9_aaah, block10_out_xor, exp_now[12], exp_now[8], exp_now[4], exp_now[0]);
      end
    end
    if (exp_now[12] !== (exp_now[12] ^ block9_walk_left ^ exp_now[12])) begin
      if (errors_block9_walk_left == 0) errortime_block9_walk_left = $time;
      errors_block9_walk_left++;
    end
    if (exp_now[8] !== (exp_now[8] ^ block9_walk_right ^ exp_now[8])) begin
      if (errors_block9_walk_right == 0) errortime_block9_walk_right = $time;
      errors_block9_walk_right++;
    end
    if (exp_now[4] !== (exp_now[4] ^ block9_aaah ^ exp_now[4])) begin
      if (errors_block9_aaah == 0) errortime_block9_aaah = $time;
      errors_block9_aaah++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block10_out_xor ^ exp_now[0])) begin
      if (errors_block10_out_xor == 0) errortime_block10_out_xor = $time;
      errors_block10_out_xor++;
    end
    clocks++;
  end

  final begin
    if (errors_block9_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_walk_left", errors_block9_walk_left, errortime_block9_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block9_walk_left");
    if (errors_block9_walk_right) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_walk_right", errors_block9_walk_right, errortime_block9_walk_right);
    else $display("Hint: Output '%s' has no mismatches.", "block9_walk_right");
    if (errors_block9_aaah) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_aaah", errors_block9_aaah, errortime_block9_aaah);
    else $display("Hint: Output '%s' has no mismatches.", "block9_aaah");
    if (errors_block10_out_xor) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block10_out_xor", errors_block10_out_xor, errortime_block10_out_xor);
    else $display("Hint: Output '%s' has no mismatches.", "block10_out_xor");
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
