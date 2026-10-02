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
  logic block3_d;
  logic block4_x3;
  logic block4_x1;
  logic [2:0] block5_x_hi;
  logic block6_bump_left;
  logic block6_bump_right;
  wire block6_walk_left;
  wire block6_walk_right;
  wire block6_aaah;

  // expected outputs {block6_walk_left, block6_walk_right, block6_aaah}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [11:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [11:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block6_walk_left = 0, errortime_block6_walk_left = 0;
  int errors_block6_walk_right = 0, errortime_block6_walk_right = 0;
  int errors_block6_aaah = 0, errortime_block6_aaah = 0;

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
    .block3_d(block3_d),
    .block4_x3(block4_x3),
    .block4_x1(block4_x1),
    .block5_x_hi(block5_x_hi),
    .block6_bump_left(block6_bump_left),
    .block6_bump_right(block6_bump_right),
    .block6_walk_left(block6_walk_left),
    .block6_walk_right(block6_walk_right),
    .block6_aaah(block6_aaah)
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
    block3_d = 0;
    block4_x3 = 0;
    block4_x1 = 0;
    block5_x_hi = 0;
    block6_bump_left = 0;
    block6_bump_right = 0;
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
      block3_d = $random;
      block4_x3 = $random;
      block4_x1 = $random;
      block5_x_hi = $random;
      block6_bump_left = $random;
      block6_bump_right = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block6_walk_left}, {3'b0, block6_walk_right}, {3'b0, block6_aaah}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_sel=%h, block1_data0=%h, block1_data1=%h, block1_data2=%h, block1_data3=%h, block1_data4=%h, block1_data5=%h, block3_d=%h, block4_x3=%h, block4_x1=%h, block5_x_hi=%h, block6_bump_left=%h, block6_bump_right=%h. Got block6_walk_left=%h, block6_walk_right=%h, block6_aaah=%h. Expected block6_walk_left=%h, block6_walk_right=%h, block6_aaah=%h.", $time, reset, block1_sel, block1_data0, block1_data1, block1_data2, block1_data3, block1_data4, block1_data5, block3_d, block4_x3, block4_x1, block5_x_hi, block6_bump_left, block6_bump_right, block6_walk_left, block6_walk_right, block6_aaah, exp_now[8], exp_now[4], exp_now[0]);
      end
    end
    if (exp_now[8] !== (exp_now[8] ^ block6_walk_left ^ exp_now[8])) begin
      if (errors_block6_walk_left == 0) errortime_block6_walk_left = $time;
      errors_block6_walk_left++;
    end
    if (exp_now[4] !== (exp_now[4] ^ block6_walk_right ^ exp_now[4])) begin
      if (errors_block6_walk_right == 0) errortime_block6_walk_right = $time;
      errors_block6_walk_right++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block6_aaah ^ exp_now[0])) begin
      if (errors_block6_aaah == 0) errortime_block6_aaah = $time;
      errors_block6_aaah++;
    end
    clocks++;
  end

  final begin
    if (errors_block6_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_walk_left", errors_block6_walk_left, errortime_block6_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block6_walk_left");
    if (errors_block6_walk_right) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_walk_right", errors_block6_walk_right, errortime_block6_walk_right);
    else $display("Hint: Output '%s' has no mismatches.", "block6_walk_right");
    if (errors_block6_aaah) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_aaah", errors_block6_aaah, errortime_block6_aaah);
    else $display("Hint: Output '%s' has no mismatches.", "block6_aaah");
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
