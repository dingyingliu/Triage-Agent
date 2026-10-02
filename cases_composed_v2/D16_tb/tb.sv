`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_x3;
  logic block1_x2;
  logic block1_x1;
  logic [1022:0] block2_in_hi;
  logic [7:0] block2_sel;
  logic [3:0] block3_code_hi;
  logic [3:0] block4_in_hi;
  logic [1:0] block5_in_hi;
  logic [97:0] block6_in_hi;
  logic [4:0] block7_in_hi;
  wire block6_out_xor;
  wire block7_done;

  // expected outputs {block6_out_xor, block7_done}, one word per sample (both clock edges)
  logic [1:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [1:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block6_out_xor = 0, errortime_block6_out_xor = 0;
  int errors_block7_done = 0, errortime_block7_done = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_x3(block1_x3),
    .block1_x2(block1_x2),
    .block1_x1(block1_x1),
    .block2_in_hi(block2_in_hi),
    .block2_sel(block2_sel),
    .block3_code_hi(block3_code_hi),
    .block4_in_hi(block4_in_hi),
    .block5_in_hi(block5_in_hi),
    .block6_in_hi(block6_in_hi),
    .block7_in_hi(block7_in_hi),
    .block6_out_xor(block6_out_xor),
    .block7_done(block7_done)
  );

  initial begin
    reset = 1;
    block1_x3 = 0;
    block1_x2 = 0;
    block1_x1 = 0;
    block2_in_hi = 0;
    block2_sel = 0;
    block3_code_hi = 0;
    block4_in_hi = 0;
    block5_in_hi = 0;
    block6_in_hi = 0;
    block7_in_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_x3 = $random;
      block1_x2 = $random;
      block1_x1 = $random;
      block2_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block2_sel = $random;
      block3_code_hi = $random;
      block4_in_hi = $random;
      block5_in_hi = $random;
      block6_in_hi = {$random, $random, $random, $random};
      block7_in_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {block6_out_xor, block7_done};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_x3=%h, block1_x2=%h, block1_x1=%h, block2_in_hi=%h, block2_sel=%h, block3_code_hi=%h, block4_in_hi=%h, block5_in_hi=%h, block6_in_hi=%h, block7_in_hi=%h. Got block6_out_xor=%h, block7_done=%h. Expected block6_out_xor=%h, block7_done=%h.", $time, reset, block1_x3, block1_x2, block1_x1, block2_in_hi, block2_sel, block3_code_hi, block4_in_hi, block5_in_hi, block6_in_hi, block7_in_hi, block6_out_xor, block7_done, exp_now[1], exp_now[0]);
      end
    end
    if (exp_now[1] !== (exp_now[1] ^ block6_out_xor ^ exp_now[1])) begin
      if (errors_block6_out_xor == 0) errortime_block6_out_xor = $time;
      errors_block6_out_xor++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block7_done ^ exp_now[0])) begin
      if (errors_block7_done == 0) errortime_block7_done = $time;
      errors_block7_done++;
    end
    clocks++;
  end

  final begin
    if (errors_block6_out_xor) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_out_xor", errors_block6_out_xor, errortime_block6_out_xor);
    else $display("Hint: Output '%s' has no mismatches.", "block6_out_xor");
    if (errors_block7_done) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_done", errors_block7_done, errortime_block7_done);
    else $display("Hint: Output '%s' has no mismatches.", "block7_done");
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
