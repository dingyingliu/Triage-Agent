`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_mode;
  logic block1_too_cold;
  logic block1_too_hot;
  logic block1_fan_on;
  logic [30:0] block2_in_hi;
  logic [1023:0] block4_in;
  logic [6:0] block4_sel_hi;
  logic [95:0] block5_in_hi;
  logic [98:0] block6_in_hi;
  logic block8_predict_valid;
  logic block8_train_mispredicted;
  logic [30:0] block8_train_history_hi;
  logic block9_d;
  wire block9_out;
  wire block9_out_n;

  // expected outputs {block9_out, block9_out_n}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [7:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [7:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block9_out = 0, errortime_block9_out = 0;
  int errors_block9_out_n = 0, errortime_block9_out_n = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_mode(block1_mode),
    .block1_too_cold(block1_too_cold),
    .block1_too_hot(block1_too_hot),
    .block1_fan_on(block1_fan_on),
    .block2_in_hi(block2_in_hi),
    .block4_in(block4_in),
    .block4_sel_hi(block4_sel_hi),
    .block5_in_hi(block5_in_hi),
    .block6_in_hi(block6_in_hi),
    .block8_predict_valid(block8_predict_valid),
    .block8_train_mispredicted(block8_train_mispredicted),
    .block8_train_history_hi(block8_train_history_hi),
    .block9_d(block9_d),
    .block9_out(block9_out),
    .block9_out_n(block9_out_n)
  );

  initial begin
    reset = 1;
    block1_mode = 0;
    block1_too_cold = 0;
    block1_too_hot = 0;
    block1_fan_on = 0;
    block2_in_hi = 0;
    block4_in = 0;
    block4_sel_hi = 0;
    block5_in_hi = 0;
    block6_in_hi = 0;
    block8_predict_valid = 0;
    block8_train_mispredicted = 0;
    block8_train_history_hi = 0;
    block9_d = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_mode = $random;
      block1_too_cold = $random;
      block1_too_hot = $random;
      block1_fan_on = $random;
      block2_in_hi = $random;
      block4_in = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block4_sel_hi = $random;
      block5_in_hi = {$random, $random, $random};
      block6_in_hi = {$random, $random, $random, $random};
      block8_predict_valid = $random;
      block8_train_mispredicted = $random;
      block8_train_history_hi = $random;
      block9_d = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block9_out}, {3'b0, block9_out_n}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_mode=%h, block1_too_cold=%h, block1_too_hot=%h, block1_fan_on=%h, block2_in_hi=%h, block4_in=%h, block4_sel_hi=%h, block5_in_hi=%h, block6_in_hi=%h, block8_predict_valid=%h, block8_train_mispredicted=%h, block8_train_history_hi=%h, block9_d=%h. Got block9_out=%h, block9_out_n=%h. Expected block9_out=%h, block9_out_n=%h.", $time, reset, block1_mode, block1_too_cold, block1_too_hot, block1_fan_on, block2_in_hi, block4_in, block4_sel_hi, block5_in_hi, block6_in_hi, block8_predict_valid, block8_train_mispredicted, block8_train_history_hi, block9_d, block9_out, block9_out_n, exp_now[4], exp_now[0]);
      end
    end
    if (exp_now[4] !== (exp_now[4] ^ block9_out ^ exp_now[4])) begin
      if (errors_block9_out == 0) errortime_block9_out = $time;
      errors_block9_out++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block9_out_n ^ exp_now[0])) begin
      if (errors_block9_out_n == 0) errortime_block9_out_n = $time;
      errors_block9_out_n++;
    end
    clocks++;
  end

  final begin
    if (errors_block9_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_out", errors_block9_out, errortime_block9_out);
    else $display("Hint: Output '%s' has no mismatches.", "block9_out");
    if (errors_block9_out_n) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_out_n", errors_block9_out_n, errortime_block9_out_n);
    else $display("Hint: Output '%s' has no mismatches.", "block9_out_n");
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
