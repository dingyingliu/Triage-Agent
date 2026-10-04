`timescale 1 ps / 1 ps

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic [3:0] block1_in;
  logic [6:0] block2_code_hi;
  logic [30:0] block3_in_hi;
  logic block4_mode;
  logic [1:0] block5_A;
  logic block5_B_hi;
  logic block6_a;
  logic block6_b;
  logic block6_c;
  logic block7_mode;
  logic block7_too_hot;
  logic [98:0] block8_in_hi;
  logic [1022:0] block9_in_hi;
  logic [7:0] block9_sel;
  logic [6:0] block10_a_hi;
  logic [7:0] block10_b;
  logic block11_mode;
  logic [98:0] block12_in_hi;
  logic [1:0] block13_a_hi;
  logic [2:0] block13_b;
  logic block14_predict_taken;
  logic [30:0] block14_train_history_hi;
  logic [6:0] block15_in_hi;
  logic [6:0] block18_a_hi;
  logic [7:0] block18_b;
  logic [1:0] block19_state;
  logic [1:0] block20_state;
  logic [6:0] block21_d_hi;
  logic [1:0] block24_a_hi;
  logic [98:0] block26_in_hi;
  logic [253:0] block28_in_hi;
  logic block32_e;
  logic block33_a;
  logic block33_d;
  logic [1:0] block34_state;
  logic [5:0] block35_in_hi;
  logic block36_a;
  logic block36_b;
  logic block36_c;
  logic block37_load;
  logic [510:0] block37_data_hi;
  logic [6:0] block38_in_hi;
  logic block39_c;
  logic block41_b;
  logic [6:0] block42_in_hi;
  logic block44_c;
  logic block45_A_hi;
  logic [1:0] block46_state;
  logic block47_c;
  logic block47_d;
  logic block50_bump_right;
  logic block51_bump_left;
  logic block53_in;
  logic block53_state_hi;
  logic [7:0] block54_a;
  logic [5:0] block54_b_hi;
  logic [6:0] block56_code_hi;
  logic [98:0] block59_in_hi;
  logic [6:0] block60_in_hi;
  logic [1:0] block64_a_hi;
  logic [1:0] block64_b_hi;
  logic block66_x2;
  logic [6:0] block67_a_hi;
  logic [7:0] block67_b;
  logic block69_bump_left;
  logic block69_ground;
  logic block70_a;
  logic block71_load;
  logic [510:0] block71_data_hi;
  logic [1022:0] block72_in_hi;
  logic [7:0] block72_sel;
  logic [1:0] block74_a_hi;
  logic [1:0] block74_b_hi;
  logic block75_ground;
  logic [7:0] block76_a;
  logic [1:0] block76_b_hi;
  logic [6:0] block78_in_hi;
  logic block79_ground;
  logic [1:0] block81_a_hi;
  logic block84_j;
  logic block85_p1b;
  logic block85_p1d;
  logic block85_p1e;
  logic block85_p1f;
  logic block85_p2a;
  logic block85_p2b;
  logic [1:0] block86_a_hi;
  logic [2:0] block86_b;
  logic [1:0] block87_a_hi;
  logic [1017:0] block89_in_hi;
  logic [5:0] block89_sel_hi;
  logic [7:0] block90_a;
  logic [7:0] block90_b;
  logic [7:0] block90_c;
  logic [6:0] block90_d_hi;
  logic block91_b;
  logic [6:0] block92_d_hi;
  logic block93_x;
  logic block94_x1;
  logic block95_ground;
  logic block96_x2;
  logic [253:0] block98_in_hi;
  logic block99_a;
  logic block99_d;
  logic [14:0] block100_a_hi;
  logic [14:0] block100_b_hi;
  logic [14:0] block100_d_hi;
  logic [14:0] block100_e_hi;
  logic [14:0] block100_f_hi;
  logic [14:0] block100_g_hi;
  logic [15:0] block100_h;
  logic [14:0] block100_i_hi;
  logic [2:0] block100_sel_hi;
  logic block101_a;
  logic block103_a;
  logic [2:0] block104_a;
  logic [1:0] block104_b_hi;
  logic [1:0] block105_in_hi;
  logic [6:0] block106_d_hi;
  logic [1015:0] block107_in_hi;
  logic [6:0] block107_sel_hi;
  logic [1:0] block108_A;
  logic block109_b;
  logic block109_cin;
  logic block110_a;
  logic block111_x1;
  logic block112_in_hi;
  logic [6:0] block114_d_hi;
  logic [2:0] block115_in_hi;
  logic [2:0] block116_sel;
  logic [2:0] block116_data0_hi;
  logic [3:0] block116_data1;
  logic [3:0] block116_data2;
  logic [2:0] block116_data3_hi;
  logic [2:0] block116_data4_hi;
  logic [3:0] block116_data5;
  logic [98:0] block119_in_hi;
  logic [1:0] block120_state;
  logic [154:0] block121_in_hi;
  logic [6:0] block123_b_hi;
  logic [7:0] block123_c;
  logic [7:0] block123_d;
  logic [23:0] block124_in_hi;
  logic block126_b;
  logic block127_too_cold;
  logic block127_too_hot;
  logic [6:0] block129_in_hi;
  logic block133_in3;
  logic [6:0] block134_in_hi;
  logic [1:0] block138_in_hi;
  logic block139_in2;
  logic [6:0] block140_in_hi;
  logic [1:0] block141_state;
  logic [251:0] block142_in_hi;
  logic [253:0] block143_in_hi;
  logic block144_d;
  logic [91:0] block145_in_hi;
  logic [510:0] block146_data_hi;
  logic block147_j;
  logic block148_c;
  logic block150_ground;
  logic block150_dig;
  logic block151_bump_right;
  logic [1:0] block152_A;
  logic block152_B_hi;
  logic [510:0] block153_data_hi;
  logic block154_bump_left;
  logic block154_bump_right;
  logic block154_ground;
  logic block156_b;
  logic [1:0] block159_in_hi;
  logic [6:0] block161_d_hi;
  logic block163_c;
  logic block163_d;
  logic [31:0] block164_train_history;
  logic [15:0] block165_a;
  logic [14:0] block165_c_hi;
  logic [15:0] block165_d;
  logic [14:0] block165_e_hi;
  logic [15:0] block165_f;
  logic [15:0] block165_g;
  logic [14:0] block165_h_hi;
  logic [11:0] block165_i_hi;
  logic [2:0] block169_in_hi;
  logic [1019:0] block170_in_hi;
  logic [6:0] block170_sel_hi;
  logic block172_load;
  logic [507:0] block172_data_hi;
  logic [3:0] block173_data0;
  logic [2:0] block173_data1_hi;
  logic [2:0] block173_data2_hi;
  logic [3:0] block173_data3;
  logic [2:0] block173_data4_hi;
  logic [2:0] block173_data5_hi;
  logic [1022:0] block175_in_hi;
  logic [6:0] block175_sel_hi;
  logic block176_c;
  logic block177_bump_right;
  logic block178_y;
  logic block179_in1;
  logic [2:0] block181_in_hi;
  logic [2:0] block182_x_hi;
  logic [6:0] block183_in_hi;
  logic block184_y;
  logic [2:0] block185_a;
  logic [1:0] block185_b_hi;
  logic block186_b;
  logic block188_load;
  logic [510:0] block188_data_hi;
  logic [6:0] block189_in_hi;
  logic [1:0] block190_in_hi;
  logic block191_a;
  logic [6:0] block193_a_hi;
  logic [6:0] block193_b_hi;
  logic [91:0] block194_in_hi;
  logic [30:0] block196_in_hi;
  logic block198_a;
  logic block198_b;
  logic block199_load;
  logic [510:0] block199_data_hi;
  logic block200_a;
  logic block200_d;
  logic [1:0] block201_A;
  logic block202_in2;
  logic block203_a;
  logic block203_d;
  logic block204_a;
  logic block205_x2;
  logic block207_predict_valid;
  logic block207_train_mispredicted;
  logic [30:0] block207_train_history_hi;
  logic block208_a;
  logic [6:0] block210_in_hi;
  logic [2:0] block212_x_hi;
  logic [3:0] block213_in_hi;
  logic [6:0] block214_in_hi;
  logic [6:0] block217_b_hi;
  logic [3:0] block217_c_hi;
  logic [7:0] block217_d;
  logic [91:0] block218_in_hi;
  logic [6:0] block219_a_hi;
  logic [7:0] block219_b;
  logic [6:0] block220_in_hi;
  logic block221_too_hot;
  logic [98:0] block223_in_hi;
  logic block224_j;
  logic [2:0] block227_a;
  logic [1:0] block227_b_hi;
  logic [510:0] block228_data_hi;
  logic [1:0] block232_sel_hi;
  logic [3:0] block232_data0;
  logic block232_data1_hi;
  logic [2:0] block232_data2_hi;
  logic [2:0] block232_data4_hi;
  logic [3:0] block232_data5;
  logic block233_in3;
  logic [6:0] block234_in_hi;
  logic block235_e;
  logic [1:0] block237_sel_hi;
  logic [2:0] block237_data1_hi;
  logic [2:0] block237_data2_hi;
  logic [1:0] block237_data3_hi;
  logic [3:0] block237_data4;
  logic [2:0] block237_data5_hi;
  logic block239_p1e;
  logic block239_p1f;
  logic block239_p2d;
  logic [6:0] block240_in_hi;
  logic [30:0] block241_train_history_hi;
  logic [15:0] block242_a;
  logic [14:0] block242_c_hi;
  logic [14:0] block242_d_hi;
  logic [14:0] block242_e_hi;
  logic [15:0] block242_f;
  logic [14:0] block242_h_hi;
  logic [15:0] block242_i;
  logic [2:0] block242_sel_hi;
  logic block247_c;
  logic [253:0] block249_in_hi;
  logic [6:0] block251_d_hi;
  logic [30:0] block252_in_hi;
  logic [97:0] block254_in_hi;
  logic [253:0] block255_in_hi;
  logic block257_a;
  logic [2:0] block258_x_hi;
  logic block259_bump_left;
  logic [1023:0] block260_in;
  logic [6:0] block260_sel_hi;
  logic block261_k;
  logic [6:0] block263_in_hi;
  logic [2:0] block264_a;
  logic [1:0] block264_b_hi;
  logic block265_b;
  logic block43_in;
  logic block51_bump_right;
  logic block51_ground;
  logic block51_dig;
  logic block57_bump_left;
  logic block57_bump_right;
  logic block57_ground;
  logic block57_dig;
  logic block58_a;
  logic block58_b;
  logic block69_bump_right;
  logic block69_dig;
  logic [3:0] block137_in;
  logic block151_bump_left;
  logic block151_ground;
  logic block151_dig;
  logic block167_bump_left;
  logic block167_bump_right;
  logic block167_ground;
  logic block177_bump_left;
  logic block177_ground;
  logic block177_dig;
  logic block236_in;
  logic block248_in;
  wire block42_done_ref, block42_done_dut;
  wire block49_out_ref, block49_out_dut;
  wire block50_walk_left_ref, block50_walk_left_dut;
  wire block50_walk_right_ref, block50_walk_right_dut;
  wire block52_out_ref, block52_out_dut;
  wire [1:0] block55_out_ref, block55_out_dut;
  wire [3:0] block56_out_ref, block56_out_dut;
  wire block56_valid_ref, block56_valid_dut;
  wire block57_walk_left_ref, block57_walk_left_dut;
  wire block57_aaah_ref, block57_aaah_dut;
  wire [7:0] block67_s_ref, block67_s_dut;
  wire [31:0] block135_out_ref, block135_out_dut;
  wire block150_walk_left_ref, block150_walk_left_dut;
  wire block150_walk_right_ref, block150_walk_right_dut;
  wire block150_digging_ref, block150_digging_dut;
  wire block166_Q_ref, block166_Q_dut;
  wire block176_out_ref, block176_out_dut;
  wire [24:0] block235_out_ref, block235_out_dut;
  wire [24:0] block247_out_ref, block247_out_dut;
  wire block257_out_anotb_ref, block257_out_anotb_dut;
  wire block258_f_ref, block258_f_dut;
  wire block259_walk_left_ref, block259_walk_left_dut;
  wire block259_walk_right_ref, block259_walk_right_dut;
  wire [1:0] block262_out_ref, block262_out_dut;
  wire [2:0] block263_pos_ref, block263_pos_dut;
  wire [2:0] block264_out_or_bitwise_ref, block264_out_or_bitwise_dut;
  wire block264_out_or_logical_ref, block264_out_or_logical_dut;
  wire [5:0] block264_out_not_ref, block264_out_not_dut;
  wire block265_out_assign_ref, block265_out_assign_dut;
  wire block265_out_always_comb_ref, block265_out_always_comb_dut;
  wire block265_out_always_ff_ref, block265_out_always_ff_dut;

  int errors = 0, errortime = 0, clocks = 0;
  int errors_block42_done = 0, errortime_block42_done = 0;
  int errors_block49_out = 0, errortime_block49_out = 0;
  int errors_block50_walk_left = 0, errortime_block50_walk_left = 0;
  int errors_block50_walk_right = 0, errortime_block50_walk_right = 0;
  int errors_block52_out = 0, errortime_block52_out = 0;
  int errors_block55_out = 0, errortime_block55_out = 0;
  int errors_block56_out = 0, errortime_block56_out = 0;
  int errors_block56_valid = 0, errortime_block56_valid = 0;
  int errors_block57_walk_left = 0, errortime_block57_walk_left = 0;
  int errors_block57_aaah = 0, errortime_block57_aaah = 0;
  int errors_block67_s = 0, errortime_block67_s = 0;
  int errors_block135_out = 0, errortime_block135_out = 0;
  int errors_block150_walk_left = 0, errortime_block150_walk_left = 0;
  int errors_block150_walk_right = 0, errortime_block150_walk_right = 0;
  int errors_block150_digging = 0, errortime_block150_digging = 0;
  int errors_block166_Q = 0, errortime_block166_Q = 0;
  int errors_block176_out = 0, errortime_block176_out = 0;
  int errors_block235_out = 0, errortime_block235_out = 0;
  int errors_block247_out = 0, errortime_block247_out = 0;
  int errors_block257_out_anotb = 0, errortime_block257_out_anotb = 0;
  int errors_block258_f = 0, errortime_block258_f = 0;
  int errors_block259_walk_left = 0, errortime_block259_walk_left = 0;
  int errors_block259_walk_right = 0, errortime_block259_walk_right = 0;
  int errors_block262_out = 0, errortime_block262_out = 0;
  int errors_block263_pos = 0, errortime_block263_pos = 0;
  int errors_block264_out_or_bitwise = 0, errortime_block264_out_or_bitwise = 0;
  int errors_block264_out_or_logical = 0, errortime_block264_out_or_logical = 0;
  int errors_block264_out_not = 0, errortime_block264_out_not = 0;
  int errors_block265_out_assign = 0, errortime_block265_out_assign = 0;
  int errors_block265_out_always_comb = 0, errortime_block265_out_always_comb = 0;
  int errors_block265_out_always_ff = 0, errortime_block265_out_always_ff = 0;

  RefModule good1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block2_code_hi(block2_code_hi),
    .block3_in_hi(block3_in_hi),
    .block4_mode(block4_mode),
    .block5_A(block5_A),
    .block5_B_hi(block5_B_hi),
    .block6_a(block6_a),
    .block6_b(block6_b),
    .block6_c(block6_c),
    .block7_mode(block7_mode),
    .block7_too_hot(block7_too_hot),
    .block8_in_hi(block8_in_hi),
    .block9_in_hi(block9_in_hi),
    .block9_sel(block9_sel),
    .block10_a_hi(block10_a_hi),
    .block10_b(block10_b),
    .block11_mode(block11_mode),
    .block12_in_hi(block12_in_hi),
    .block13_a_hi(block13_a_hi),
    .block13_b(block13_b),
    .block14_predict_taken(block14_predict_taken),
    .block14_train_history_hi(block14_train_history_hi),
    .block15_in_hi(block15_in_hi),
    .block18_a_hi(block18_a_hi),
    .block18_b(block18_b),
    .block19_state(block19_state),
    .block20_state(block20_state),
    .block21_d_hi(block21_d_hi),
    .block24_a_hi(block24_a_hi),
    .block26_in_hi(block26_in_hi),
    .block28_in_hi(block28_in_hi),
    .block32_e(block32_e),
    .block33_a(block33_a),
    .block33_d(block33_d),
    .block34_state(block34_state),
    .block35_in_hi(block35_in_hi),
    .block36_a(block36_a),
    .block36_b(block36_b),
    .block36_c(block36_c),
    .block37_load(block37_load),
    .block37_data_hi(block37_data_hi),
    .block38_in_hi(block38_in_hi),
    .block39_c(block39_c),
    .block41_b(block41_b),
    .block42_in_hi(block42_in_hi),
    .block44_c(block44_c),
    .block45_A_hi(block45_A_hi),
    .block46_state(block46_state),
    .block47_c(block47_c),
    .block47_d(block47_d),
    .block50_bump_right(block50_bump_right),
    .block51_bump_left(block51_bump_left),
    .block53_in(block53_in),
    .block53_state_hi(block53_state_hi),
    .block54_a(block54_a),
    .block54_b_hi(block54_b_hi),
    .block56_code_hi(block56_code_hi),
    .block59_in_hi(block59_in_hi),
    .block60_in_hi(block60_in_hi),
    .block64_a_hi(block64_a_hi),
    .block64_b_hi(block64_b_hi),
    .block66_x2(block66_x2),
    .block67_a_hi(block67_a_hi),
    .block67_b(block67_b),
    .block69_bump_left(block69_bump_left),
    .block69_ground(block69_ground),
    .block70_a(block70_a),
    .block71_load(block71_load),
    .block71_data_hi(block71_data_hi),
    .block72_in_hi(block72_in_hi),
    .block72_sel(block72_sel),
    .block74_a_hi(block74_a_hi),
    .block74_b_hi(block74_b_hi),
    .block75_ground(block75_ground),
    .block76_a(block76_a),
    .block76_b_hi(block76_b_hi),
    .block78_in_hi(block78_in_hi),
    .block79_ground(block79_ground),
    .block81_a_hi(block81_a_hi),
    .block84_j(block84_j),
    .block85_p1b(block85_p1b),
    .block85_p1d(block85_p1d),
    .block85_p1e(block85_p1e),
    .block85_p1f(block85_p1f),
    .block85_p2a(block85_p2a),
    .block85_p2b(block85_p2b),
    .block86_a_hi(block86_a_hi),
    .block86_b(block86_b),
    .block87_a_hi(block87_a_hi),
    .block89_in_hi(block89_in_hi),
    .block89_sel_hi(block89_sel_hi),
    .block90_a(block90_a),
    .block90_b(block90_b),
    .block90_c(block90_c),
    .block90_d_hi(block90_d_hi),
    .block91_b(block91_b),
    .block92_d_hi(block92_d_hi),
    .block93_x(block93_x),
    .block94_x1(block94_x1),
    .block95_ground(block95_ground),
    .block96_x2(block96_x2),
    .block98_in_hi(block98_in_hi),
    .block99_a(block99_a),
    .block99_d(block99_d),
    .block100_a_hi(block100_a_hi),
    .block100_b_hi(block100_b_hi),
    .block100_d_hi(block100_d_hi),
    .block100_e_hi(block100_e_hi),
    .block100_f_hi(block100_f_hi),
    .block100_g_hi(block100_g_hi),
    .block100_h(block100_h),
    .block100_i_hi(block100_i_hi),
    .block100_sel_hi(block100_sel_hi),
    .block101_a(block101_a),
    .block103_a(block103_a),
    .block104_a(block104_a),
    .block104_b_hi(block104_b_hi),
    .block105_in_hi(block105_in_hi),
    .block106_d_hi(block106_d_hi),
    .block107_in_hi(block107_in_hi),
    .block107_sel_hi(block107_sel_hi),
    .block108_A(block108_A),
    .block109_b(block109_b),
    .block109_cin(block109_cin),
    .block110_a(block110_a),
    .block111_x1(block111_x1),
    .block112_in_hi(block112_in_hi),
    .block114_d_hi(block114_d_hi),
    .block115_in_hi(block115_in_hi),
    .block116_sel(block116_sel),
    .block116_data0_hi(block116_data0_hi),
    .block116_data1(block116_data1),
    .block116_data2(block116_data2),
    .block116_data3_hi(block116_data3_hi),
    .block116_data4_hi(block116_data4_hi),
    .block116_data5(block116_data5),
    .block119_in_hi(block119_in_hi),
    .block120_state(block120_state),
    .block121_in_hi(block121_in_hi),
    .block123_b_hi(block123_b_hi),
    .block123_c(block123_c),
    .block123_d(block123_d),
    .block124_in_hi(block124_in_hi),
    .block126_b(block126_b),
    .block127_too_cold(block127_too_cold),
    .block127_too_hot(block127_too_hot),
    .block129_in_hi(block129_in_hi),
    .block133_in3(block133_in3),
    .block134_in_hi(block134_in_hi),
    .block138_in_hi(block138_in_hi),
    .block139_in2(block139_in2),
    .block140_in_hi(block140_in_hi),
    .block141_state(block141_state),
    .block142_in_hi(block142_in_hi),
    .block143_in_hi(block143_in_hi),
    .block144_d(block144_d),
    .block145_in_hi(block145_in_hi),
    .block146_data_hi(block146_data_hi),
    .block147_j(block147_j),
    .block148_c(block148_c),
    .block150_ground(block150_ground),
    .block150_dig(block150_dig),
    .block151_bump_right(block151_bump_right),
    .block152_A(block152_A),
    .block152_B_hi(block152_B_hi),
    .block153_data_hi(block153_data_hi),
    .block154_bump_left(block154_bump_left),
    .block154_bump_right(block154_bump_right),
    .block154_ground(block154_ground),
    .block156_b(block156_b),
    .block159_in_hi(block159_in_hi),
    .block161_d_hi(block161_d_hi),
    .block163_c(block163_c),
    .block163_d(block163_d),
    .block164_train_history(block164_train_history),
    .block165_a(block165_a),
    .block165_c_hi(block165_c_hi),
    .block165_d(block165_d),
    .block165_e_hi(block165_e_hi),
    .block165_f(block165_f),
    .block165_g(block165_g),
    .block165_h_hi(block165_h_hi),
    .block165_i_hi(block165_i_hi),
    .block169_in_hi(block169_in_hi),
    .block170_in_hi(block170_in_hi),
    .block170_sel_hi(block170_sel_hi),
    .block172_load(block172_load),
    .block172_data_hi(block172_data_hi),
    .block173_data0(block173_data0),
    .block173_data1_hi(block173_data1_hi),
    .block173_data2_hi(block173_data2_hi),
    .block173_data3(block173_data3),
    .block173_data4_hi(block173_data4_hi),
    .block173_data5_hi(block173_data5_hi),
    .block175_in_hi(block175_in_hi),
    .block175_sel_hi(block175_sel_hi),
    .block176_c(block176_c),
    .block177_bump_right(block177_bump_right),
    .block178_y(block178_y),
    .block179_in1(block179_in1),
    .block181_in_hi(block181_in_hi),
    .block182_x_hi(block182_x_hi),
    .block183_in_hi(block183_in_hi),
    .block184_y(block184_y),
    .block185_a(block185_a),
    .block185_b_hi(block185_b_hi),
    .block186_b(block186_b),
    .block188_load(block188_load),
    .block188_data_hi(block188_data_hi),
    .block189_in_hi(block189_in_hi),
    .block190_in_hi(block190_in_hi),
    .block191_a(block191_a),
    .block193_a_hi(block193_a_hi),
    .block193_b_hi(block193_b_hi),
    .block194_in_hi(block194_in_hi),
    .block196_in_hi(block196_in_hi),
    .block198_a(block198_a),
    .block198_b(block198_b),
    .block199_load(block199_load),
    .block199_data_hi(block199_data_hi),
    .block200_a(block200_a),
    .block200_d(block200_d),
    .block201_A(block201_A),
    .block202_in2(block202_in2),
    .block203_a(block203_a),
    .block203_d(block203_d),
    .block204_a(block204_a),
    .block205_x2(block205_x2),
    .block207_predict_valid(block207_predict_valid),
    .block207_train_mispredicted(block207_train_mispredicted),
    .block207_train_history_hi(block207_train_history_hi),
    .block208_a(block208_a),
    .block210_in_hi(block210_in_hi),
    .block212_x_hi(block212_x_hi),
    .block213_in_hi(block213_in_hi),
    .block214_in_hi(block214_in_hi),
    .block217_b_hi(block217_b_hi),
    .block217_c_hi(block217_c_hi),
    .block217_d(block217_d),
    .block218_in_hi(block218_in_hi),
    .block219_a_hi(block219_a_hi),
    .block219_b(block219_b),
    .block220_in_hi(block220_in_hi),
    .block221_too_hot(block221_too_hot),
    .block223_in_hi(block223_in_hi),
    .block224_j(block224_j),
    .block227_a(block227_a),
    .block227_b_hi(block227_b_hi),
    .block228_data_hi(block228_data_hi),
    .block232_sel_hi(block232_sel_hi),
    .block232_data0(block232_data0),
    .block232_data1_hi(block232_data1_hi),
    .block232_data2_hi(block232_data2_hi),
    .block232_data4_hi(block232_data4_hi),
    .block232_data5(block232_data5),
    .block233_in3(block233_in3),
    .block234_in_hi(block234_in_hi),
    .block235_e(block235_e),
    .block237_sel_hi(block237_sel_hi),
    .block237_data1_hi(block237_data1_hi),
    .block237_data2_hi(block237_data2_hi),
    .block237_data3_hi(block237_data3_hi),
    .block237_data4(block237_data4),
    .block237_data5_hi(block237_data5_hi),
    .block239_p1e(block239_p1e),
    .block239_p1f(block239_p1f),
    .block239_p2d(block239_p2d),
    .block240_in_hi(block240_in_hi),
    .block241_train_history_hi(block241_train_history_hi),
    .block242_a(block242_a),
    .block242_c_hi(block242_c_hi),
    .block242_d_hi(block242_d_hi),
    .block242_e_hi(block242_e_hi),
    .block242_f(block242_f),
    .block242_h_hi(block242_h_hi),
    .block242_i(block242_i),
    .block242_sel_hi(block242_sel_hi),
    .block247_c(block247_c),
    .block249_in_hi(block249_in_hi),
    .block251_d_hi(block251_d_hi),
    .block252_in_hi(block252_in_hi),
    .block254_in_hi(block254_in_hi),
    .block255_in_hi(block255_in_hi),
    .block257_a(block257_a),
    .block258_x_hi(block258_x_hi),
    .block259_bump_left(block259_bump_left),
    .block260_in(block260_in),
    .block260_sel_hi(block260_sel_hi),
    .block261_k(block261_k),
    .block263_in_hi(block263_in_hi),
    .block264_a(block264_a),
    .block264_b_hi(block264_b_hi),
    .block265_b(block265_b),
    .block43_in(block43_in),
    .block51_bump_right(block51_bump_right),
    .block51_ground(block51_ground),
    .block51_dig(block51_dig),
    .block57_bump_left(block57_bump_left),
    .block57_bump_right(block57_bump_right),
    .block57_ground(block57_ground),
    .block57_dig(block57_dig),
    .block58_a(block58_a),
    .block58_b(block58_b),
    .block69_bump_right(block69_bump_right),
    .block69_dig(block69_dig),
    .block137_in(block137_in),
    .block151_bump_left(block151_bump_left),
    .block151_ground(block151_ground),
    .block151_dig(block151_dig),
    .block167_bump_left(block167_bump_left),
    .block167_bump_right(block167_bump_right),
    .block167_ground(block167_ground),
    .block177_bump_left(block177_bump_left),
    .block177_ground(block177_ground),
    .block177_dig(block177_dig),
    .block236_in(block236_in),
    .block248_in(block248_in),
    .block42_done(block42_done_ref),
    .block49_out(block49_out_ref),
    .block50_walk_left(block50_walk_left_ref),
    .block50_walk_right(block50_walk_right_ref),
    .block52_out(block52_out_ref),
    .block55_out(block55_out_ref),
    .block56_out(block56_out_ref),
    .block56_valid(block56_valid_ref),
    .block57_walk_left(block57_walk_left_ref),
    .block57_aaah(block57_aaah_ref),
    .block67_s(block67_s_ref),
    .block135_out(block135_out_ref),
    .block150_walk_left(block150_walk_left_ref),
    .block150_walk_right(block150_walk_right_ref),
    .block150_digging(block150_digging_ref),
    .block166_Q(block166_Q_ref),
    .block176_out(block176_out_ref),
    .block235_out(block235_out_ref),
    .block247_out(block247_out_ref),
    .block257_out_anotb(block257_out_anotb_ref),
    .block258_f(block258_f_ref),
    .block259_walk_left(block259_walk_left_ref),
    .block259_walk_right(block259_walk_right_ref),
    .block262_out(block262_out_ref),
    .block263_pos(block263_pos_ref),
    .block264_out_or_bitwise(block264_out_or_bitwise_ref),
    .block264_out_or_logical(block264_out_or_logical_ref),
    .block264_out_not(block264_out_not_ref),
    .block265_out_assign(block265_out_assign_ref),
    .block265_out_always_comb(block265_out_always_comb_ref),
    .block265_out_always_ff(block265_out_always_ff_ref)
  );

  TopModule top_module1 (
    .clk(clk),
    .reset(reset),
    .block1_in(block1_in),
    .block2_code_hi(block2_code_hi),
    .block3_in_hi(block3_in_hi),
    .block4_mode(block4_mode),
    .block5_A(block5_A),
    .block5_B_hi(block5_B_hi),
    .block6_a(block6_a),
    .block6_b(block6_b),
    .block6_c(block6_c),
    .block7_mode(block7_mode),
    .block7_too_hot(block7_too_hot),
    .block8_in_hi(block8_in_hi),
    .block9_in_hi(block9_in_hi),
    .block9_sel(block9_sel),
    .block10_a_hi(block10_a_hi),
    .block10_b(block10_b),
    .block11_mode(block11_mode),
    .block12_in_hi(block12_in_hi),
    .block13_a_hi(block13_a_hi),
    .block13_b(block13_b),
    .block14_predict_taken(block14_predict_taken),
    .block14_train_history_hi(block14_train_history_hi),
    .block15_in_hi(block15_in_hi),
    .block18_a_hi(block18_a_hi),
    .block18_b(block18_b),
    .block19_state(block19_state),
    .block20_state(block20_state),
    .block21_d_hi(block21_d_hi),
    .block24_a_hi(block24_a_hi),
    .block26_in_hi(block26_in_hi),
    .block28_in_hi(block28_in_hi),
    .block32_e(block32_e),
    .block33_a(block33_a),
    .block33_d(block33_d),
    .block34_state(block34_state),
    .block35_in_hi(block35_in_hi),
    .block36_a(block36_a),
    .block36_b(block36_b),
    .block36_c(block36_c),
    .block37_load(block37_load),
    .block37_data_hi(block37_data_hi),
    .block38_in_hi(block38_in_hi),
    .block39_c(block39_c),
    .block41_b(block41_b),
    .block42_in_hi(block42_in_hi),
    .block44_c(block44_c),
    .block45_A_hi(block45_A_hi),
    .block46_state(block46_state),
    .block47_c(block47_c),
    .block47_d(block47_d),
    .block50_bump_right(block50_bump_right),
    .block51_bump_left(block51_bump_left),
    .block53_in(block53_in),
    .block53_state_hi(block53_state_hi),
    .block54_a(block54_a),
    .block54_b_hi(block54_b_hi),
    .block56_code_hi(block56_code_hi),
    .block59_in_hi(block59_in_hi),
    .block60_in_hi(block60_in_hi),
    .block64_a_hi(block64_a_hi),
    .block64_b_hi(block64_b_hi),
    .block66_x2(block66_x2),
    .block67_a_hi(block67_a_hi),
    .block67_b(block67_b),
    .block69_bump_left(block69_bump_left),
    .block69_ground(block69_ground),
    .block70_a(block70_a),
    .block71_load(block71_load),
    .block71_data_hi(block71_data_hi),
    .block72_in_hi(block72_in_hi),
    .block72_sel(block72_sel),
    .block74_a_hi(block74_a_hi),
    .block74_b_hi(block74_b_hi),
    .block75_ground(block75_ground),
    .block76_a(block76_a),
    .block76_b_hi(block76_b_hi),
    .block78_in_hi(block78_in_hi),
    .block79_ground(block79_ground),
    .block81_a_hi(block81_a_hi),
    .block84_j(block84_j),
    .block85_p1b(block85_p1b),
    .block85_p1d(block85_p1d),
    .block85_p1e(block85_p1e),
    .block85_p1f(block85_p1f),
    .block85_p2a(block85_p2a),
    .block85_p2b(block85_p2b),
    .block86_a_hi(block86_a_hi),
    .block86_b(block86_b),
    .block87_a_hi(block87_a_hi),
    .block89_in_hi(block89_in_hi),
    .block89_sel_hi(block89_sel_hi),
    .block90_a(block90_a),
    .block90_b(block90_b),
    .block90_c(block90_c),
    .block90_d_hi(block90_d_hi),
    .block91_b(block91_b),
    .block92_d_hi(block92_d_hi),
    .block93_x(block93_x),
    .block94_x1(block94_x1),
    .block95_ground(block95_ground),
    .block96_x2(block96_x2),
    .block98_in_hi(block98_in_hi),
    .block99_a(block99_a),
    .block99_d(block99_d),
    .block100_a_hi(block100_a_hi),
    .block100_b_hi(block100_b_hi),
    .block100_d_hi(block100_d_hi),
    .block100_e_hi(block100_e_hi),
    .block100_f_hi(block100_f_hi),
    .block100_g_hi(block100_g_hi),
    .block100_h(block100_h),
    .block100_i_hi(block100_i_hi),
    .block100_sel_hi(block100_sel_hi),
    .block101_a(block101_a),
    .block103_a(block103_a),
    .block104_a(block104_a),
    .block104_b_hi(block104_b_hi),
    .block105_in_hi(block105_in_hi),
    .block106_d_hi(block106_d_hi),
    .block107_in_hi(block107_in_hi),
    .block107_sel_hi(block107_sel_hi),
    .block108_A(block108_A),
    .block109_b(block109_b),
    .block109_cin(block109_cin),
    .block110_a(block110_a),
    .block111_x1(block111_x1),
    .block112_in_hi(block112_in_hi),
    .block114_d_hi(block114_d_hi),
    .block115_in_hi(block115_in_hi),
    .block116_sel(block116_sel),
    .block116_data0_hi(block116_data0_hi),
    .block116_data1(block116_data1),
    .block116_data2(block116_data2),
    .block116_data3_hi(block116_data3_hi),
    .block116_data4_hi(block116_data4_hi),
    .block116_data5(block116_data5),
    .block119_in_hi(block119_in_hi),
    .block120_state(block120_state),
    .block121_in_hi(block121_in_hi),
    .block123_b_hi(block123_b_hi),
    .block123_c(block123_c),
    .block123_d(block123_d),
    .block124_in_hi(block124_in_hi),
    .block126_b(block126_b),
    .block127_too_cold(block127_too_cold),
    .block127_too_hot(block127_too_hot),
    .block129_in_hi(block129_in_hi),
    .block133_in3(block133_in3),
    .block134_in_hi(block134_in_hi),
    .block138_in_hi(block138_in_hi),
    .block139_in2(block139_in2),
    .block140_in_hi(block140_in_hi),
    .block141_state(block141_state),
    .block142_in_hi(block142_in_hi),
    .block143_in_hi(block143_in_hi),
    .block144_d(block144_d),
    .block145_in_hi(block145_in_hi),
    .block146_data_hi(block146_data_hi),
    .block147_j(block147_j),
    .block148_c(block148_c),
    .block150_ground(block150_ground),
    .block150_dig(block150_dig),
    .block151_bump_right(block151_bump_right),
    .block152_A(block152_A),
    .block152_B_hi(block152_B_hi),
    .block153_data_hi(block153_data_hi),
    .block154_bump_left(block154_bump_left),
    .block154_bump_right(block154_bump_right),
    .block154_ground(block154_ground),
    .block156_b(block156_b),
    .block159_in_hi(block159_in_hi),
    .block161_d_hi(block161_d_hi),
    .block163_c(block163_c),
    .block163_d(block163_d),
    .block164_train_history(block164_train_history),
    .block165_a(block165_a),
    .block165_c_hi(block165_c_hi),
    .block165_d(block165_d),
    .block165_e_hi(block165_e_hi),
    .block165_f(block165_f),
    .block165_g(block165_g),
    .block165_h_hi(block165_h_hi),
    .block165_i_hi(block165_i_hi),
    .block169_in_hi(block169_in_hi),
    .block170_in_hi(block170_in_hi),
    .block170_sel_hi(block170_sel_hi),
    .block172_load(block172_load),
    .block172_data_hi(block172_data_hi),
    .block173_data0(block173_data0),
    .block173_data1_hi(block173_data1_hi),
    .block173_data2_hi(block173_data2_hi),
    .block173_data3(block173_data3),
    .block173_data4_hi(block173_data4_hi),
    .block173_data5_hi(block173_data5_hi),
    .block175_in_hi(block175_in_hi),
    .block175_sel_hi(block175_sel_hi),
    .block176_c(block176_c),
    .block177_bump_right(block177_bump_right),
    .block178_y(block178_y),
    .block179_in1(block179_in1),
    .block181_in_hi(block181_in_hi),
    .block182_x_hi(block182_x_hi),
    .block183_in_hi(block183_in_hi),
    .block184_y(block184_y),
    .block185_a(block185_a),
    .block185_b_hi(block185_b_hi),
    .block186_b(block186_b),
    .block188_load(block188_load),
    .block188_data_hi(block188_data_hi),
    .block189_in_hi(block189_in_hi),
    .block190_in_hi(block190_in_hi),
    .block191_a(block191_a),
    .block193_a_hi(block193_a_hi),
    .block193_b_hi(block193_b_hi),
    .block194_in_hi(block194_in_hi),
    .block196_in_hi(block196_in_hi),
    .block198_a(block198_a),
    .block198_b(block198_b),
    .block199_load(block199_load),
    .block199_data_hi(block199_data_hi),
    .block200_a(block200_a),
    .block200_d(block200_d),
    .block201_A(block201_A),
    .block202_in2(block202_in2),
    .block203_a(block203_a),
    .block203_d(block203_d),
    .block204_a(block204_a),
    .block205_x2(block205_x2),
    .block207_predict_valid(block207_predict_valid),
    .block207_train_mispredicted(block207_train_mispredicted),
    .block207_train_history_hi(block207_train_history_hi),
    .block208_a(block208_a),
    .block210_in_hi(block210_in_hi),
    .block212_x_hi(block212_x_hi),
    .block213_in_hi(block213_in_hi),
    .block214_in_hi(block214_in_hi),
    .block217_b_hi(block217_b_hi),
    .block217_c_hi(block217_c_hi),
    .block217_d(block217_d),
    .block218_in_hi(block218_in_hi),
    .block219_a_hi(block219_a_hi),
    .block219_b(block219_b),
    .block220_in_hi(block220_in_hi),
    .block221_too_hot(block221_too_hot),
    .block223_in_hi(block223_in_hi),
    .block224_j(block224_j),
    .block227_a(block227_a),
    .block227_b_hi(block227_b_hi),
    .block228_data_hi(block228_data_hi),
    .block232_sel_hi(block232_sel_hi),
    .block232_data0(block232_data0),
    .block232_data1_hi(block232_data1_hi),
    .block232_data2_hi(block232_data2_hi),
    .block232_data4_hi(block232_data4_hi),
    .block232_data5(block232_data5),
    .block233_in3(block233_in3),
    .block234_in_hi(block234_in_hi),
    .block235_e(block235_e),
    .block237_sel_hi(block237_sel_hi),
    .block237_data1_hi(block237_data1_hi),
    .block237_data2_hi(block237_data2_hi),
    .block237_data3_hi(block237_data3_hi),
    .block237_data4(block237_data4),
    .block237_data5_hi(block237_data5_hi),
    .block239_p1e(block239_p1e),
    .block239_p1f(block239_p1f),
    .block239_p2d(block239_p2d),
    .block240_in_hi(block240_in_hi),
    .block241_train_history_hi(block241_train_history_hi),
    .block242_a(block242_a),
    .block242_c_hi(block242_c_hi),
    .block242_d_hi(block242_d_hi),
    .block242_e_hi(block242_e_hi),
    .block242_f(block242_f),
    .block242_h_hi(block242_h_hi),
    .block242_i(block242_i),
    .block242_sel_hi(block242_sel_hi),
    .block247_c(block247_c),
    .block249_in_hi(block249_in_hi),
    .block251_d_hi(block251_d_hi),
    .block252_in_hi(block252_in_hi),
    .block254_in_hi(block254_in_hi),
    .block255_in_hi(block255_in_hi),
    .block257_a(block257_a),
    .block258_x_hi(block258_x_hi),
    .block259_bump_left(block259_bump_left),
    .block260_in(block260_in),
    .block260_sel_hi(block260_sel_hi),
    .block261_k(block261_k),
    .block263_in_hi(block263_in_hi),
    .block264_a(block264_a),
    .block264_b_hi(block264_b_hi),
    .block265_b(block265_b),
    .block43_in(block43_in),
    .block51_bump_right(block51_bump_right),
    .block51_ground(block51_ground),
    .block51_dig(block51_dig),
    .block57_bump_left(block57_bump_left),
    .block57_bump_right(block57_bump_right),
    .block57_ground(block57_ground),
    .block57_dig(block57_dig),
    .block58_a(block58_a),
    .block58_b(block58_b),
    .block69_bump_right(block69_bump_right),
    .block69_dig(block69_dig),
    .block137_in(block137_in),
    .block151_bump_left(block151_bump_left),
    .block151_ground(block151_ground),
    .block151_dig(block151_dig),
    .block167_bump_left(block167_bump_left),
    .block167_bump_right(block167_bump_right),
    .block167_ground(block167_ground),
    .block177_bump_left(block177_bump_left),
    .block177_ground(block177_ground),
    .block177_dig(block177_dig),
    .block236_in(block236_in),
    .block248_in(block248_in),
    .block42_done(block42_done_dut),
    .block49_out(block49_out_dut),
    .block50_walk_left(block50_walk_left_dut),
    .block50_walk_right(block50_walk_right_dut),
    .block52_out(block52_out_dut),
    .block55_out(block55_out_dut),
    .block56_out(block56_out_dut),
    .block56_valid(block56_valid_dut),
    .block57_walk_left(block57_walk_left_dut),
    .block57_aaah(block57_aaah_dut),
    .block67_s(block67_s_dut),
    .block135_out(block135_out_dut),
    .block150_walk_left(block150_walk_left_dut),
    .block150_walk_right(block150_walk_right_dut),
    .block150_digging(block150_digging_dut),
    .block166_Q(block166_Q_dut),
    .block176_out(block176_out_dut),
    .block235_out(block235_out_dut),
    .block247_out(block247_out_dut),
    .block257_out_anotb(block257_out_anotb_dut),
    .block258_f(block258_f_dut),
    .block259_walk_left(block259_walk_left_dut),
    .block259_walk_right(block259_walk_right_dut),
    .block262_out(block262_out_dut),
    .block263_pos(block263_pos_dut),
    .block264_out_or_bitwise(block264_out_or_bitwise_dut),
    .block264_out_or_logical(block264_out_or_logical_dut),
    .block264_out_not(block264_out_not_dut),
    .block265_out_assign(block265_out_assign_dut),
    .block265_out_always_comb(block265_out_always_comb_dut),
    .block265_out_always_ff(block265_out_always_ff_dut)
  );

  initial begin
    reset = 1;
    block1_in = 0;
    block2_code_hi = 0;
    block3_in_hi = 0;
    block4_mode = 0;
    block5_A = 0;
    block5_B_hi = 0;
    block6_a = 0;
    block6_b = 0;
    block6_c = 0;
    block7_mode = 0;
    block7_too_hot = 0;
    block8_in_hi = 0;
    block9_in_hi = 0;
    block9_sel = 0;
    block10_a_hi = 0;
    block10_b = 0;
    block11_mode = 0;
    block12_in_hi = 0;
    block13_a_hi = 0;
    block13_b = 0;
    block14_predict_taken = 0;
    block14_train_history_hi = 0;
    block15_in_hi = 0;
    block18_a_hi = 0;
    block18_b = 0;
    block19_state = 0;
    block20_state = 0;
    block21_d_hi = 0;
    block24_a_hi = 0;
    block26_in_hi = 0;
    block28_in_hi = 0;
    block32_e = 0;
    block33_a = 0;
    block33_d = 0;
    block34_state = 0;
    block35_in_hi = 0;
    block36_a = 0;
    block36_b = 0;
    block36_c = 0;
    block37_load = 0;
    block37_data_hi = 0;
    block38_in_hi = 0;
    block39_c = 0;
    block41_b = 0;
    block42_in_hi = 0;
    block44_c = 0;
    block45_A_hi = 0;
    block46_state = 0;
    block47_c = 0;
    block47_d = 0;
    block50_bump_right = 0;
    block51_bump_left = 0;
    block53_in = 0;
    block53_state_hi = 0;
    block54_a = 0;
    block54_b_hi = 0;
    block56_code_hi = 0;
    block59_in_hi = 0;
    block60_in_hi = 0;
    block64_a_hi = 0;
    block64_b_hi = 0;
    block66_x2 = 0;
    block67_a_hi = 0;
    block67_b = 0;
    block69_bump_left = 0;
    block69_ground = 0;
    block70_a = 0;
    block71_load = 0;
    block71_data_hi = 0;
    block72_in_hi = 0;
    block72_sel = 0;
    block74_a_hi = 0;
    block74_b_hi = 0;
    block75_ground = 0;
    block76_a = 0;
    block76_b_hi = 0;
    block78_in_hi = 0;
    block79_ground = 0;
    block81_a_hi = 0;
    block84_j = 0;
    block85_p1b = 0;
    block85_p1d = 0;
    block85_p1e = 0;
    block85_p1f = 0;
    block85_p2a = 0;
    block85_p2b = 0;
    block86_a_hi = 0;
    block86_b = 0;
    block87_a_hi = 0;
    block89_in_hi = 0;
    block89_sel_hi = 0;
    block90_a = 0;
    block90_b = 0;
    block90_c = 0;
    block90_d_hi = 0;
    block91_b = 0;
    block92_d_hi = 0;
    block93_x = 0;
    block94_x1 = 0;
    block95_ground = 0;
    block96_x2 = 0;
    block98_in_hi = 0;
    block99_a = 0;
    block99_d = 0;
    block100_a_hi = 0;
    block100_b_hi = 0;
    block100_d_hi = 0;
    block100_e_hi = 0;
    block100_f_hi = 0;
    block100_g_hi = 0;
    block100_h = 0;
    block100_i_hi = 0;
    block100_sel_hi = 0;
    block101_a = 0;
    block103_a = 0;
    block104_a = 0;
    block104_b_hi = 0;
    block105_in_hi = 0;
    block106_d_hi = 0;
    block107_in_hi = 0;
    block107_sel_hi = 0;
    block108_A = 0;
    block109_b = 0;
    block109_cin = 0;
    block110_a = 0;
    block111_x1 = 0;
    block112_in_hi = 0;
    block114_d_hi = 0;
    block115_in_hi = 0;
    block116_sel = 0;
    block116_data0_hi = 0;
    block116_data1 = 0;
    block116_data2 = 0;
    block116_data3_hi = 0;
    block116_data4_hi = 0;
    block116_data5 = 0;
    block119_in_hi = 0;
    block120_state = 0;
    block121_in_hi = 0;
    block123_b_hi = 0;
    block123_c = 0;
    block123_d = 0;
    block124_in_hi = 0;
    block126_b = 0;
    block127_too_cold = 0;
    block127_too_hot = 0;
    block129_in_hi = 0;
    block133_in3 = 0;
    block134_in_hi = 0;
    block138_in_hi = 0;
    block139_in2 = 0;
    block140_in_hi = 0;
    block141_state = 0;
    block142_in_hi = 0;
    block143_in_hi = 0;
    block144_d = 0;
    block145_in_hi = 0;
    block146_data_hi = 0;
    block147_j = 0;
    block148_c = 0;
    block150_ground = 0;
    block150_dig = 0;
    block151_bump_right = 0;
    block152_A = 0;
    block152_B_hi = 0;
    block153_data_hi = 0;
    block154_bump_left = 0;
    block154_bump_right = 0;
    block154_ground = 0;
    block156_b = 0;
    block159_in_hi = 0;
    block161_d_hi = 0;
    block163_c = 0;
    block163_d = 0;
    block164_train_history = 0;
    block165_a = 0;
    block165_c_hi = 0;
    block165_d = 0;
    block165_e_hi = 0;
    block165_f = 0;
    block165_g = 0;
    block165_h_hi = 0;
    block165_i_hi = 0;
    block169_in_hi = 0;
    block170_in_hi = 0;
    block170_sel_hi = 0;
    block172_load = 0;
    block172_data_hi = 0;
    block173_data0 = 0;
    block173_data1_hi = 0;
    block173_data2_hi = 0;
    block173_data3 = 0;
    block173_data4_hi = 0;
    block173_data5_hi = 0;
    block175_in_hi = 0;
    block175_sel_hi = 0;
    block176_c = 0;
    block177_bump_right = 0;
    block178_y = 0;
    block179_in1 = 0;
    block181_in_hi = 0;
    block182_x_hi = 0;
    block183_in_hi = 0;
    block184_y = 0;
    block185_a = 0;
    block185_b_hi = 0;
    block186_b = 0;
    block188_load = 0;
    block188_data_hi = 0;
    block189_in_hi = 0;
    block190_in_hi = 0;
    block191_a = 0;
    block193_a_hi = 0;
    block193_b_hi = 0;
    block194_in_hi = 0;
    block196_in_hi = 0;
    block198_a = 0;
    block198_b = 0;
    block199_load = 0;
    block199_data_hi = 0;
    block200_a = 0;
    block200_d = 0;
    block201_A = 0;
    block202_in2 = 0;
    block203_a = 0;
    block203_d = 0;
    block204_a = 0;
    block205_x2 = 0;
    block207_predict_valid = 0;
    block207_train_mispredicted = 0;
    block207_train_history_hi = 0;
    block208_a = 0;
    block210_in_hi = 0;
    block212_x_hi = 0;
    block213_in_hi = 0;
    block214_in_hi = 0;
    block217_b_hi = 0;
    block217_c_hi = 0;
    block217_d = 0;
    block218_in_hi = 0;
    block219_a_hi = 0;
    block219_b = 0;
    block220_in_hi = 0;
    block221_too_hot = 0;
    block223_in_hi = 0;
    block224_j = 0;
    block227_a = 0;
    block227_b_hi = 0;
    block228_data_hi = 0;
    block232_sel_hi = 0;
    block232_data0 = 0;
    block232_data1_hi = 0;
    block232_data2_hi = 0;
    block232_data4_hi = 0;
    block232_data5 = 0;
    block233_in3 = 0;
    block234_in_hi = 0;
    block235_e = 0;
    block237_sel_hi = 0;
    block237_data1_hi = 0;
    block237_data2_hi = 0;
    block237_data3_hi = 0;
    block237_data4 = 0;
    block237_data5_hi = 0;
    block239_p1e = 0;
    block239_p1f = 0;
    block239_p2d = 0;
    block240_in_hi = 0;
    block241_train_history_hi = 0;
    block242_a = 0;
    block242_c_hi = 0;
    block242_d_hi = 0;
    block242_e_hi = 0;
    block242_f = 0;
    block242_h_hi = 0;
    block242_i = 0;
    block242_sel_hi = 0;
    block247_c = 0;
    block249_in_hi = 0;
    block251_d_hi = 0;
    block252_in_hi = 0;
    block254_in_hi = 0;
    block255_in_hi = 0;
    block257_a = 0;
    block258_x_hi = 0;
    block259_bump_left = 0;
    block260_in = 0;
    block260_sel_hi = 0;
    block261_k = 0;
    block263_in_hi = 0;
    block264_a = 0;
    block264_b_hi = 0;
    block265_b = 0;
    block43_in = 0;
    block51_bump_right = 0;
    block51_ground = 0;
    block51_dig = 0;
    block57_bump_left = 0;
    block57_bump_right = 0;
    block57_ground = 0;
    block57_dig = 0;
    block58_a = 0;
    block58_b = 0;
    block69_bump_right = 0;
    block69_dig = 0;
    block137_in = 0;
    block151_bump_left = 0;
    block151_ground = 0;
    block151_dig = 0;
    block167_bump_left = 0;
    block167_bump_right = 0;
    block167_ground = 0;
    block177_bump_left = 0;
    block177_ground = 0;
    block177_dig = 0;
    block236_in = 0;
    block248_in = 0;
    repeat (3) @(negedge clk);
    #1 reset = 0;
    repeat (3000) begin
      @(negedge clk);
      #1;
      block1_in = $random;
      block2_code_hi = $random;
      block3_in_hi = $random;
      block4_mode = $random;
      block5_A = $random;
      block5_B_hi = $random;
      block6_a = $random;
      block6_b = $random;
      block6_c = $random;
      block7_mode = $random;
      block7_too_hot = $random;
      block8_in_hi = {$random, $random, $random, $random};
      block9_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block9_sel = $random;
      block10_a_hi = $random;
      block10_b = $random;
      block11_mode = $random;
      block12_in_hi = {$random, $random, $random, $random};
      block13_a_hi = $random;
      block13_b = $random;
      block14_predict_taken = $random;
      block14_train_history_hi = $random;
      block15_in_hi = $random;
      block18_a_hi = $random;
      block18_b = $random;
      block19_state = $random;
      block20_state = $random;
      block21_d_hi = $random;
      block24_a_hi = $random;
      block26_in_hi = {$random, $random, $random, $random};
      block28_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random};
      block32_e = $random;
      block33_a = $random;
      block33_d = $random;
      block34_state = $random;
      block35_in_hi = $random;
      block36_a = $random;
      block36_b = $random;
      block36_c = $random;
      block37_load = $random;
      block37_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block38_in_hi = $random;
      block39_c = $random;
      block41_b = $random;
      block42_in_hi = $random;
      block44_c = $random;
      block45_A_hi = $random;
      block46_state = $random;
      block47_c = $random;
      block47_d = $random;
      block50_bump_right = $random;
      block51_bump_left = $random;
      block53_in = $random;
      block53_state_hi = $random;
      block54_a = $random;
      block54_b_hi = $random;
      block56_code_hi = $random;
      block59_in_hi = {$random, $random, $random, $random};
      block60_in_hi = $random;
      block64_a_hi = $random;
      block64_b_hi = $random;
      block66_x2 = $random;
      block67_a_hi = $random;
      block67_b = $random;
      block69_bump_left = $random;
      block69_ground = $random;
      block70_a = $random;
      block71_load = $random;
      block71_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block72_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block72_sel = $random;
      block74_a_hi = $random;
      block74_b_hi = $random;
      block75_ground = $random;
      block76_a = $random;
      block76_b_hi = $random;
      block78_in_hi = $random;
      block79_ground = $random;
      block81_a_hi = $random;
      block84_j = $random;
      block85_p1b = $random;
      block85_p1d = $random;
      block85_p1e = $random;
      block85_p1f = $random;
      block85_p2a = $random;
      block85_p2b = $random;
      block86_a_hi = $random;
      block86_b = $random;
      block87_a_hi = $random;
      block89_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block89_sel_hi = $random;
      block90_a = $random;
      block90_b = $random;
      block90_c = $random;
      block90_d_hi = $random;
      block91_b = $random;
      block92_d_hi = $random;
      block93_x = $random;
      block94_x1 = $random;
      block95_ground = $random;
      block96_x2 = $random;
      block98_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random};
      block99_a = $random;
      block99_d = $random;
      block100_a_hi = $random;
      block100_b_hi = $random;
      block100_d_hi = $random;
      block100_e_hi = $random;
      block100_f_hi = $random;
      block100_g_hi = $random;
      block100_h = $random;
      block100_i_hi = $random;
      block100_sel_hi = $random;
      block101_a = $random;
      block103_a = $random;
      block104_a = $random;
      block104_b_hi = $random;
      block105_in_hi = $random;
      block106_d_hi = $random;
      block107_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block107_sel_hi = $random;
      block108_A = $random;
      block109_b = $random;
      block109_cin = $random;
      block110_a = $random;
      block111_x1 = $random;
      block112_in_hi = $random;
      block114_d_hi = $random;
      block115_in_hi = $random;
      block116_sel = $random;
      block116_data0_hi = $random;
      block116_data1 = $random;
      block116_data2 = $random;
      block116_data3_hi = $random;
      block116_data4_hi = $random;
      block116_data5 = $random;
      block119_in_hi = {$random, $random, $random, $random};
      block120_state = $random;
      block121_in_hi = {$random, $random, $random, $random, $random};
      block123_b_hi = $random;
      block123_c = $random;
      block123_d = $random;
      block124_in_hi = $random;
      block126_b = $random;
      block127_too_cold = $random;
      block127_too_hot = $random;
      block129_in_hi = $random;
      block133_in3 = $random;
      block134_in_hi = $random;
      block138_in_hi = $random;
      block139_in2 = $random;
      block140_in_hi = $random;
      block141_state = $random;
      block142_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random};
      block143_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random};
      block144_d = $random;
      block145_in_hi = {$random, $random, $random};
      block146_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block147_j = $random;
      block148_c = $random;
      block150_ground = $random;
      block150_dig = $random;
      block151_bump_right = $random;
      block152_A = $random;
      block152_B_hi = $random;
      block153_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block154_bump_left = $random;
      block154_bump_right = $random;
      block154_ground = $random;
      block156_b = $random;
      block159_in_hi = $random;
      block161_d_hi = $random;
      block163_c = $random;
      block163_d = $random;
      block164_train_history = $random;
      block165_a = $random;
      block165_c_hi = $random;
      block165_d = $random;
      block165_e_hi = $random;
      block165_f = $random;
      block165_g = $random;
      block165_h_hi = $random;
      block165_i_hi = $random;
      block169_in_hi = $random;
      block170_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block170_sel_hi = $random;
      block172_load = $random;
      block172_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block173_data0 = $random;
      block173_data1_hi = $random;
      block173_data2_hi = $random;
      block173_data3 = $random;
      block173_data4_hi = $random;
      block173_data5_hi = $random;
      block175_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block175_sel_hi = $random;
      block176_c = $random;
      block177_bump_right = $random;
      block178_y = $random;
      block179_in1 = $random;
      block181_in_hi = $random;
      block182_x_hi = $random;
      block183_in_hi = $random;
      block184_y = $random;
      block185_a = $random;
      block185_b_hi = $random;
      block186_b = $random;
      block188_load = $random;
      block188_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block189_in_hi = $random;
      block190_in_hi = $random;
      block191_a = $random;
      block193_a_hi = $random;
      block193_b_hi = $random;
      block194_in_hi = {$random, $random, $random};
      block196_in_hi = $random;
      block198_a = $random;
      block198_b = $random;
      block199_load = $random;
      block199_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block200_a = $random;
      block200_d = $random;
      block201_A = $random;
      block202_in2 = $random;
      block203_a = $random;
      block203_d = $random;
      block204_a = $random;
      block205_x2 = $random;
      block207_predict_valid = $random;
      block207_train_mispredicted = $random;
      block207_train_history_hi = $random;
      block208_a = $random;
      block210_in_hi = $random;
      block212_x_hi = $random;
      block213_in_hi = $random;
      block214_in_hi = $random;
      block217_b_hi = $random;
      block217_c_hi = $random;
      block217_d = $random;
      block218_in_hi = {$random, $random, $random};
      block219_a_hi = $random;
      block219_b = $random;
      block220_in_hi = $random;
      block221_too_hot = $random;
      block223_in_hi = {$random, $random, $random, $random};
      block224_j = $random;
      block227_a = $random;
      block227_b_hi = $random;
      block228_data_hi = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block232_sel_hi = $random;
      block232_data0 = $random;
      block232_data1_hi = $random;
      block232_data2_hi = $random;
      block232_data4_hi = $random;
      block232_data5 = $random;
      block233_in3 = $random;
      block234_in_hi = $random;
      block235_e = $random;
      block237_sel_hi = $random;
      block237_data1_hi = $random;
      block237_data2_hi = $random;
      block237_data3_hi = $random;
      block237_data4 = $random;
      block237_data5_hi = $random;
      block239_p1e = $random;
      block239_p1f = $random;
      block239_p2d = $random;
      block240_in_hi = $random;
      block241_train_history_hi = $random;
      block242_a = $random;
      block242_c_hi = $random;
      block242_d_hi = $random;
      block242_e_hi = $random;
      block242_f = $random;
      block242_h_hi = $random;
      block242_i = $random;
      block242_sel_hi = $random;
      block247_c = $random;
      block249_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random};
      block251_d_hi = $random;
      block252_in_hi = $random;
      block254_in_hi = {$random, $random, $random, $random};
      block255_in_hi = {$random, $random, $random, $random, $random, $random, $random, $random};
      block257_a = $random;
      block258_x_hi = $random;
      block259_bump_left = $random;
      block260_in = {$random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random, $random};
      block260_sel_hi = $random;
      block261_k = $random;
      block263_in_hi = $random;
      block264_a = $random;
      block264_b_hi = $random;
      block265_b = $random;
      block43_in = $random;
      block51_bump_right = $random;
      block51_ground = $random;
      block51_dig = $random;
      block57_bump_left = $random;
      block57_bump_right = $random;
      block57_ground = $random;
      block57_dig = $random;
      block58_a = $random;
      block58_b = $random;
      block69_bump_right = $random;
      block69_dig = $random;
      block137_in = $random;
      block151_bump_left = $random;
      block151_ground = $random;
      block151_dig = $random;
      block167_bump_left = $random;
      block167_bump_right = $random;
      block167_ground = $random;
      block177_bump_left = $random;
      block177_ground = $random;
      block177_dig = $random;
      block236_in = $random;
      block248_in = $random;
      reset = ($random & 255) == 0;
    end
    @(negedge clk);
    $finish;
  end

  wire tb_match = ({block42_done_ref, block49_out_ref, block50_walk_left_ref, block50_walk_right_ref, block52_out_ref, block55_out_ref, block56_out_ref, block56_valid_ref, block57_walk_left_ref, block57_aaah_ref, block67_s_ref, block135_out_ref, block150_walk_left_ref, block150_walk_right_ref, block150_digging_ref, block166_Q_ref, block176_out_ref, block235_out_ref, block247_out_ref, block257_out_anotb_ref, block258_f_ref, block259_walk_left_ref, block259_walk_right_ref, block262_out_ref, block263_pos_ref, block264_out_or_bitwise_ref, block264_out_or_logical_ref, block264_out_not_ref, block265_out_assign_ref, block265_out_always_comb_ref, block265_out_always_ff_ref} === ({block42_done_ref, block49_out_ref, block50_walk_left_ref, block50_walk_right_ref, block52_out_ref, block55_out_ref, block56_out_ref, block56_valid_ref, block57_walk_left_ref, block57_aaah_ref, block67_s_ref, block135_out_ref, block150_walk_left_ref, block150_walk_right_ref, block150_digging_ref, block166_Q_ref, block176_out_ref, block235_out_ref, block247_out_ref, block257_out_anotb_ref, block258_f_ref, block259_walk_left_ref, block259_walk_right_ref, block262_out_ref, block263_pos_ref, block264_out_or_bitwise_ref, block264_out_or_logical_ref, block264_out_not_ref, block265_out_assign_ref, block265_out_always_comb_ref, block265_out_always_ff_ref} ^ {block42_done_dut, block49_out_dut, block50_walk_left_dut, block50_walk_right_dut, block52_out_dut, block55_out_dut, block56_out_dut, block56_valid_dut, block57_walk_left_dut, block57_aaah_dut, block67_s_dut, block135_out_dut, block150_walk_left_dut, block150_walk_right_dut, block150_digging_dut, block166_Q_dut, block176_out_dut, block235_out_dut, block247_out_dut, block257_out_anotb_dut, block258_f_dut, block259_walk_left_dut, block259_walk_right_dut, block262_out_dut, block263_pos_dut, block264_out_or_bitwise_dut, block264_out_or_logical_dut, block264_out_not_dut, block265_out_assign_dut, block265_out_always_comb_dut, block265_out_always_ff_dut} ^ {block42_done_ref, block49_out_ref, block50_walk_left_ref, block50_walk_right_ref, block52_out_ref, block55_out_ref, block56_out_ref, block56_valid_ref, block57_walk_left_ref, block57_aaah_ref, block67_s_ref, block135_out_ref, block150_walk_left_ref, block150_walk_right_ref, block150_digging_ref, block166_Q_ref, block176_out_ref, block235_out_ref, block247_out_ref, block257_out_anotb_ref, block258_f_ref, block259_walk_left_ref, block259_walk_right_ref, block262_out_ref, block263_pos_ref, block264_out_or_bitwise_ref, block264_out_or_logical_ref, block264_out_not_ref, block265_out_assign_ref, block265_out_always_comb_ref, block265_out_always_ff_ref}));

  always @(posedge clk, negedge clk) begin
    clocks++;
    if (!tb_match) begin
      if (errors == 0) errortime = $time;
      errors++;
    end
    if (block42_done_ref !== (block42_done_ref ^ block42_done_dut ^ block42_done_ref)) begin
      if (errors_block42_done == 0) errortime_block42_done = $time;
      errors_block42_done++;
    end
    if (block49_out_ref !== (block49_out_ref ^ block49_out_dut ^ block49_out_ref)) begin
      if (errors_block49_out == 0) errortime_block49_out = $time;
      errors_block49_out++;
    end
    if (block50_walk_left_ref !== (block50_walk_left_ref ^ block50_walk_left_dut ^ block50_walk_left_ref)) begin
      if (errors_block50_walk_left == 0) errortime_block50_walk_left = $time;
      errors_block50_walk_left++;
    end
    if (block50_walk_right_ref !== (block50_walk_right_ref ^ block50_walk_right_dut ^ block50_walk_right_ref)) begin
      if (errors_block50_walk_right == 0) errortime_block50_walk_right = $time;
      errors_block50_walk_right++;
    end
    if (block52_out_ref !== (block52_out_ref ^ block52_out_dut ^ block52_out_ref)) begin
      if (errors_block52_out == 0) errortime_block52_out = $time;
      errors_block52_out++;
    end
    if (block55_out_ref !== (block55_out_ref ^ block55_out_dut ^ block55_out_ref)) begin
      if (errors_block55_out == 0) errortime_block55_out = $time;
      errors_block55_out++;
    end
    if (block56_out_ref !== (block56_out_ref ^ block56_out_dut ^ block56_out_ref)) begin
      if (errors_block56_out == 0) errortime_block56_out = $time;
      errors_block56_out++;
    end
    if (block56_valid_ref !== (block56_valid_ref ^ block56_valid_dut ^ block56_valid_ref)) begin
      if (errors_block56_valid == 0) errortime_block56_valid = $time;
      errors_block56_valid++;
    end
    if (block57_walk_left_ref !== (block57_walk_left_ref ^ block57_walk_left_dut ^ block57_walk_left_ref)) begin
      if (errors_block57_walk_left == 0) errortime_block57_walk_left = $time;
      errors_block57_walk_left++;
    end
    if (block57_aaah_ref !== (block57_aaah_ref ^ block57_aaah_dut ^ block57_aaah_ref)) begin
      if (errors_block57_aaah == 0) errortime_block57_aaah = $time;
      errors_block57_aaah++;
    end
    if (block67_s_ref !== (block67_s_ref ^ block67_s_dut ^ block67_s_ref)) begin
      if (errors_block67_s == 0) errortime_block67_s = $time;
      errors_block67_s++;
    end
    if (block135_out_ref !== (block135_out_ref ^ block135_out_dut ^ block135_out_ref)) begin
      if (errors_block135_out == 0) errortime_block135_out = $time;
      errors_block135_out++;
    end
    if (block150_walk_left_ref !== (block150_walk_left_ref ^ block150_walk_left_dut ^ block150_walk_left_ref)) begin
      if (errors_block150_walk_left == 0) errortime_block150_walk_left = $time;
      errors_block150_walk_left++;
    end
    if (block150_walk_right_ref !== (block150_walk_right_ref ^ block150_walk_right_dut ^ block150_walk_right_ref)) begin
      if (errors_block150_walk_right == 0) errortime_block150_walk_right = $time;
      errors_block150_walk_right++;
    end
    if (block150_digging_ref !== (block150_digging_ref ^ block150_digging_dut ^ block150_digging_ref)) begin
      if (errors_block150_digging == 0) errortime_block150_digging = $time;
      errors_block150_digging++;
    end
    if (block166_Q_ref !== (block166_Q_ref ^ block166_Q_dut ^ block166_Q_ref)) begin
      if (errors_block166_Q == 0) errortime_block166_Q = $time;
      errors_block166_Q++;
    end
    if (block176_out_ref !== (block176_out_ref ^ block176_out_dut ^ block176_out_ref)) begin
      if (errors_block176_out == 0) errortime_block176_out = $time;
      errors_block176_out++;
    end
    if (block235_out_ref !== (block235_out_ref ^ block235_out_dut ^ block235_out_ref)) begin
      if (errors_block235_out == 0) errortime_block235_out = $time;
      errors_block235_out++;
    end
    if (block247_out_ref !== (block247_out_ref ^ block247_out_dut ^ block247_out_ref)) begin
      if (errors_block247_out == 0) errortime_block247_out = $time;
      errors_block247_out++;
    end
    if (block257_out_anotb_ref !== (block257_out_anotb_ref ^ block257_out_anotb_dut ^ block257_out_anotb_ref)) begin
      if (errors_block257_out_anotb == 0) errortime_block257_out_anotb = $time;
      errors_block257_out_anotb++;
    end
    if (block258_f_ref !== (block258_f_ref ^ block258_f_dut ^ block258_f_ref)) begin
      if (errors_block258_f == 0) errortime_block258_f = $time;
      errors_block258_f++;
    end
    if (block259_walk_left_ref !== (block259_walk_left_ref ^ block259_walk_left_dut ^ block259_walk_left_ref)) begin
      if (errors_block259_walk_left == 0) errortime_block259_walk_left = $time;
      errors_block259_walk_left++;
    end
    if (block259_walk_right_ref !== (block259_walk_right_ref ^ block259_walk_right_dut ^ block259_walk_right_ref)) begin
      if (errors_block259_walk_right == 0) errortime_block259_walk_right = $time;
      errors_block259_walk_right++;
    end
    if (block262_out_ref !== (block262_out_ref ^ block262_out_dut ^ block262_out_ref)) begin
      if (errors_block262_out == 0) errortime_block262_out = $time;
      errors_block262_out++;
    end
    if (block263_pos_ref !== (block263_pos_ref ^ block263_pos_dut ^ block263_pos_ref)) begin
      if (errors_block263_pos == 0) errortime_block263_pos = $time;
      errors_block263_pos++;
    end
    if (block264_out_or_bitwise_ref !== (block264_out_or_bitwise_ref ^ block264_out_or_bitwise_dut ^ block264_out_or_bitwise_ref)) begin
      if (errors_block264_out_or_bitwise == 0) errortime_block264_out_or_bitwise = $time;
      errors_block264_out_or_bitwise++;
    end
    if (block264_out_or_logical_ref !== (block264_out_or_logical_ref ^ block264_out_or_logical_dut ^ block264_out_or_logical_ref)) begin
      if (errors_block264_out_or_logical == 0) errortime_block264_out_or_logical = $time;
      errors_block264_out_or_logical++;
    end
    if (block264_out_not_ref !== (block264_out_not_ref ^ block264_out_not_dut ^ block264_out_not_ref)) begin
      if (errors_block264_out_not == 0) errortime_block264_out_not = $time;
      errors_block264_out_not++;
    end
    if (block265_out_assign_ref !== (block265_out_assign_ref ^ block265_out_assign_dut ^ block265_out_assign_ref)) begin
      if (errors_block265_out_assign == 0) errortime_block265_out_assign = $time;
      errors_block265_out_assign++;
    end
    if (block265_out_always_comb_ref !== (block265_out_always_comb_ref ^ block265_out_always_comb_dut ^ block265_out_always_comb_ref)) begin
      if (errors_block265_out_always_comb == 0) errortime_block265_out_always_comb = $time;
      errors_block265_out_always_comb++;
    end
    if (block265_out_always_ff_ref !== (block265_out_always_ff_ref ^ block265_out_always_ff_dut ^ block265_out_always_ff_ref)) begin
      if (errors_block265_out_always_ff == 0) errortime_block265_out_always_ff = $time;
      errors_block265_out_always_ff++;
    end
  end

  final begin
    if (errors_block42_done) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block42_done", errors_block42_done, errortime_block42_done);
    else $display("Hint: Output '%s' has no mismatches.", "block42_done");
    if (errors_block49_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block49_out", errors_block49_out, errortime_block49_out);
    else $display("Hint: Output '%s' has no mismatches.", "block49_out");
    if (errors_block50_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block50_walk_left", errors_block50_walk_left, errortime_block50_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block50_walk_left");
    if (errors_block50_walk_right) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block50_walk_right", errors_block50_walk_right, errortime_block50_walk_right);
    else $display("Hint: Output '%s' has no mismatches.", "block50_walk_right");
    if (errors_block52_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block52_out", errors_block52_out, errortime_block52_out);
    else $display("Hint: Output '%s' has no mismatches.", "block52_out");
    if (errors_block55_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block55_out", errors_block55_out, errortime_block55_out);
    else $display("Hint: Output '%s' has no mismatches.", "block55_out");
    if (errors_block56_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block56_out", errors_block56_out, errortime_block56_out);
    else $display("Hint: Output '%s' has no mismatches.", "block56_out");
    if (errors_block56_valid) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block56_valid", errors_block56_valid, errortime_block56_valid);
    else $display("Hint: Output '%s' has no mismatches.", "block56_valid");
    if (errors_block57_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block57_walk_left", errors_block57_walk_left, errortime_block57_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block57_walk_left");
    if (errors_block57_aaah) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block57_aaah", errors_block57_aaah, errortime_block57_aaah);
    else $display("Hint: Output '%s' has no mismatches.", "block57_aaah");
    if (errors_block67_s) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block67_s", errors_block67_s, errortime_block67_s);
    else $display("Hint: Output '%s' has no mismatches.", "block67_s");
    if (errors_block135_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block135_out", errors_block135_out, errortime_block135_out);
    else $display("Hint: Output '%s' has no mismatches.", "block135_out");
    if (errors_block150_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block150_walk_left", errors_block150_walk_left, errortime_block150_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block150_walk_left");
    if (errors_block150_walk_right) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block150_walk_right", errors_block150_walk_right, errortime_block150_walk_right);
    else $display("Hint: Output '%s' has no mismatches.", "block150_walk_right");
    if (errors_block150_digging) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block150_digging", errors_block150_digging, errortime_block150_digging);
    else $display("Hint: Output '%s' has no mismatches.", "block150_digging");
    if (errors_block166_Q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block166_Q", errors_block166_Q, errortime_block166_Q);
    else $display("Hint: Output '%s' has no mismatches.", "block166_Q");
    if (errors_block176_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block176_out", errors_block176_out, errortime_block176_out);
    else $display("Hint: Output '%s' has no mismatches.", "block176_out");
    if (errors_block235_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block235_out", errors_block235_out, errortime_block235_out);
    else $display("Hint: Output '%s' has no mismatches.", "block235_out");
    if (errors_block247_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block247_out", errors_block247_out, errortime_block247_out);
    else $display("Hint: Output '%s' has no mismatches.", "block247_out");
    if (errors_block257_out_anotb) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block257_out_anotb", errors_block257_out_anotb, errortime_block257_out_anotb);
    else $display("Hint: Output '%s' has no mismatches.", "block257_out_anotb");
    if (errors_block258_f) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block258_f", errors_block258_f, errortime_block258_f);
    else $display("Hint: Output '%s' has no mismatches.", "block258_f");
    if (errors_block259_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block259_walk_left", errors_block259_walk_left, errortime_block259_walk_left);
    else $display("Hint: Output '%s' has no mismatches.", "block259_walk_left");
    if (errors_block259_walk_right) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block259_walk_right", errors_block259_walk_right, errortime_block259_walk_right);
    else $display("Hint: Output '%s' has no mismatches.", "block259_walk_right");
    if (errors_block262_out) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block262_out", errors_block262_out, errortime_block262_out);
    else $display("Hint: Output '%s' has no mismatches.", "block262_out");
    if (errors_block263_pos) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block263_pos", errors_block263_pos, errortime_block263_pos);
    else $display("Hint: Output '%s' has no mismatches.", "block263_pos");
    if (errors_block264_out_or_bitwise) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block264_out_or_bitwise", errors_block264_out_or_bitwise, errortime_block264_out_or_bitwise);
    else $display("Hint: Output '%s' has no mismatches.", "block264_out_or_bitwise");
    if (errors_block264_out_or_logical) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block264_out_or_logical", errors_block264_out_or_logical, errortime_block264_out_or_logical);
    else $display("Hint: Output '%s' has no mismatches.", "block264_out_or_logical");
    if (errors_block264_out_not) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block264_out_not", errors_block264_out_not, errortime_block264_out_not);
    else $display("Hint: Output '%s' has no mismatches.", "block264_out_not");
    if (errors_block265_out_assign) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block265_out_assign", errors_block265_out_assign, errortime_block265_out_assign);
    else $display("Hint: Output '%s' has no mismatches.", "block265_out_assign");
    if (errors_block265_out_always_comb) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block265_out_always_comb", errors_block265_out_always_comb, errortime_block265_out_always_comb);
    else $display("Hint: Output '%s' has no mismatches.", "block265_out_always_comb");
    if (errors_block265_out_always_ff) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "block265_out_always_ff", errors_block265_out_always_ff, errortime_block265_out_always_ff);
    else $display("Hint: Output '%s' has no mismatches.", "block265_out_always_ff");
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
