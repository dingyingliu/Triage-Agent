`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_bump_left;
  logic block1_bump_right;
  logic block1_ground;
  logic block1_dig;
  logic [1023:0] block2_in;
  logic [6:0] block2_sel_hi;
  logic [6:0] block3_a_hi;
  logic [6:0] block3_b_hi;
  logic [7:0] block3_c;
  logic [7:0] block3_d;
  logic block4_train_taken;
  logic [27:0] block4_train_history_hi;
  logic block5_a;
  logic block6_too_cold;
  logic block6_fan_on;
  wire block6_heater;
  wire block6_aircon;
  wire block6_fan;

  // expected outputs {block6_heater, block6_aircon, block6_fan}, one word per sample (both clock edges)
  logic [2:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [2:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block6_heater = 0, errortime_block6_heater = 0;
  int errors_block6_aircon = 0, errortime_block6_aircon = 0;
  int errors_block6_fan = 0, errortime_block6_fan = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_bump_left(block1_bump_left),
    .block1_bump_right(block1_bump_right),
    .block1_ground(block1_ground),
    .block1_dig(block1_dig),
    .block2_in(block2_in),
    .block2_sel_hi(block2_sel_hi),
    .block3_a_hi(block3_a_hi),
    .block3_b_hi(block3_b_hi),
    .block3_c(block3_c),
    .block3_d(block3_d),
    .block4_train_taken(block4_train_taken),
    .block4_train_history_hi(block4_train_history_hi),
    .block5_a(block5_a),
    .block6_too_cold(block6_too_cold),
    .block6_fan_on(block6_fan_on),
    .block6_heater(block6_heater),
    .block6_aircon(block6_aircon),
    .block6_fan(block6_fan)
  );

  initial begin
    reset = 1;
    block1_bump_left = 0;
    block1_bump_right = 0;
    block1_ground = 0;
    block1_dig = 0;
    block2_in = 0;
    block2_sel_hi = 0;
    block3_a_hi = 0;
    block3_b_hi = 0;
    block3_c = 0;
    block3_d = 0;
    block4_train_taken = 0;
    block4_train_history_hi = 0;
    block5_a = 0;
    block6_too_cold = 0;
    block6_fan_on = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_bump_left = $random;
      block1_bump_right = $random;
      block1_ground = $random;
      block1_dig = $random;
      block2_in = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block2_sel_hi = $random;
      block3_a_hi = $random;
      block3_b_hi = $random;
      block3_c = $random;
      block3_d = $random;
      block4_train_taken = $random;
      block4_train_history_hi = $random;
      block5_a = $random;
      block6_too_cold = $random;
      block6_fan_on = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {block6_heater, block6_aircon, block6_fan};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_bump_left=%h, block1_bump_right=%h, block1_ground=%h, block1_dig=%h, block2_in=%h, block2_sel_hi=%h, block3_a_hi=%h, block3_b_hi=%h, block3_c=%h, block3_d=%h, block4_train_taken=%h, block4_train_history_hi=%h, block5_a=%h, block6_too_cold=%h, block6_fan_on=%h. Got block6_heater=%h, block6_aircon=%h, block6_fan=%h. Expected block6_heater=%h, block6_aircon=%h, block6_fan=%h.", $time, reset, block1_bump_left, block1_bump_right, block1_ground, block1_dig, block2_in, block2_sel_hi, block3_a_hi, block3_b_hi, block3_c, block3_d, block4_train_taken, block4_train_history_hi, block5_a, block6_too_cold, block6_fan_on, block6_heater, block6_aircon, block6_fan, exp_now[2], exp_now[1], exp_now[0]);
      end
    end
    if (exp_now[2] !== (exp_now[2] ^ block6_heater ^ exp_now[2])) begin
      if (errors_block6_heater == 0) errortime_block6_heater = $time;
      errors_block6_heater++;
    end
    if (exp_now[1] !== (exp_now[1] ^ block6_aircon ^ exp_now[1])) begin
      if (errors_block6_aircon == 0) errortime_block6_aircon = $time;
      errors_block6_aircon++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block6_fan ^ exp_now[0])) begin
      if (errors_block6_fan == 0) errortime_block6_fan = $time;
      errors_block6_fan++;
    end
    clocks++;
  end

  final begin
    if (errors_block6_heater) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_heater", errors_block6_heater, errortime_block6_heater);
    else $display("Hint: Output '%s' has no mismatches.", "block6_heater");
    if (errors_block6_aircon) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_aircon", errors_block6_aircon, errortime_block6_aircon);
    else $display("Hint: Output '%s' has no mismatches.", "block6_aircon");
    if (errors_block6_fan) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_fan", errors_block6_fan, errortime_block6_fan);
    else $display("Hint: Output '%s' has no mismatches.", "block6_fan");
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
