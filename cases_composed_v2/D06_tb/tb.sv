`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_in;
  logic [1:0] block2_sel_hi;
  logic [3:0] block2_data0;
  logic [2:0] block2_data1_hi;
  logic [3:0] block2_data2;
  logic [2:0] block2_data3_hi;
  logic [2:0] block2_data4_hi;
  logic [2:0] block2_data5_hi;
  logic block3_a;
  logic block3_b;
  logic block3_c;
  logic [511:0] block4_data;
  logic [6:0] block7_a_hi;
  logic [6:0] block7_b_hi;
  logic block8_state_hi;
  logic [5:0] block9_in_hi;
  logic block10_a;
  wire block6_out_anotb;
  wire [7:0] block7_s;
  wire block11_out;

  // expected outputs {block6_out_anotb, block7_s, block11_out}, one word per sample (both clock edges)
  logic [9:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [9:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block6_out_anotb = 0, errortime_block6_out_anotb = 0;
  int errors_block7_s = 0, errortime_block7_s = 0;
  int errors_block11_out = 0, errortime_block11_out = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block2_sel_hi(block2_sel_hi),
    .block2_data0(block2_data0),
    .block2_data1_hi(block2_data1_hi),
    .block2_data2(block2_data2),
    .block2_data3_hi(block2_data3_hi),
    .block2_data4_hi(block2_data4_hi),
    .block2_data5_hi(block2_data5_hi),
    .block3_a(block3_a),
    .block3_b(block3_b),
    .block3_c(block3_c),
    .block4_data(block4_data),
    .block7_a_hi(block7_a_hi),
    .block7_b_hi(block7_b_hi),
    .block8_state_hi(block8_state_hi),
    .block9_in_hi(block9_in_hi),
    .block10_a(block10_a),
    .block6_out_anotb(block6_out_anotb),
    .block7_s(block7_s),
    .block11_out(block11_out)
  );

  initial begin
    reset = 1;
    block1_in = 0;
    block2_sel_hi = 0;
    block2_data0 = 0;
    block2_data1_hi = 0;
    block2_data2 = 0;
    block2_data3_hi = 0;
    block2_data4_hi = 0;
    block2_data5_hi = 0;
    block3_a = 0;
    block3_b = 0;
    block3_c = 0;
    block4_data = 0;
    block7_a_hi = 0;
    block7_b_hi = 0;
    block8_state_hi = 0;
    block9_in_hi = 0;
    block10_a = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in = $random;
      block2_sel_hi = $random;
      block2_data0 = $random;
      block2_data1_hi = $random;
      block2_data2 = $random;
      block2_data3_hi = $random;
      block2_data4_hi = $random;
      block2_data5_hi = $random;
      block3_a = $random;
      block3_b = $random;
      block3_c = $random;
      block4_data = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block7_a_hi = $random;
      block7_b_hi = $random;
      block8_state_hi = $random;
      block9_in_hi = $random;
      block10_a = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {block6_out_anotb, block7_s, block11_out};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_in=%h, block2_sel_hi=%h, block2_data0=%h, block2_data1_hi=%h, block2_data2=%h, block2_data3_hi=%h, block2_data4_hi=%h, block2_data5_hi=%h, block3_a=%h, block3_b=%h, block3_c=%h, block4_data=%h, block7_a_hi=%h, block7_b_hi=%h, block8_state_hi=%h, block9_in_hi=%h, block10_a=%h. Got block6_out_anotb=%h, block7_s=%h, block11_out=%h. Expected block6_out_anotb=%h, block7_s=%h, block11_out=%h.", $time, reset, block1_in, block2_sel_hi, block2_data0, block2_data1_hi, block2_data2, block2_data3_hi, block2_data4_hi, block2_data5_hi, block3_a, block3_b, block3_c, block4_data, block7_a_hi, block7_b_hi, block8_state_hi, block9_in_hi, block10_a, block6_out_anotb, block7_s, block11_out, exp_now[9], exp_now[8:1], exp_now[0]);
      end
    end
    if (exp_now[9] !== (exp_now[9] ^ block6_out_anotb ^ exp_now[9])) begin
      if (errors_block6_out_anotb == 0) errortime_block6_out_anotb = $time;
      errors_block6_out_anotb++;
    end
    if (exp_now[8:1] !== (exp_now[8:1] ^ block7_s ^ exp_now[8:1])) begin
      if (errors_block7_s == 0) errortime_block7_s = $time;
      errors_block7_s++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block11_out ^ exp_now[0])) begin
      if (errors_block11_out == 0) errortime_block11_out = $time;
      errors_block11_out++;
    end
    clocks++;
  end

  final begin
    if (errors_block6_out_anotb) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_out_anotb", errors_block6_out_anotb, errortime_block6_out_anotb);
    else $display("Hint: Output '%s' has no mismatches.", "block6_out_anotb");
    if (errors_block7_s) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_s", errors_block7_s, errortime_block7_s);
    else $display("Hint: Output '%s' has no mismatches.", "block7_s");
    if (errors_block11_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block11_out", errors_block11_out, errortime_block11_out);
    else $display("Hint: Output '%s' has no mismatches.", "block11_out");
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
