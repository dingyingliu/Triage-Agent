`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [99:0] block1_in;
  logic [2:0] block4_sel;
  logic [3:0] block4_data0;
  logic [3:0] block4_data2;
  logic [3:0] block4_data3;
  logic [3:0] block4_data5;
  logic [2:0] block5_in_hi;
  logic block6_b;
  logic block6_d;
  wire block3_walk_left;
  wire block6_out;

  // expected outputs {block3_walk_left, block6_out}, one word per sample (both clock edges)
  logic [1:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [1:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block3_walk_left = 0, errortime_block3_walk_left = 0;
  int errors_block6_out = 0, errortime_block6_out = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block4_sel(block4_sel),
    .block4_data0(block4_data0),
    .block4_data2(block4_data2),
    .block4_data3(block4_data3),
    .block4_data5(block4_data5),
    .block5_in_hi(block5_in_hi),
    .block6_b(block6_b),
    .block6_d(block6_d),
    .block3_walk_left(block3_walk_left),
    .block6_out(block6_out)
  );

  initial begin
    reset = 1;
    block1_in = 0;
    block4_sel = 0;
    block4_data0 = 0;
    block4_data2 = 0;
    block4_data3 = 0;
    block4_data5 = 0;
    block5_in_hi = 0;
    block6_b = 0;
    block6_d = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in = {$random, $random, $random, $random};
      block4_sel = $random;
      block4_data0 = $random;
      block4_data2 = $random;
      block4_data3 = $random;
      block4_data5 = $random;
      block5_in_hi = $random;
      block6_b = $random;
      block6_d = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {block3_walk_left, block6_out};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_in=%h, block4_sel=%h, block4_data0=%h, block4_data2=%h, block4_data3=%h, block4_data5=%h, block5_in_hi=%h, block6_b=%h, block6_d=%h. Got block3_walk_left=%h, block6_out=%h. Expected block3_walk_left=%h, block6_out=%h.", $time, reset, block1_in, block4_sel, block4_data0, block4_data2, block4_data3, block4_data5, block5_in_hi, block6_b, block6_d, block3_walk_left, block6_out, exp_now[1], exp_now[0]);
      end
    end
    if (exp_now[1] !== (exp_now[1] ^ block3_walk_left ^ exp_now[1])) begin
      if (errors_block3_walk_left == 0) errortime_block3_walk_left = $time;
      errors_block3_walk_left++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block6_out ^ exp_now[0])) begin
      if (errors_block6_out == 0) errortime_block6_out = $time;
      errors_block6_out++;
    end
    clocks++;
  end

  final begin
    if (errors_block3_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block3_walk_left", errors_block3_walk_left, errortime_block3_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block3_walk_left");
    if (errors_block6_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_out", errors_block6_out, errortime_block6_out);
    else $display("Hint: Output '%s' has no mismatches.", "block6_out");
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
