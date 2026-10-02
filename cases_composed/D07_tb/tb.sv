`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_x3;
  logic block1_x2;
  logic block1_x1;
  logic [98:0] block2_in_hi;
  logic [6:0] block3_in_hi;
  logic block4_c;
  logic [6:0] block6_a_hi;
  logic [6:0] block6_b_hi;
  logic [7:0] block6_c;
  logic [7:0] block6_d;
  logic [6:0] block7_b_hi;
  logic [2:0] block9_x_hi;
  logic [1:0] block11_a_hi;
  logic block12_state_hi;
  wire [1:0] block12_next_state_ref, block12_next_state_dut;
  wire block12_out_ref, block12_out_dut;

  int errors = 0, errortime = 0, clocks = 0;
  int errors_block12_next_state = 0, errortime_block12_next_state = 0;
  int errors_block12_out = 0, errortime_block12_out = 0;

  RefModule good1 (
    .clk(clk),
    .reset(reset),
    .block1_x3(block1_x3),
    .block1_x2(block1_x2),
    .block1_x1(block1_x1),
    .block2_in_hi(block2_in_hi),
    .block3_in_hi(block3_in_hi),
    .block4_c(block4_c),
    .block6_a_hi(block6_a_hi),
    .block6_b_hi(block6_b_hi),
    .block6_c(block6_c),
    .block6_d(block6_d),
    .block7_b_hi(block7_b_hi),
    .block9_x_hi(block9_x_hi),
    .block11_a_hi(block11_a_hi),
    .block12_state_hi(block12_state_hi),
    .block12_next_state(block12_next_state_ref),
    .block12_out(block12_out_ref)
  );

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_x3(block1_x3),
    .block1_x2(block1_x2),
    .block1_x1(block1_x1),
    .block2_in_hi(~block2_in_hi),
    .block3_in_hi(block3_in_hi),
    .block4_c(block4_c),
    .block6_a_hi(block6_a_hi),
    .block6_b_hi(block6_b_hi),
    .block6_c(block6_c),
    .block6_d(block6_d),
    .block7_b_hi(block7_b_hi),
    .block9_x_hi(block9_x_hi),
    .block11_a_hi(block11_a_hi),
    .block12_state_hi(block12_state_hi),
    .block12_next_state(block12_next_state_dut),
    .block12_out(block12_out_dut)
  );

  initial begin
    reset = 1;
    block1_x3 = 0;
    block1_x2 = 0;
    block1_x1 = 0;
    block2_in_hi = 0;
    block3_in_hi = 0;
    block4_c = 0;
    block6_a_hi = 0;
    block6_b_hi = 0;
    block6_c = 0;
    block6_d = 0;
    block7_b_hi = 0;
    block9_x_hi = 0;
    block11_a_hi = 0;
    block12_state_hi = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_x3 = $random;
      block1_x2 = $random;
      block1_x1 = $random;
      block2_in_hi = {$random, $random, $random, $random};
      block3_in_hi = $random;
      block4_c = $random;
      block6_a_hi = $random;
      block6_b_hi = $random;
      block6_c = $random;
      block6_d = $random;
      block7_b_hi = $random;
      block9_x_hi = $random;
      block11_a_hi = $random;
      block12_state_hi = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    $finish;
  end

  wire tb_match = ({block12_next_state_ref, block12_out_ref} === ({block12_next_state_ref, block12_out_ref} ^ {block12_next_state_dut, block12_out_dut} ^ {block12_next_state_ref, block12_out_ref}));

  always @(posedge clk, negedge clk) begin
    clocks++;
    if (!tb_match) begin
      if (errors == 0) errortime = $time;
      errors++;
    end
    if (block12_next_state_ref !== (block12_next_state_ref ^ block12_next_state_dut ^ block12_next_state_ref)) begin
      if (errors_block12_next_state == 0) errortime_block12_next_state = $time;
      errors_block12_next_state++;
    end
    if (block12_out_ref !== (block12_out_ref ^ block12_out_dut ^ block12_out_ref)) begin
      if (errors_block12_out == 0) errortime_block12_out = $time;
      errors_block12_out++;
    end
  end

  final begin
    if (errors_block12_next_state) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block12_next_state", errors_block12_next_state, errortime_block12_next_state);
    else $display("Hint: Output '%s' has no mismatches.", "block12_next_state");
    if (errors_block12_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block12_out", errors_block12_out, errortime_block12_out);
    else $display("Hint: Output '%s' has no mismatches.", "block12_out");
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
