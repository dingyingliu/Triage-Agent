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
  logic [3:0] block2_in_hi;
  logic [1:0] block3_A;
  logic [98:0] block4_in_hi;
  logic [30:0] block7_in_hi;
  wire [99:0] block4_out_both;
  wire [31:0] block5_out;
  wire [31:0] block7_out;

  // expected outputs {block4_out_both, block5_out, block7_out}, one word per sample (both clock edges)
  logic [163:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [163:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block4_out_both = 0, errortime_block4_out_both = 0;
  int errors_block5_out = 0, errortime_block5_out = 0;
  int errors_block7_out = 0, errortime_block7_out = 0;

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
    .block2_in_hi(block2_in_hi),
    .block3_A(block3_A),
    .block4_in_hi(block4_in_hi),
    .block7_in_hi(block7_in_hi),
    .block4_out_both(block4_out_both),
    .block5_out(block5_out),
    .block7_out(block7_out)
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
    block2_in_hi = 0;
    block3_A = 0;
    block4_in_hi = 0;
    block7_in_hi = 0;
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
      block2_in_hi = $random;
      block3_A = $random;
      block4_in_hi = {$random, $random, $random, $random};
      block7_in_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {block4_out_both, block5_out, block7_out};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_sel=%h, block1_data0=%h, block1_data1=%h, block1_data2=%h, block1_data3=%h, block1_data4=%h, block1_data5=%h, block2_in_hi=%h, block3_A=%h, block4_in_hi=%h, block7_in_hi=%h. Got block4_out_both=%h, block5_out=%h, block7_out=%h. Expected block4_out_both=%h, block5_out=%h, block7_out=%h.", $time, reset, block1_sel, block1_data0, block1_data1, block1_data2, block1_data3, block1_data4, block1_data5, block2_in_hi, block3_A, block4_in_hi, block7_in_hi, block4_out_both, block5_out, block7_out, exp_now[163:64], exp_now[63:32], exp_now[31:0]);
      end
    end
    if (exp_now[163:64] !== (exp_now[163:64] ^ block4_out_both ^ exp_now[163:64])) begin
      if (errors_block4_out_both == 0) errortime_block4_out_both = $time;
      errors_block4_out_both++;
    end
    if (exp_now[63:32] !== (exp_now[63:32] ^ block5_out ^ exp_now[63:32])) begin
      if (errors_block5_out == 0) errortime_block5_out = $time;
      errors_block5_out++;
    end
    if (exp_now[31:0] !== (exp_now[31:0] ^ block7_out ^ exp_now[31:0])) begin
      if (errors_block7_out == 0) errortime_block7_out = $time;
      errors_block7_out++;
    end
    clocks++;
  end

  final begin
    if (errors_block4_out_both) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block4_out_both", errors_block4_out_both, errortime_block4_out_both);
    else $display("Hint: Output '%s' has no mismatches.", "block4_out_both");
    if (errors_block5_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_out", errors_block5_out, errortime_block5_out);
    else $display("Hint: Output '%s' has no mismatches.", "block5_out");
    if (errors_block7_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_out", errors_block7_out, errortime_block7_out);
    else $display("Hint: Output '%s' has no mismatches.", "block7_out");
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
