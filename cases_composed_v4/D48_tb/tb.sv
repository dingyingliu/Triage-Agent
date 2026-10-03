`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_in;
  logic block2_b;
  logic block2_d;
  logic block3_b;
  logic [6:0] block4_in_hi;
  logic block5_bump_left;
  logic [7:0] block6_a;
  logic [6:0] block6_b_hi;
  logic [7:0] block6_c;
  logic [6:0] block6_d_hi;
  logic block7_B_hi;
  logic [98:0] block8_in_hi;
  logic block9_c;
  logic [2:0] block10_sel;
  logic [3:0] block10_data0;
  logic [2:0] block10_data1_hi;
  logic [2:0] block10_data2_hi;
  logic [2:0] block10_data3_hi;
  logic [3:0] block10_data4;
  logic [2:0] block10_data5_hi;
  logic block11_c;
  logic block11_d;
  wire block11_out;
  wire block11_out_n;

  // expected outputs {block11_out, block11_out_n}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [7:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [7:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block11_out = 0, errortime_block11_out = 0;
  int errors_block11_out_n = 0, errortime_block11_out_n = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block2_b(block2_b),
    .block2_d(block2_d),
    .block3_b(block3_b),
    .block4_in_hi(block4_in_hi),
    .block5_bump_left(block5_bump_left),
    .block6_a(block6_a),
    .block6_b_hi(block6_b_hi),
    .block6_c(block6_c),
    .block6_d_hi(block6_d_hi),
    .block7_B_hi(block7_B_hi),
    .block8_in_hi(block8_in_hi),
    .block9_c(block9_c),
    .block10_sel(block10_sel),
    .block10_data0(block10_data0),
    .block10_data1_hi(block10_data1_hi),
    .block10_data2_hi(block10_data2_hi),
    .block10_data3_hi(block10_data3_hi),
    .block10_data4(block10_data4),
    .block10_data5_hi(block10_data5_hi),
    .block11_c(block11_c),
    .block11_d(block11_d),
    .block11_out(block11_out),
    .block11_out_n(block11_out_n)
  );

  initial begin
    reset = 1;
    block1_in = 0;
    block2_b = 0;
    block2_d = 0;
    block3_b = 0;
    block4_in_hi = 0;
    block5_bump_left = 0;
    block6_a = 0;
    block6_b_hi = 0;
    block6_c = 0;
    block6_d_hi = 0;
    block7_B_hi = 0;
    block8_in_hi = 0;
    block9_c = 0;
    block10_sel = 0;
    block10_data0 = 0;
    block10_data1_hi = 0;
    block10_data2_hi = 0;
    block10_data3_hi = 0;
    block10_data4 = 0;
    block10_data5_hi = 0;
    block11_c = 0;
    block11_d = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in = $random;
      block2_b = $random;
      block2_d = $random;
      block3_b = $random;
      block4_in_hi = $random;
      block5_bump_left = $random;
      block6_a = $random;
      block6_b_hi = $random;
      block6_c = $random;
      block6_d_hi = $random;
      block7_B_hi = $random;
      block8_in_hi = {$random, $random, $random, $random};
      block9_c = $random;
      block10_sel = $random;
      block10_data0 = $random;
      block10_data1_hi = $random;
      block10_data2_hi = $random;
      block10_data3_hi = $random;
      block10_data4 = $random;
      block10_data5_hi = $random;
      block11_c = $random;
      block11_d = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block11_out}, {3'b0, block11_out_n}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_in=%h, block2_b=%h, block2_d=%h, block3_b=%h, block4_in_hi=%h, block5_bump_left=%h, block6_a=%h, block6_b_hi=%h, block6_c=%h, block6_d_hi=%h, block7_B_hi=%h, block8_in_hi=%h, block9_c=%h, block10_sel=%h, block10_data0=%h, block10_data1_hi=%h, block10_data2_hi=%h, block10_data3_hi=%h, block10_data4=%h, block10_data5_hi=%h, block11_c=%h, block11_d=%h. Got block11_out=%h, block11_out_n=%h. Expected block11_out=%h, block11_out_n=%h.", $time, reset, block1_in, block2_b, block2_d, block3_b, block4_in_hi, block5_bump_left, block6_a, block6_b_hi, block6_c, block6_d_hi, block7_B_hi, block8_in_hi, block9_c, block10_sel, block10_data0, block10_data1_hi, block10_data2_hi, block10_data3_hi, block10_data4, block10_data5_hi, block11_c, block11_d, block11_out, block11_out_n, exp_now[4], exp_now[0]);
      end
    end
    if (exp_now[4] !== (exp_now[4] ^ block11_out ^ exp_now[4])) begin
      if (errors_block11_out == 0) errortime_block11_out = $time;
      errors_block11_out++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block11_out_n ^ exp_now[0])) begin
      if (errors_block11_out_n == 0) errortime_block11_out_n = $time;
      errors_block11_out_n++;
    end
    clocks++;
  end

  final begin
    if (errors_block11_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block11_out", errors_block11_out, errortime_block11_out);
    else $display("Hint: Output '%s' has no mismatches.", "block11_out");
    if (errors_block11_out_n) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block11_out_n", errors_block11_out_n, errortime_block11_out_n);
    else $display("Hint: Output '%s' has no mismatches.", "block11_out_n");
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
