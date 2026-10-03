`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_bump_left;
  logic block1_bump_right;
  logic [6:0] block2_d_hi;
  logic block3_c;
  logic block5_too_cold;
  logic block5_fan_on;
  logic [6:0] block6_in_hi;
  wire block5_aircon;
  wire block5_fan;
  wire [2:0] block6_pos;

  // expected outputs {block5_aircon, block5_fan, block6_pos}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [11:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [11:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block5_aircon = 0, errortime_block5_aircon = 0;
  int errors_block5_fan = 0, errortime_block5_fan = 0;
  int errors_block6_pos = 0, errortime_block6_pos = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_bump_left(block1_bump_left),
    .block1_bump_right(block1_bump_right),
    .block2_d_hi(block2_d_hi),
    .block3_c(block3_c),
    .block5_too_cold(block5_too_cold),
    .block5_fan_on(block5_fan_on),
    .block6_in_hi(block6_in_hi),
    .block5_aircon(block5_aircon),
    .block5_fan(block5_fan),
    .block6_pos(block6_pos)
  );

  initial begin
    reset = 1;
    block1_bump_left = 0;
    block1_bump_right = 0;
    block2_d_hi = 0;
    block3_c = 0;
    block5_too_cold = 0;
    block5_fan_on = 0;
    block6_in_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_bump_left = $random;
      block1_bump_right = $random;
      block2_d_hi = $random;
      block3_c = $random;
      block5_too_cold = $random;
      block5_fan_on = $random;
      block6_in_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block5_aircon}, {3'b0, block5_fan}, {1'b0, block6_pos}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_bump_left=%h, block1_bump_right=%h, block2_d_hi=%h, block3_c=%h, block5_too_cold=%h, block5_fan_on=%h, block6_in_hi=%h. Got block5_aircon=%h, block5_fan=%h, block6_pos=%h. Expected block5_aircon=%h, block5_fan=%h, block6_pos=%h.", $time, reset, block1_bump_left, block1_bump_right, block2_d_hi, block3_c, block5_too_cold, block5_fan_on, block6_in_hi, block5_aircon, block5_fan, block6_pos, exp_now[8], exp_now[4], exp_now[2:0]);
      end
    end
    if (exp_now[8] !== (exp_now[8] ^ block5_aircon ^ exp_now[8])) begin
      if (errors_block5_aircon == 0) errortime_block5_aircon = $time;
      errors_block5_aircon++;
    end
    if (exp_now[4] !== (exp_now[4] ^ block5_fan ^ exp_now[4])) begin
      if (errors_block5_fan == 0) errortime_block5_fan = $time;
      errors_block5_fan++;
    end
    if (exp_now[2:0] !== (exp_now[2:0] ^ block6_pos ^ exp_now[2:0])) begin
      if (errors_block6_pos == 0) errortime_block6_pos = $time;
      errors_block6_pos++;
    end
    clocks++;
  end

  final begin
    if (errors_block5_aircon) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_aircon", errors_block5_aircon, errortime_block5_aircon);
    else $display("Hint: Output '%s' has no mismatches.", "block5_aircon");
    if (errors_block5_fan) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_fan", errors_block5_fan, errortime_block5_fan);
    else $display("Hint: Output '%s' has no mismatches.", "block5_fan");
    if (errors_block6_pos) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_pos", errors_block6_pos, errortime_block6_pos);
    else $display("Hint: Output '%s' has no mismatches.", "block6_pos");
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
