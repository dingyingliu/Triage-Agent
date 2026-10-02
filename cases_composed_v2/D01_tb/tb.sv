`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_a;
  logic block1_b;
  logic block2_bump_left;
  logic [6:0] block3_in_hi;
  logic [28:0] block4_in_hi;
  logic [28:0] block5_train_history_hi;
  wire block6_cout;
  wire block6_sum;

  // expected outputs {block6_cout, block6_sum}, one word per sample (both clock edges)
  logic [1:0] expected [0:6007];
  initial $readmemh("expected.mem", expected);
  logic [1:0] exp_now, got_now;

  int errors = 0, errortime = 0, clocks = 0, shown = 0;
  int errors_block6_cout = 0, errortime_block6_cout = 0;
  int errors_block6_sum = 0, errortime_block6_sum = 0;

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block2_bump_left(block2_bump_left),
    .block3_in_hi(block3_in_hi),
    .block4_in_hi(block4_in_hi),
    .block5_train_history_hi(block5_train_history_hi),
    .block6_cout(block6_cout),
    .block6_sum(block6_sum)
  );

  initial begin
    reset = 1;
    block1_a = 0;
    block1_b = 0;
    block2_bump_left = 0;
    block3_in_hi = 0;
    block4_in_hi = 0;
    block5_train_history_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_a = $random;
      block1_b = $random;
      block2_bump_left = $random;
      block3_in_hi = $random;
      block4_in_hi = $random;
      block5_train_history_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    #2 $finish;
  end

  always @(posedge clk, negedge clk) begin
    exp_now = expected[clocks];
    got_now = {block6_cout, block6_sum};
    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin
      if (errors == 0) errortime = $time;
      errors++;
      if (shown < 5) begin
        shown++;
        $display("Mismatch at time %0d. Inputs reset=%h, block1_a=%h, block1_b=%h, block2_bump_left=%h, block3_in_hi=%h, block4_in_hi=%h, block5_train_history_hi=%h. Got block6_cout=%h, block6_sum=%h. Expected block6_cout=%h, block6_sum=%h.", $time, reset, block1_a, block1_b, block2_bump_left, block3_in_hi, block4_in_hi, block5_train_history_hi, block6_cout, block6_sum, exp_now[1], exp_now[0]);
      end
    end
    if (exp_now[1] !== (exp_now[1] ^ block6_cout ^ exp_now[1])) begin
      if (errors_block6_cout == 0) errortime_block6_cout = $time;
      errors_block6_cout++;
    end
    if (exp_now[0] !== (exp_now[0] ^ block6_sum ^ exp_now[0])) begin
      if (errors_block6_sum == 0) errortime_block6_sum = $time;
      errors_block6_sum++;
    end
    clocks++;
  end

  final begin
    if (errors_block6_cout) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_cout", errors_block6_cout, errortime_block6_cout);
    else $display("Hint: Output '%s' has no mismatches.", "block6_cout");
    if (errors_block6_sum) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block6_sum", errors_block6_sum, errortime_block6_sum);
    else $display("Hint: Output '%s' has no mismatches.", "block6_sum");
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
