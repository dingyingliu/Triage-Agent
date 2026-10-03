`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_mode;
  logic block1_too_cold;
  logic block1_too_hot;
  logic block1_fan_on;
  logic [6:0] block2_in_hi;
  logic block3_a;
  logic [6:0] block4_d_hi;
  logic block5_d;
  logic block6_c;
  logic block6_d;
  logic [6:0] block7_in_hi;
  wire block6_out_n;
  wire [2:0] block7_pos;

  // expected outputs {block6_out_n, block7_pos}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [7:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [7:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block6_out_n = 0, errortime_block6_out_n = 0;
  int errors_block7_pos = 0, errortime_block7_pos = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_mode(block1_mode),
    .block1_too_cold(block1_too_cold),
    .block1_too_hot(block1_too_hot),
    .block1_fan_on(block1_fan_on),
    .block2_in_hi(block2_in_hi),
    .block3_a(block3_a),
    .block4_d_hi(block4_d_hi),
    .block5_d(block5_d),
    .block6_c(block6_c),
    .block6_d(block6_d),
    .block7_in_hi(block7_in_hi),
    .block6_out_n(block6_out_n),
    .block7_pos(block7_pos)
  );

  initial begin
    reset = 1;
    block1_mode = 0;
    block1_too_cold = 0;
    block1_too_hot = 0;
    block1_fan_on = 0;
    block2_in_hi = 0;
    block3_a = 0;
    block4_d_hi = 0;
    block5_d = 0;
    block6_c = 0;
    block6_d = 0;
    block7_in_hi = 0;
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
      block3_a = $random;
      block4_d_hi = $random;
      block5_d = $random;
      block6_c = $random;
      block6_d = $random;
      block7_in_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block6_out_n}, {1'b0, block7_pos}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_mode=%h, block1_too_cold=%h, block1_too_hot=%h, block1_fan_on=%h, block2_in_hi=%h, block3_a=%h, block4_d_hi=%h, block5_d=%h, block6_c=%h, block6_d=%h, block7_in_hi=%h. Got block6_out_n=%h, block7_pos=%h. Expected block6_out_n=%h, block7_pos=%h.", $time, reset, block1_mode, block1_too_cold, block1_too_hot, block1_fan_on, block2_in_hi, block3_a, block4_d_hi, block5_d, block6_c, block6_d, block7_in_hi, block6_out_n, block7_pos, exp_now[4], exp_now[2:0]);
      end
    end
    if (exp_now[4] !== (exp_now[4] ^ block6_out_n ^ exp_now[4])) begin
      if (errors_block6_out_n == 0) errortime_block6_out_n = $time;
      errors_block6_out_n++;
    end
    if (exp_now[2:0] !== (exp_now[2:0] ^ block7_pos ^ exp_now[2:0])) begin
      if (errors_block7_pos == 0) errortime_block7_pos = $time;
      errors_block7_pos++;
    end
    clocks++;
  end

  final begin
    if (errors_block6_out_n) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_out_n", errors_block6_out_n, errortime_block6_out_n);
    else $display("Hint: Output '%s' has no mismatches.", "block6_out_n");
    if (errors_block7_pos) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_pos", errors_block7_pos, errortime_block7_pos);
    else $display("Hint: Output '%s' has no mismatches.", "block7_pos");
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
