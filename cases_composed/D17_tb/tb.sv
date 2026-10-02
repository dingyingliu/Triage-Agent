`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic block1_a;
  logic block1_b;
  logic block1_c;
  logic block1_d;
  logic block1_e;
  logic block2_a;
  logic [6:0] block3_d_hi;
  logic [14:0] block4_a_hi;
  logic [14:0] block4_b_hi;
  logic [15:0] block4_c;
  logic [7:0] block4_d_hi;
  logic [15:0] block4_e;
  logic [14:0] block4_f_hi;
  logic [15:0] block4_h;
  logic [14:0] block4_i_hi;
  logic [3:0] block4_sel;
  logic block5_load;
  logic [98:0] block5_data_hi;
  logic [6:0] block6_b_hi;
  logic [6:0] block6_c_hi;
  logic [7:0] block6_d;
  logic block7_cin;
  logic block8_a;
  wire block7_cout_ref, block7_cout_dut;
  wire block8_out_and_ref, block8_out_and_dut;
  wire block8_out_or_ref, block8_out_or_dut;
  wire block8_out_xor_ref, block8_out_xor_dut;
  wire block8_out_nand_ref, block8_out_nand_dut;
  wire block8_out_nor_ref, block8_out_nor_dut;
  wire block8_out_xnor_ref, block8_out_xnor_dut;
  wire block8_out_anotb_ref, block8_out_anotb_dut;

  int errors = 0, errortime = 0, clocks = 0;
  int errors_block7_cout = 0, errortime_block7_cout = 0;
  int errors_block8_out_and = 0, errortime_block8_out_and = 0;
  int errors_block8_out_or = 0, errortime_block8_out_or = 0;
  int errors_block8_out_xor = 0, errortime_block8_out_xor = 0;
  int errors_block8_out_nand = 0, errortime_block8_out_nand = 0;
  int errors_block8_out_nor = 0, errortime_block8_out_nor = 0;
  int errors_block8_out_xnor = 0, errortime_block8_out_xnor = 0;
  int errors_block8_out_anotb = 0, errortime_block8_out_anotb = 0;

  RefModule good1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block1_c(block1_c),
    .block1_d(block1_e),
    .block1_e(block1_e),
    .block2_a(block2_a),
    .block3_d_hi(block3_d_hi),
    .block4_a_hi(block4_a_hi),
    .block4_b_hi(block4_b_hi),
    .block4_c(block4_c),
    .block4_d_hi(block4_d_hi),
    .block4_e(block4_e),
    .block4_f_hi(block4_f_hi),
    .block4_h(block4_h),
    .block4_i_hi(block4_i_hi),
    .block4_sel(block4_sel),
    .block5_load(block5_load),
    .block5_data_hi(block5_data_hi),
    .block6_b_hi(block6_b_hi),
    .block6_c_hi(block6_c_hi),
    .block6_d(block6_d),
    .block7_cin(block7_cin),
    .block8_a(block8_a),
    .block7_cout(block7_cout_ref),
    .block8_out_and(block8_out_and_ref),
    .block8_out_or(block8_out_or_ref),
    .block8_out_xor(block8_out_xor_ref),
    .block8_out_nand(block8_out_nand_ref),
    .block8_out_nor(block8_out_nor_ref),
    .block8_out_xnor(block8_out_xnor_ref),
    .block8_out_anotb(block8_out_anotb_ref)
  );

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_a(block1_a),
    .block1_b(block1_b),
    .block1_c(block1_c),
    .block1_d(block1_d),
    .block1_e(block1_e),
    .block2_a(block2_a),
    .block3_d_hi(block3_d_hi),
    .block4_a_hi(block4_a_hi),
    .block4_b_hi(block4_b_hi),
    .block4_c(block4_c),
    .block4_d_hi(block4_d_hi),
    .block4_e(block4_e),
    .block4_f_hi(block4_f_hi),
    .block4_h(block4_h),
    .block4_i_hi(block4_i_hi),
    .block4_sel(block4_sel),
    .block5_load(block5_load),
    .block5_data_hi(block5_data_hi),
    .block6_b_hi(block6_b_hi),
    .block6_c_hi(block6_c_hi),
    .block6_d(block6_d),
    .block7_cin(block7_cin),
    .block8_a(block8_a),
    .block7_cout(block7_cout_dut),
    .block8_out_and(block8_out_and_dut),
    .block8_out_or(block8_out_or_dut),
    .block8_out_xor(block8_out_xor_dut),
    .block8_out_nand(block8_out_nand_dut),
    .block8_out_nor(block8_out_nor_dut),
    .block8_out_xnor(block8_out_xnor_dut),
    .block8_out_anotb(block8_out_anotb_dut)
  );

  initial begin
    reset = 1;
    block1_a = 0;
    block1_b = 0;
    block1_c = 0;
    block1_d = 0;
    block1_e = 0;
    block2_a = 0;
    block3_d_hi = 0;
    block4_a_hi = 0;
    block4_b_hi = 0;
    block4_c = 0;
    block4_d_hi = 0;
    block4_e = 0;
    block4_f_hi = 0;
    block4_h = 0;
    block4_i_hi = 0;
    block4_sel = 0;
    block5_load = 0;
    block5_data_hi = 0;
    block6_b_hi = 0;
    block6_c_hi = 0;
    block6_d = 0;
    block7_cin = 0;
    block8_a = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_a = $random;
      block1_b = $random;
      block1_c = $random;
      block1_d = $random;
      block1_e = $random;
      block2_a = $random;
      block3_d_hi = $random;
      block4_a_hi = $random;
      block4_b_hi = $random;
      block4_c = $random;
      block4_d_hi = $random;
      block4_e = $random;
      block4_f_hi = $random;
      block4_h = $random;
      block4_i_hi = $random;
      block4_sel = $random;
      block5_load = $random;
      block5_data_hi = {$random, $random, $random, $random};
      block6_b_hi = $random;
      block6_c_hi = $random;
      block6_d = $random;
      block7_cin = $random;
      block8_a = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    $finish;
  end

  wire tb_match = ({block7_cout_ref, block8_out_and_ref, block8_out_or_ref, block8_out_xor_ref, block8_out_nand_ref, block8_out_nor_ref, block8_out_xnor_ref, block8_out_anotb_ref} === ({block7_cout_ref, block8_out_and_ref, block8_out_or_ref, block8_out_xor_ref, block8_out_nand_ref, block8_out_nor_ref, block8_out_xnor_ref, block8_out_anotb_ref} ^ {block7_cout_dut, block8_out_and_dut, block8_out_or_dut, block8_out_xor_dut, block8_out_nand_dut, block8_out_nor_dut, block8_out_xnor_dut, block8_out_anotb_dut} ^ {block7_cout_ref, block8_out_and_ref, block8_out_or_ref, block8_out_xor_ref, block8_out_nand_ref, block8_out_nor_ref, block8_out_xnor_ref, block8_out_anotb_ref}));

  always @(posedge clk, negedge clk) begin
    clocks++;
    if (!tb_match) begin
      if (errors == 0) errortime = $time;
      errors++;
    end
    if (block7_cout_ref !== (block7_cout_ref ^ block7_cout_dut ^ block7_cout_ref)) begin
      if (errors_block7_cout == 0) errortime_block7_cout = $time;
      errors_block7_cout++;
    end
    if (block8_out_and_ref !== (block8_out_and_ref ^ block8_out_and_dut ^ block8_out_and_ref)) begin
      if (errors_block8_out_and == 0) errortime_block8_out_and = $time;
      errors_block8_out_and++;
    end
    if (block8_out_or_ref !== (block8_out_or_ref ^ block8_out_or_dut ^ block8_out_or_ref)) begin
      if (errors_block8_out_or == 0) errortime_block8_out_or = $time;
      errors_block8_out_or++;
    end
    if (block8_out_xor_ref !== (block8_out_xor_ref ^ block8_out_xor_dut ^ block8_out_xor_ref)) begin
      if (errors_block8_out_xor == 0) errortime_block8_out_xor = $time;
      errors_block8_out_xor++;
    end
    if (block8_out_nand_ref !== (block8_out_nand_ref ^ block8_out_nand_dut ^ block8_out_nand_ref)) begin
      if (errors_block8_out_nand == 0) errortime_block8_out_nand = $time;
      errors_block8_out_nand++;
    end
    if (block8_out_nor_ref !== (block8_out_nor_ref ^ block8_out_nor_dut ^ block8_out_nor_ref)) begin
      if (errors_block8_out_nor == 0) errortime_block8_out_nor = $time;
      errors_block8_out_nor++;
    end
    if (block8_out_xnor_ref !== (block8_out_xnor_ref ^ block8_out_xnor_dut ^ block8_out_xnor_ref)) begin
      if (errors_block8_out_xnor == 0) errortime_block8_out_xnor = $time;
      errors_block8_out_xnor++;
    end
    if (block8_out_anotb_ref !== (block8_out_anotb_ref ^ block8_out_anotb_dut ^ block8_out_anotb_ref)) begin
      if (errors_block8_out_anotb == 0) errortime_block8_out_anotb = $time;
      errors_block8_out_anotb++;
    end
  end

  final begin
    if (errors_block7_cout) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block7_cout", errors_block7_cout, errortime_block7_cout);
    else $display("Hint: Output '%s' has no mismatches.", "block7_cout");
    if (errors_block8_out_and) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out_and", errors_block8_out_and, errortime_block8_out_and);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out_and");
    if (errors_block8_out_or) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out_or", errors_block8_out_or, errortime_block8_out_or);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out_or");
    if (errors_block8_out_xor) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out_xor", errors_block8_out_xor, errortime_block8_out_xor);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out_xor");
    if (errors_block8_out_nand) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out_nand", errors_block8_out_nand, errortime_block8_out_nand);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out_nand");
    if (errors_block8_out_nor) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out_nor", errors_block8_out_nor, errortime_block8_out_nor);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out_nor");
    if (errors_block8_out_xnor) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out_xnor", errors_block8_out_xnor, errortime_block8_out_xnor);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out_xnor");
    if (errors_block8_out_anotb) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block8_out_anotb", errors_block8_out_anotb, errortime_block8_out_anotb);
    else $display("Hint: Output '%s' has no mismatches.", "block8_out_anotb");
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
