`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [2:0] block1_sel;
  logic [3:0] block1_data0;
  logic [3:0] block1_data1;
  logic [3:0] block1_data2;
  logic [3:0] block1_data3;
  logic [3:0] block1_data4;
  logic [3:0] block1_data5;
  logic [3:0] block2_d_hi;
  logic [91:0] block3_in_hi;
  logic [7:0] block4_c;
  logic [7:0] block4_d;
  logic [1:0] block6_in_hi;
  logic block7_bump_right;
  logic block8_in2;
  logic [6:0] block9_in_hi;
  wire block8_out;
  wire [31:0] block9_out;

  // expected outputs {block8_out, block9_out}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [35:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [35:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block8_out = 0, errortime_block8_out = 0;
  int errors_block9_out = 0, errortime_block9_out = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_sel(block1_sel),
    .block1_data0(block1_data0),
    .block1_data1(block1_data1),
    .block1_data2(block1_data2),
    .block1_data3(block1_data3),
    .block1_data4(block1_data4),
    .block1_data5(block1_data5),
    .block2_d_hi(block2_d_hi),
    .block3_in_hi(block3_in_hi),
    .block4_c(block4_c),
    .block4_d(block4_d),
    .block6_in_hi(block6_in_hi),
    .block7_bump_right(block7_bump_right),
    .block8_in2(block8_in2),
    .block9_in_hi(block9_in_hi),
    .block8_out(block8_out),
    .block9_out(block9_out)
  );

  initial begin
    reset = 1;
    block1_sel = 0;
    block1_data0 = 0;
    block1_data1 = 0;
    block1_data2 = 0;
    block1_data3 = 0;
    block1_data4 = 0;
    block1_data5 = 0;
    block2_d_hi = 0;
    block3_in_hi = 0;
    block4_c = 0;
    block4_d = 0;
    block6_in_hi = 0;
    block7_bump_right = 0;
    block8_in2 = 0;
    block9_in_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_sel = $random;
      block1_data0 = $random;
      block1_data1 = $random;
      block1_data2 = $random;
      block1_data3 = $random;
      block1_data4 = $random;
      block1_data5 = $random;
      block2_d_hi = $random;
      block3_in_hi = {$random, $random, $random};
      block4_c = $random;
      block4_d = $random;
      block6_in_hi = $random;
      block7_bump_right = $random;
      block8_in2 = $random;
      block9_in_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block8_out}, block9_out};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_sel=%h, block1_data0=%h, block1_data1=%h, block1_data2=%h, block1_data3=%h, block1_data4=%h, block1_data5=%h, block2_d_hi=%h, block3_in_hi=%h, block4_c=%h, block4_d=%h, block6_in_hi=%h, block7_bump_right=%h, block8_in2=%h, block9_in_hi=%h. Got block8_out=%h, block9_out=%h. Expected block8_out=%h, block9_out=%h.", $time, reset, block1_sel, block1_data0, block1_data1, block1_data2, block1_data3, block1_data4, block1_data5, block2_d_hi, block3_in_hi, block4_c, block4_d, block6_in_hi, block7_bump_right, block8_in2, block9_in_hi, block8_out, block9_out, exp_now[32], exp_now[31:0]);
      end
    end
    if (exp_now[32] !== (exp_now[32] ^ block8_out ^ exp_now[32])) begin
      if (errors_block8_out == 0) errortime_block8_out = $time;
      errors_block8_out++;
    end
    if (exp_now[31:0] !== (exp_now[31:0] ^ block9_out ^ exp_now[31:0])) begin
      if (errors_block9_out == 0) errortime_block9_out = $time;
      errors_block9_out++;
    end
    clocks++;
  end

  final begin
    if (errors_block8_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out", errors_block8_out, errortime_block8_out);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out");
    if (errors_block9_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block9_out", errors_block9_out, errortime_block9_out);
    else $display("Hint: Output '%s' has no mismatches.", "block9_out");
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
