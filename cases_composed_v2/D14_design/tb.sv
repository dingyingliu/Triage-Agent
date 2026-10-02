`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_predict_valid;
  logic block1_predict_taken;
  logic block1_train_mispredicted;
  logic block1_train_taken;
  logic [31:0] block1_train_history;
  logic block2_c;
  logic [6:0] block3_d_hi;
  logic [503:0] block5_data_hi;
  logic block7_bump_right;
  logic [2:0] block8_in_hi;
  logic block9_d;
  logic [2:0] block10_x_hi;
  logic [6:0] block11_a_hi;
  logic [7:0] block11_b;
  logic block12_k;
  wire block8_out_xor;
  wire block9_out;
  wire [7:0] block11_s;
  wire block11_overflow;
  wire block12_Q;

  // expected outputs {block8_out_xor, block9_out, block11_s, block11_overflow, block12_Q}, one word per sample (both clock edges)
  logic [11:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [11:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block8_out_xor = 0, errortime_block8_out_xor = 0;
  int errors_block9_out = 0, errortime_block9_out = 0;
  int errors_block11_s = 0, errortime_block11_s = 0;
  int errors_block11_overflow = 0, errortime_block11_overflow = 0;
  int errors_block12_Q = 0, errortime_block12_Q = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_predict_valid(block1_predict_valid),
    .block1_predict_taken(block1_predict_taken),
    .block1_train_mispredicted(block1_train_mispredicted),
    .block1_train_taken(block1_train_taken),
    .block1_train_history(block1_train_history),
    .block2_c(block2_c),
    .block3_d_hi(block3_d_hi),
    .block5_data_hi(block5_data_hi),
    .block7_bump_right(block7_bump_right),
    .block8_in_hi(block8_in_hi),
    .block9_d(block9_d),
    .block10_x_hi(block10_x_hi),
    .block11_a_hi(block11_a_hi),
    .block11_b(block11_b),
    .block12_k(block12_k),
    .block8_out_xor(block8_out_xor),
    .block9_out(block9_out),
    .block11_s(block11_s),
    .block11_overflow(block11_overflow),
    .block12_Q(block12_Q)
  );

  initial begin
    reset = 1;
    block1_predict_valid = 0;
    block1_predict_taken = 0;
    block1_train_mispredicted = 0;
    block1_train_taken = 0;
    block1_train_history = 0;
    block2_c = 0;
    block3_d_hi = 0;
    block5_data_hi = 0;
    block7_bump_right = 0;
    block8_in_hi = 0;
    block9_d = 0;
    block10_x_hi = 0;
    block11_a_hi = 0;
    block11_b = 0;
    block12_k = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_predict_valid = $random;
      block1_predict_taken = $random;
      block1_train_mispredicted = $random;
      block1_train_taken = $random;
      block1_train_history = $random;
      block2_c = $random;
      block3_d_hi = $random;
      block5_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block7_bump_right = $random;
      block8_in_hi = $random;
      block9_d = $random;
      block10_x_hi = $random;
      block11_a_hi = $random;
      block11_b = $random;
      block12_k = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {block8_out_xor, block9_out, block11_s, block11_overflow, block12_Q};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_predict_valid=%h, block1_predict_taken=%h, block1_train_mispredicted=%h, block1_train_taken=%h, block1_train_history=%h, block2_c=%h, block3_d_hi=%h, block5_data_hi=%h, block7_bump_right=%h, block8_in_hi=%h, block9_d=%h, block10_x_hi=%h, block11_a_hi=%h, block11_b=%h, block12_k=%h. Got block8_out_xor=%h, block9_out=%h, block11_s=%h, block11_overflow=%h, block12_Q=%h. Expected block8_out_xor=%h, block9_out=%h, block11_s=%h, block11_overflow=%h, block12_Q=%h.", $time, reset, block1_predict_valid, block1_predict_taken, block1_train_mispredicted, block1_train_taken, block1_train_history, block2_c, block3_d_hi, block5_data_hi, block7_bump_right, block8_in_hi, block9_d, block10_x_hi, block11_a_hi, block11_b, block12_k, block8_out_xor, block9_out, block11_s, block11_overflow, block12_Q, exp_now[11], exp_now[10], exp_now[9:2], exp_now[1], exp_now[0]);
      end
    end
    if (exp_now[11] !== (exp_now[11] ^ block8_out_xor ^ exp_now[11])) begin
      if (errors_block8_out_xor == 0) errortime_block8_out_xor = $time;
      errors_block8_out_xor++;
    end
    if (exp_now[10] !== (exp_now[10] ^ block9_out ^ exp_now[10])) begin
      if (errors_block9_out == 0) errortime_block9_out = $time;
      errors_block9_out++;
    end
    if (exp_now[9:2] !== (exp_now[9:2] ^ block11_s ^ exp_now[9:2])) begin
      if (errors_block11_s == 0) errortime_block11_s = $time;
      errors_block11_s++;
    end
    if (exp_now[1] !== (exp_now[1] ^ block11_overflow ^ exp_now[1])) begin
      if (errors_block11_overflow == 0) errortime_block11_overflow = $time;
      errors_block11_overflow++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block12_Q ^ exp_now[0])) begin
      if (errors_block12_Q == 0) errortime_block12_Q = $time;
      errors_block12_Q++;
    end
    clocks++;
  end

  final begin
    if (errors_block8_out_xor) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out_xor", errors_block8_out_xor, errortime_block8_out_xor);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out_xor");
    if (errors_block9_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_out", errors_block9_out, errortime_block9_out);
    else $display("Hint: Output '%s' has no mismatches.", "block9_out");
    if (errors_block11_s) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block11_s", errors_block11_s, errortime_block11_s);
    else $display("Hint: Output '%s' has no mismatches.", "block11_s");
    if (errors_block11_overflow) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block11_overflow", errors_block11_overflow, errortime_block11_overflow);
    else $display("Hint: Output '%s' has no mismatches.", "block11_overflow");
    if (errors_block12_Q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block12_Q", errors_block12_Q, errortime_block12_Q);
    else $display("Hint: Output '%s' has no mismatches.", "block12_Q");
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
