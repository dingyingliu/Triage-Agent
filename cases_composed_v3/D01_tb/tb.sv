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
  logic [98:0] block3_in_hi;
  logic block5_d;
  logic block6_state_hi;
  wire [1:0] block6_next_state;
  wire block6_out;

  // expected outputs {block6_next_state, block6_out}, one word per sample (both clock edges), each output padded to whole hex digits
  logic [7:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [7:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block6_next_state = 0, errortime_block6_next_state = 0;
  int errors_block6_out = 0, errortime_block6_out = 0;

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
    .block3_in_hi(block3_in_hi),
    .block5_d(block5_d),
    .block6_state_hi(block6_state_hi),
    .block6_next_state(block6_next_state),
    .block6_out(block6_out)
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
    block3_in_hi = 0;
    block5_d = 0;
    block6_state_hi = 0;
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
      block3_in_hi = {$random, $random, $random, $random};
      block5_d = $random;
      block6_state_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {{2'b0, block6_next_state}, {3'b0, block6_out}};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_sel=%h, block1_data0=%h, block1_data1=%h, block1_data2=%h, block1_data3=%h, block1_data4=%h, block1_data5=%h, block3_in_hi=%h, block5_d=%h, block6_state_hi=%h. Got block6_next_state=%h, block6_out=%h. Expected block6_next_state=%h, block6_out=%h.", $time, reset, block1_sel, block1_data0, block1_data1, block1_data2, block1_data3, block1_data4, block1_data5, block3_in_hi, block5_d, block6_state_hi, block6_next_state, block6_out, exp_now[5:4], exp_now[0]);
      end
    end
    if (exp_now[5:4] !== (exp_now[5:4] ^ block6_next_state ^ exp_now[5:4])) begin
      if (errors_block6_next_state == 0) errortime_block6_next_state = $time;
      errors_block6_next_state++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block6_out ^ exp_now[0])) begin
      if (errors_block6_out == 0) errortime_block6_out = $time;
      errors_block6_out++;
    end
    clocks++;
  end

  final begin
    if (errors_block6_next_state) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_next_state", errors_block6_next_state, errortime_block6_next_state);
    else $display("Hint: Output '%s' has no mismatches.", "block6_next_state");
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
