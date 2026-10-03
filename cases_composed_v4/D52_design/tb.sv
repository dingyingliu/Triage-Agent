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
  logic [91:0] block3_in_hi;
  logic block4_in;
  logic block4_state_hi;
  logic [5:0] block5_a_hi;
  logic [7:0] block5_b;
  logic block7_ground;
  logic [98:0] block8_in_hi;
  wire block5_overflow;
  wire block7_walk_left;
  wire block7_aaah;
  wire block7_digging;
  wire [99:0] block8_out;

  // expected outputs {block5_overflow, block7_walk_left, block7_aaah, block7_digging, block8_out}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [115:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [115:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block5_overflow = 0, errortime_block5_overflow = 0;
  int errors_block7_walk_left = 0, errortime_block7_walk_left = 0;
  int errors_block7_aaah = 0, errortime_block7_aaah = 0;
  int errors_block7_digging = 0, errortime_block7_digging = 0;
  int errors_block8_out = 0, errortime_block8_out = 0;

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
    .block3_in_hi(block3_in_hi),
    .block4_in(block4_in),
    .block4_state_hi(block4_state_hi),
    .block5_a_hi(block5_a_hi),
    .block5_b(block5_b),
    .block7_ground(block7_ground),
    .block8_in_hi(block8_in_hi),
    .block5_overflow(block5_overflow),
    .block7_walk_left(block7_walk_left),
    .block7_aaah(block7_aaah),
    .block7_digging(block7_digging),
    .block8_out(block8_out)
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
    block3_in_hi = 0;
    block4_in = 0;
    block4_state_hi = 0;
    block5_a_hi = 0;
    block5_b = 0;
    block7_ground = 0;
    block8_in_hi = 0;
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
      block3_in_hi = {$random, $random, $random};
      block4_in = $random;
      block4_state_hi = $random;
      block5_a_hi = $random;
      block5_b = $random;
      block7_ground = $random;
      block8_in_hi = {$random, $random, $random, $random};
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{3'b0, block5_overflow}, {3'b0, block7_walk_left}, {3'b0, block7_aaah}, {3'b0, block7_digging}, block8_out};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_sel=%h, block1_data0=%h, block1_data1=%h, block1_data2=%h, block1_data3=%h, block1_data4=%h, block1_data5=%h, block2_in_hi=%h, block3_in_hi=%h, block4_in=%h, block4_state_hi=%h, block5_a_hi=%h, block5_b=%h, block7_ground=%h, block8_in_hi=%h. Got block5_overflow=%h, block7_walk_left=%h, block7_aaah=%h, block7_digging=%h, block8_out=%h. Expected block5_overflow=%h, block7_walk_left=%h, block7_aaah=%h, block7_digging=%h, block8_out=%h.", $time, reset, block1_sel, block1_data0, block1_data1, block1_data2, block1_data3, block1_data4, block1_data5, block2_in_hi, block3_in_hi, block4_in, block4_state_hi, block5_a_hi, block5_b, block7_ground, block8_in_hi, block5_overflow, block7_walk_left, block7_aaah, block7_digging, block8_out, exp_now[112], exp_now[108], exp_now[104], exp_now[100], exp_now[99:0]);
      end
    end
    if (exp_now[112] !== (exp_now[112] ^ block5_overflow ^ exp_now[112])) begin
      if (errors_block5_overflow == 0) errortime_block5_overflow = $time;
      errors_block5_overflow++;
    end
    if (exp_now[108] !== (exp_now[108] ^ block7_walk_left ^ exp_now[108])) begin
      if (errors_block7_walk_left == 0) errortime_block7_walk_left = $time;
      errors_block7_walk_left++;
    end
    if (exp_now[104] !== (exp_now[104] ^ block7_aaah ^ exp_now[104])) begin
      if (errors_block7_aaah == 0) errortime_block7_aaah = $time;
      errors_block7_aaah++;
    end
    if (exp_now[100] !== (exp_now[100] ^ block7_digging ^ exp_now[100])) begin
      if (errors_block7_digging == 0) errortime_block7_digging = $time;
      errors_block7_digging++;
    end
    if (exp_now[99:0] !== (exp_now[99:0] ^ block8_out ^ exp_now[99:0])) begin
      if (errors_block8_out == 0) errortime_block8_out = $time;
      errors_block8_out++;
    end
    clocks++;
  end

  final begin
    if (errors_block5_overflow) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block5_overflow", errors_block5_overflow, errortime_block5_overflow);
    else $display("Hint: Output '%s' has no mismatches.", "block5_overflow");
    if (errors_block7_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_walk_left", errors_block7_walk_left, errortime_block7_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block7_walk_left");
    if (errors_block7_aaah) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_aaah", errors_block7_aaah, errortime_block7_aaah);
    else $display("Hint: Output '%s' has no mismatches.", "block7_aaah");
    if (errors_block7_digging) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_digging", errors_block7_digging, errortime_block7_digging);
    else $display("Hint: Output '%s' has no mismatches.", "block7_digging");
    if (errors_block8_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out", errors_block8_out, errortime_block8_out);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out");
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
