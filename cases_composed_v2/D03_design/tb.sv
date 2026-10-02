`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_in;
  logic [6:0] block3_d_hi;
  logic [91:0] block4_in_hi;
  logic block5_a;
  logic block6_ground;
  logic [6:0] block7_in_hi;
  logic [510:0] block8_data_hi;
  wire block6_aaah;
  wire block7_done;
  wire [511:0] block8_q;

  // expected outputs {block6_aaah, block7_done, block8_q}, one word per sample (both clock edges)
  logic [513:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [513:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block6_aaah = 0, errortime_block6_aaah = 0;
  int errors_block7_done = 0, errortime_block7_done = 0;
  int errors_block8_q = 0, errortime_block8_q = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block3_d_hi(block3_d_hi),
    .block4_in_hi(block4_in_hi),
    .block5_a(block5_a),
    .block6_ground(block6_ground),
    .block7_in_hi(block7_in_hi),
    .block8_data_hi(block8_data_hi),
    .block6_aaah(block6_aaah),
    .block7_done(block7_done),
    .block8_q(block8_q)
  );

  initial begin
    reset = 1;
    block1_in = 0;
    block3_d_hi = 0;
    block4_in_hi = 0;
    block5_a = 0;
    block6_ground = 0;
    block7_in_hi = 0;
    block8_data_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in = $random;
      block3_d_hi = $random;
      block4_in_hi = {$random, $random, $random};
      block5_a = $random;
      block6_ground = $random;
      block7_in_hi = $random;
      block8_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {block6_aaah, block7_done, block8_q};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_in=%h, block3_d_hi=%h, block4_in_hi=%h, block5_a=%h, block6_ground=%h, block7_in_hi=%h, block8_data_hi=%h. Got block6_aaah=%h, block7_done=%h, block8_q=%h. Expected block6_aaah=%h, block7_done=%h, block8_q=%h.", $time, reset, block1_in, block3_d_hi, block4_in_hi, block5_a, block6_ground, block7_in_hi, block8_data_hi, block6_aaah, block7_done, block8_q, exp_now[513], exp_now[512], exp_now[511:0]);
      end
    end
    if (exp_now[513] !== (exp_now[513] ^ block6_aaah ^ exp_now[513])) begin
      if (errors_block6_aaah == 0) errortime_block6_aaah = $time;
      errors_block6_aaah++;
    end
    if (exp_now[512] !== (exp_now[512] ^ block7_done ^ exp_now[512])) begin
      if (errors_block7_done == 0) errortime_block7_done = $time;
      errors_block7_done++;
    end
    if (exp_now[511:0] !== (exp_now[511:0] ^ block8_q ^ exp_now[511:0])) begin
      if (errors_block8_q == 0) errortime_block8_q = $time;
      errors_block8_q++;
    end
    clocks++;
  end

  final begin
    if (errors_block6_aaah) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_aaah", errors_block6_aaah, errortime_block6_aaah);
    else $display("Hint: Output '%s' has no mismatches.", "block6_aaah");
    if (errors_block7_done) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_done", errors_block7_done, errortime_block7_done);
    else $display("Hint: Output '%s' has no mismatches.", "block7_done");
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
