`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_x;
  logic block1_y;
  logic [31:0] block2_train_history;
  logic block4_load;
  logic [479:0] block4_data_hi;
  logic [1021:0] block7_in_hi;
  wire [1:0] block8_next_state_ref, block8_next_state_dut;
  wire block8_out_ref, block8_out_dut;

  int errors = 0, errortime = 0, clocks = 0;
  int errors_block8_next_state = 0, errortime_block8_next_state = 0;
  int errors_block8_out = 0, errortime_block8_out = 0;

  RefModule good1 (
    .clk(clk),
    .reset(reset),
    .block1_x(block1_x),
    .block1_y(block1_y),
    .block2_train_history(block2_train_history),
    .block4_load(block4_load),
    .block4_data_hi(block4_data_hi),
    .block7_in_hi(block7_in_hi),
    .block8_next_state(block8_next_state_ref),
    .block8_out(block8_out_ref)
  );

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_x(block1_x),
    .block1_y(block1_y),
    .block2_train_history(block2_train_history),
    .block4_load(block4_load),
    .block4_data_hi(block4_data_hi),
    .block7_in_hi(block7_in_hi),
    .block8_next_state(block8_next_state_dut),
    .block8_out(block8_out_dut)
  );

  initial begin
    reset = 1;
    block1_x = 0;
    block1_y = 0;
    block2_train_history = 0;
    block4_load = 0;
    block4_data_hi = 0;
    block7_in_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_x = $random;
      block1_y = $random;
      block2_train_history = $random;
      block4_load = $random;
      block4_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block7_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    $finish;
  end

  wire tb_match = ({block8_next_state_ref, block8_out_ref} === ({block8_next_state_ref, block8_out_ref} ^ {block8_next_state_dut, block8_out_dut} ^ {block8_next_state_ref, block8_out_ref}));

  always @(posedge clk, negedge clk) begin
    clocks++;
    if (!tb_match) begin
      if (errors == 0) errortime = $time;
      errors++;
    end
    if (block8_next_state_ref !== (block8_next_state_ref ^ block8_next_state_dut ^ block8_next_state_ref)) begin
      if (errors_block8_next_state == 0) errortime_block8_next_state = $time;
      errors_block8_next_state++;
    end
    if (block8_out_ref !== (block8_out_ref ^ block8_out_dut ^ block8_out_ref)) begin
      if (errors_block8_out == 0) errortime_block8_out = $time;
      errors_block8_out++;
    end
  end

  final begin
    if (errors_block8_next_state) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_next_state", errors_block8_next_state, errortime_block8_next_state);
    else $display("Hint: Output '%s' has no mismatches.", "block8_next_state");
    if (errors_block8_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out", errors_block8_out, errortime_block8_out);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out");
    $display("Hint: Total mismatched samples is %1d out of %1d samples\n", errors, clocks);
    $display("Simulation finished at %0d ps", $time);
    $display("Mismatches: %1d in %1d samples", errors, clocks);
  end

  initial begin
    #1000000
    $display("TIMEOUT");
    $finish();
  end

endmodule
