`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_in;
  logic block2_a;
  logic block3_p1c;
  logic block3_p2a;
  logic block3_p2b;
  logic block3_p2d;
  logic [510:0] block5_data_hi;
  logic block7_c;
  logic block8_state_hi;
  wire [1:0] block8_next_state_ref, block8_next_state_dut;
  wire block8_out_ref, block8_out_dut;

  int errors = 0, errortime = 0, clocks = 0;
  int errors_block8_next_state = 0, errortime_block8_next_state = 0;
  int errors_block8_out = 0, errortime_block8_out = 0;

  RefModule good1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block2_a(block2_a),
    .block3_p1c(block3_p1c),
    .block3_p2a(block3_p2a),
    .block3_p2b(block3_p2b),
    .block3_p2d(block3_p2d),
    .block5_data_hi(block5_data_hi),
    .block7_c(block7_c),
    .block8_state_hi(block8_state_hi),
    .block8_next_state(block8_next_state_ref),
    .block8_out(block8_out_ref)
  );

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block2_a(block2_a),
    .block3_p1c(block3_p1c),
    .block3_p2a(block3_p2a),
    .block3_p2b(block3_p2b),
    .block3_p2d(block3_p2d),
    .block5_data_hi(block5_data_hi),
    .block7_c(block7_c),
    .block8_state_hi(block8_state_hi),
    .block8_next_state(block8_next_state_dut),
    .block8_out(block8_out_dut)
  );

  initial begin
    reset = 1;
    block1_in = 0;
    block2_a = 0;
    block3_p1c = 0;
    block3_p2a = 0;
    block3_p2b = 0;
    block3_p2d = 0;
    block5_data_hi = 0;
    block7_c = 0;
    block8_state_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in = $random;
      block2_a = $random;
      block3_p1c = $random;
      block3_p2a = $random;
      block3_p2b = $random;
      block3_p2d = $random;
      block5_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block7_c = $random;
      block8_state_hi = $random;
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
