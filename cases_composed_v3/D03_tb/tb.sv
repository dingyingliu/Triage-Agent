`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_in1;
  logic block1_in2;
  logic block1_in3;
  logic [1:0] block2_in_hi;
  logic [5:0] block3_d_hi;
  logic block6_mode;
  logic block6_too_cold;
  logic block6_too_hot;
  logic block7_A_hi;
  logic block7_B_hi;
  logic block8_c;
  wire block5_out_always_comb;
  wire block8_q;

  // expected outputs {block5_out_always_comb, block8_q}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [7:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [7:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block5_out_always_comb = 0, errortime_block5_out_always_comb = 0;
  int errors_block8_q = 0, errortime_block8_q = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in1(block1_in1),
    .block1_in2(block1_in2),
    .block1_in3(block1_in3),
    .block2_in_hi(block2_in_hi),
    .block3_d_hi(block3_d_hi),
    .block6_mode(block6_mode),
    .block6_too_cold(block6_too_cold),
    .block6_too_hot(block6_too_hot),
    .block7_A_hi(block7_A_hi),
    .block7_B_hi(block7_B_hi),
    .block8_c(block8_c),
    .block5_out_always_comb(block5_out_always_comb),
    .block8_q(block8_q)
  );

  initial begin
    reset = 1;
    block1_in1 = 0;
    block1_in2 = 0;
    block1_in3 = 0;
    block2_in_hi = 0;
    block3_d_hi = 0;
    block6_mode = 0;
    block6_too_cold = 0;
    block6_too_hot = 0;
    block7_A_hi = 0;
    block7_B_hi = 0;
    block8_c = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in1 = $random;
      block1_in2 = $random;
      block1_in3 = $random;
      block2_in_hi = $random;
      block3_d_hi = $random;
      block6_mode = $random;
      block6_too_cold = $random;
      block6_too_hot = $random;
      block7_A_hi = $random;
      block7_B_hi = $random;
      block8_c = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block5_out_always_comb}, {3'b0, block8_q}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_in1=%h, block1_in2=%h, block1_in3=%h, block2_in_hi=%h, block3_d_hi=%h, block6_mode=%h, block6_too_cold=%h, block6_too_hot=%h, block7_A_hi=%h, block7_B_hi=%h, block8_c=%h. Got block5_out_always_comb=%h, block8_q=%h. Expected block5_out_always_comb=%h, block8_q=%h.", $time, reset, block1_in1, block1_in2, block1_in3, block2_in_hi, block3_d_hi, block6_mode, block6_too_cold, block6_too_hot, block7_A_hi, block7_B_hi, block8_c, block5_out_always_comb, block8_q, exp_now[4], exp_now[0]);
      end
    end
    if (exp_now[4] !== (exp_now[4] ^ block5_out_always_comb ^ exp_now[4])) begin
      if (errors_block5_out_always_comb == 0) errortime_block5_out_always_comb = $time;
      errors_block5_out_always_comb++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block8_q ^ exp_now[0])) begin
      if (errors_block8_q == 0) errortime_block8_q = $time;
      errors_block8_q++;
    end
    clocks++;
  end

  final begin
    if (errors_block5_out_always_comb) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_out_always_comb", errors_block5_out_always_comb, errortime_block5_out_always_comb);
    else $display("Hint: Output '%s' has no mismatches.", "block5_out_always_comb");
    if (errors_block8_q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_q", errors_block8_q, errortime_block8_q);
    else $display("Hint: Output '%s' has no mismatches.", "block8_q");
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
