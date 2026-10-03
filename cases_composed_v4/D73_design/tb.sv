`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [3:0] block1_in;
  logic [1:0] block2_in_hi;
  logic [1:0] block4_in_hi;
  logic block5_x;
  logic block6_bump_left;
  logic [2:0] block7_a;
  logic [1:0] block7_b_hi;
  logic [1:0] block8_a_hi;
  wire block6_aaah;
  wire [2:0] block7_out_or_bitwise;
  wire block7_out_or_logical;
  wire [5:0] block7_out_not;
  wire [15:0] block8_q;

  // expected outputs {block6_aaah, block7_out_or_bitwise, block7_out_or_logical, block7_out_not, block8_q}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [35:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [35:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block6_aaah = 0, errortime_block6_aaah = 0;
  int errors_block7_out_or_bitwise = 0, errortime_block7_out_or_bitwise = 0;
  int errors_block7_out_or_logical = 0, errortime_block7_out_or_logical = 0;
  int errors_block7_out_not = 0, errortime_block7_out_not = 0;
  int errors_block8_q = 0, errortime_block8_q = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block2_in_hi(block2_in_hi),
    .block4_in_hi(block4_in_hi),
    .block5_x(block5_x),
    .block6_bump_left(block6_bump_left),
    .block7_a(block7_a),
    .block7_b_hi(block7_b_hi),
    .block8_a_hi(block8_a_hi),
    .block6_aaah(block6_aaah),
    .block7_out_or_bitwise(block7_out_or_bitwise),
    .block7_out_or_logical(block7_out_or_logical),
    .block7_out_not(block7_out_not),
    .block8_q(block8_q)
  );

  initial begin
    reset = 1;
    block1_in = 0;
    block2_in_hi = 0;
    block4_in_hi = 0;
    block5_x = 0;
    block6_bump_left = 0;
    block7_a = 0;
    block7_b_hi = 0;
    block8_a_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in = $random;
      block2_in_hi = $random;
      block4_in_hi = $random;
      block5_x = $random;
      block6_bump_left = $random;
      block7_a = $random;
      block7_b_hi = $random;
      block8_a_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block6_aaah}, {1'b0, block7_out_or_bitwise}, {3'b0, block7_out_or_logical}, {2'b0, block7_out_not}, block8_q};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_in=%h, block2_in_hi=%h, block4_in_hi=%h, block5_x=%h, block6_bump_left=%h, block7_a=%h, block7_b_hi=%h, block8_a_hi=%h. Got block6_aaah=%h, block7_out_or_bitwise=%h, block7_out_or_logical=%h, block7_out_not=%h, block8_q=%h. Expected block6_aaah=%h, block7_out_or_bitwise=%h, block7_out_or_logical=%h, block7_out_not=%h, block8_q=%h.", $time, reset, block1_in, block2_in_hi, block4_in_hi, block5_x, block6_bump_left, block7_a, block7_b_hi, block8_a_hi, block6_aaah, block7_out_or_bitwise, block7_out_or_logical, block7_out_not, block8_q, exp_now[32], exp_now[30:28], exp_now[24], exp_now[21:16], exp_now[15:0]);
      end
    end
    if (exp_now[32] !== (exp_now[32] ^ block6_aaah ^ exp_now[32])) begin
      if (errors_block6_aaah == 0) errortime_block6_aaah = $time;
      errors_block6_aaah++;
    end
    if (exp_now[30:28] !== (exp_now[30:28] ^ block7_out_or_bitwise ^ exp_now[30:28])) begin
      if (errors_block7_out_or_bitwise == 0) errortime_block7_out_or_bitwise = $time;
      errors_block7_out_or_bitwise++;
    end
    if (exp_now[24] !== (exp_now[24] ^ block7_out_or_logical ^ exp_now[24])) begin
      if (errors_block7_out_or_logical == 0) errortime_block7_out_or_logical = $time;
      errors_block7_out_or_logical++;
    end
    if (exp_now[21:16] !== (exp_now[21:16] ^ block7_out_not ^ exp_now[21:16])) begin
      if (errors_block7_out_not == 0) errortime_block7_out_not = $time;
      errors_block7_out_not++;
    end
    if (exp_now[15:0] !== (exp_now[15:0] ^ block8_q ^ exp_now[15:0])) begin
      if (errors_block8_q == 0) errortime_block8_q = $time;
      errors_block8_q++;
    end
    clocks++;
  end

  final begin
    if (errors_block6_aaah) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_aaah", errors_block6_aaah, errortime_block6_aaah);
    else $display("Hint: Output '%s' has no mismatches.", "block6_aaah");
    if (errors_block7_out_or_bitwise) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_out_or_bitwise", errors_block7_out_or_bitwise, errortime_block7_out_or_bitwise);
    else $display("Hint: Output '%s' has no mismatches.", "block7_out_or_bitwise");
    if (errors_block7_out_or_logical) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_out_or_logical", errors_block7_out_or_logical, errortime_block7_out_or_logical);
    else $display("Hint: Output '%s' has no mismatches.", "block7_out_or_logical");
    if (errors_block7_out_not) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_out_not", errors_block7_out_not, errortime_block7_out_not);
    else $display("Hint: Output '%s' has no mismatches.", "block7_out_not");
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
