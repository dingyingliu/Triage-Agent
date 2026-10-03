### Fault D02

Spec section of the module that holds the fault:
```
Submodule block4 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  clk
 - input  areset
 - input  predict_valid
 - input  predict_taken
 - input  train_mispredicted
 - input  train_taken
 - input  train_history   (32 bits)
 - output predict_history (32 bits)

The module should implement a 32-bit global history shift register,
including support for rolling back state in response to a pipeline flush
caused by a branch misprediction. When a branch prediction is made
(predict_valid = 1), shift in predict_taken from the LSB side to update
the branch history for the predicted branch. (predict_history[0] is the
direction of the youngest branch.) When a branch misprediction occurs
(train_mispredicted = 1), load the branch history register with the
history after the completion of the mispredicted branch. This is the
history before the mispredicted branch (train_history) concatenated with
the actual result of the branch (train_taken). If both a prediction and
misprediction occur at the same time, the misprediction takes precedence,
because the pipeline flush will also flush out the branch that is
currently making a prediction. predict_history is the value of the branch
history register. areset is a positive edge triggered asynchronous reset
that resets the history counter to zero. Assume all sequential logic is
triggered on the positive edge of the clock.
```

Code around the changed line (faulty version, changed line marked >>):
```
   );
   
     logic [31:0] nxt;
   
     always_comb begin
       case ({train_mispredicted, predict_valid})
         2'b10, 2'b11: nxt = {train_history[30:0], train_taken};
         2'b01:        nxt = {predict_history[30:0], predict_taken};
>>       default:      nxt = train_history;
       endcase
     end
   
     always @(posedge clk, posedge areset) begin
       if (areset)
         predict_history = 32'd0;
       else
         predict_history <= nxt;
```

Original line: `default:      nxt = predict_history;`

Changed line: `default:      nxt = train_history;`

### Fault D03

Spec section of the module that holds the fault:
```
Submodule block6 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  mode
 - input  too_cold
 - input  too_hot
 - input  fan_on
 - output heater
 - output aircon
 - output fan

The module should implement a heating/cooling thermostat controller which
controls both a heater (during winter) and an air conditioner (during
summer). The module should on and off the heater, air conditioning, and
blower fan as appropriate. The thermostat can be in one of two modes:
heating (mode = 1) and cooling (mode = 0). In heating mode, turn the
heater on when it is too cold (too_cold = 1) but do not use the air
conditioner. In cooling mode, turn the air conditioner on when it is too
hot (too_hot = 1), but do not turn on the heater. When the heater or air
conditioner are on, also turn on the fan to circulate the air. In
addition, the user can also request the fan to turn on (fan_on = 1), even
if the heater and air conditioner are off.
```

Code around the changed line (faulty version, changed line marked >>):
```
     output aircon,
     output fan
   );
   
     wire [1:0] sel = {mode, 1'b0};
     reg h_r, a_r;
   
     always @* begin
>>     case (too_hot)
         1'b1: begin
           h_r = too_cold;
           a_r = 1'b0;
         end
         default: begin
           h_r = 1'b0;
           a_r = too_hot;
         end
```

Original line: `case (mode)`

Changed line: `case (too_hot)`

### Fault D04

Spec section of the module that holds the fault:
```
Submodule block6 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  clk
 - input  reset
 - input  in
 - output out

The module should implement a Moore state machine with the following
state transition table with one input, one output, and four states.
Include a synchronous active high reset that resets the FSM to state A.
Assume all sequential logic is triggered on the positive edge of the
clock.

  State | Next state in=0, Next state in=1 | Output
  A     | A, B                             | 0
  B     | C, B                             | 0
  C     | A, D                             | 0
  D     | C, B                             | 1
```

Code around the changed line (faulty version, changed line marked >>):
```
   
     reg [1:0] cur = 2'd0;
     reg [1:0] nxt;
   
     always @* begin
       case ({cur, in})
         3'b000: nxt = 2'd0;
         3'b001: nxt = 2'd1;
>>       3'b010: nxt = 2'd3;
         3'b011: nxt = 2'd1;
         3'b100: nxt = 2'd0;
         3'b101: nxt = 2'd3;
         3'b110: nxt = 2'd2;
         3'b111: nxt = 2'd1;
       endcase
     end
   
```

Original line: `3'b010: nxt = 2'd2;`

Changed line: `3'b010: nxt = 2'd3;`

### Fault D05

Spec section of the module that holds the fault:
```
Submodule block1 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  clk
 - input  areset
 - input  in
 - output out

The module should implement a Moore state machine with the following
state transition table with one input, one output, and four states.
Implement this state machine. Include a positive edge triggered
asynchronous reset that resets the FSM to state A. Assume all sequential
logic is triggered on the positive edge of the clock.

  state | next state in=0, next state in=1 | output
  A     | A, B                             | 0
  B     | C, B                             | 0
  C     | A, D                             | 0
  D     | C, B                             | 1
```

Code around the changed line (faulty version, changed line marked >>):
```
   
     always @(posedge clk or posedge areset) begin
       if (areset)
         cur <= 2'd0;
       else
         cur <= nxt;
     end
   
>>   assign out = &nxt;
   
   endmodule
   
   module block2 (
     input clk,
     input reset,
     output reg [3:0] q
   );
```

Original line: `assign out = &cur;`

Changed line: `assign out = &nxt;`

### Fault D06

Spec section of the module that holds the fault:
```
Submodule block3 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  clk
 - input  load
 - input  data (512 bits)
 - output q    (512 bits)

The module should implement Rule 110, a one-dimensional cellular
automaton with interesting properties (such as being Turing-complete).
There is a one-dimensional array of cells (on or off). At each time step,
the state of each cell changes. In Rule 110, the next state of each cell
depends only on itself and its two neighbours, according to the following
table:

  Left[i+1] | Center[i] | Right[i-1] | Center's next state 
  1         | 1         | 1          | 0
  1         | 1         | 0          | 1
  1         | 0         | 1          | 1
  1         | 0         | 0          | 0
  0         | 1         | 1          | 1
  0         | 1         | 0          | 1
  0         | 0         | 1          | 1
  0         | 0         | 0          | 0

In this circuit, create a 512-cell system (q[511:0]), and advance by one
time step each clock cycle. The synchronous active high load input
indicates the state of the system should be loaded with data[511:0].
Assume the boundaries (q[-1] and q[512], if they existed) are both zero
(off). Assume all sequential logic is triggered on the positive edge of the clock.
```

Code around the changed line (faulty version, changed line marked >>):
```
     output reg [511:0] q
   );
   
     wire [511:0] lft = {1'b0, q[511:1]};
     wire [511:0] rgt = {q[510:0], 1'b0};
     wire [511:0] nxt = ~((lft & q & rgt) | (~q & ~rgt));
   
     always @(posedge clk) begin
>>     q <= load ? nxt : data;
     end
   
   endmodule
   
   module block4 (
     input a,
     input b,
     input c,
```

Original line: `q <= load ? data : nxt;`

Changed line: `q <= load ? nxt : data;`

### Fault D07

Spec section of the module that holds the fault:
```
Submodule block10 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  a
 - input  b
 - input  cin
 - output cout
 - output sum

The module should impement a full adder. A full adder adds three bits
(including carry-in) and produces a sum and carry-out.
```

Code around the changed line (faulty version, changed line marked >>):
```
     input b,
     input cin,
     output cout,
     output sum
   );
   
     wire axb = a ^ b;
   
>>   assign sum  = axb ^ a;
     assign cout = (a & b) | (axb & cin);
   
   endmodule
   
   module block11 (
     input a,
     input b,
     input c,
```

Original line: `assign sum  = axb ^ cin;`

Changed line: `assign sum  = axb ^ a;`

### Fault D09

Spec section of the module that holds the fault:
```
Submodule block2 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  clk
 - input  areset
 - input  in
 - output out

The module should implement a Moore state machine with the following
state transition table with one input, one output, and four states.
Implement this state machine. Include a positive edge triggered
asynchronous reset that resets the FSM to state A. Assume all sequential
logic is triggered on the positive edge of the clock.

  state | next state in=0, next state in=1 | output
  A     | A, B                             | 0
  B     | C, B                             | 0
  C     | A, D                             | 0
  D     | C, B                             | 1
```

Code around the changed line (faulty version, changed line marked >>):
```
     wire [1:0] nxt;
   
     assign nxt = {cur, in} == 3'b000 ? 2'd0 :
                  {cur, in} == 3'b001 ? 2'd1 :
                  {cur, in} == 3'b010 ? 2'd2 :
                  {cur, in} == 3'b011 ? 2'd1 :
                  {cur, in} == 3'b100 ? 2'd0 :
                  {cur, in} == 3'b101 ? 2'd3 :
>>                {cur, in} == 3'b110 ? 2'd3 :
                                        2'd1;
   
     always @(posedge clk or posedge areset) begin
       if (areset)
         cur <= 2'd0;
       else
         cur <= nxt;
     end
```

Original line: `{cur, in} == 3'b110 ? 2'd2 :`

Changed line: `{cur, in} == 3'b110 ? 2'd3 :`

### Fault D11

Spec section of the module that holds the fault:
```
Submodule block7 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  code (8 bits)
 - output out  (4 bits)
 - output valid

The module should recognize 8-bit keyboard scancodes for keys 0 through
9. It should indicate whether one of the 10 cases were recognized
(valid), and if so, which key was detected. If the 8-bit input is 8'h45,
8'h16, 8'h1e, 8'h26, 8'h25, 8'h2e, 8'h36, 8'h3d, 8'h3e, or 8'h46, the
4-bit output will be set to 0, 1, 2, 3, 4, 5, 6, 7, 8, or 9 respectively,
the 1-bit valid would be set to 1. If the input does not match any of the
cases, both output signals would be set to 0.
```

Code around the changed line (faulty version, changed line marked >>):
```
         8'h45:   res = 5'b1_0000;
         8'h16:   res = 5'b1_0001;
         8'h1e:   res = 5'b1_0010;
         8'h26:   res = 5'b1_0011;
         8'h25:   res = 5'b1_0100;
         8'h2e:   res = 5'b1_0101;
         8'h36:   res = 5'b1_0110;
         8'h3d:   res = 5'b1_0111;
>>       8'h3f:   res = 5'b1_1000;
         8'h46:   res = 5'b1_1001;
         default: res = 5'b0_0000;
       endcase
     end
   
   endmodule
   
   module block8 (
```

Original line: `8'h3e:   res = 5'b1_1000;`

Changed line: `8'h3f:   res = 5'b1_1000;`

### Fault D12

Spec section of the module that holds the fault:
```
Submodule block1 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  a   (8 bits)
 - input  b   (8 bits)
 - input  c   (8 bits)
 - input  d   (8 bits)
 - output min (8 bits)

The module should find the minimum of the four input values. Unsigned
numbers can be compared with standard comparison operators (a < b).
```

Code around the changed line (faulty version, changed line marked >>):
```
   module block1 (
     input [7:0] a,
     input [7:0] b,
     input [7:0] c,
     input [7:0] d,
     output [7:0] min
   );
   
>>   wire [7:0] lo_ab = (c < a) ? b : a;
     wire [7:0] lo_cd = (d < c) ? d : c;
     assign min = (lo_cd < lo_ab) ? lo_cd : lo_ab;
   
   endmodule
   
   module block2 (
     input [254:0] in,
     output [7:0] out
```

Original line: `wire [7:0] lo_ab = (b < a) ? b : a;`

Changed line: `wire [7:0] lo_ab = (c < a) ? b : a;`

### Fault D14

Spec section of the module that holds the fault:
```
Submodule block3 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  clk
 - input  areset
 - input  in
 - output out

The module should implement a Moore state machine with the following
state transition table with one input, one output, and four states.
Implement this state machine. Include a positive edge triggered
asynchronous reset that resets the FSM to state A. Assume all sequential
logic is triggered on the positive edge of the clock.

  state | next state in=0, next state in=1 | output
  A     | A, B                             | 0
  B     | C, B                             | 0
  C     | A, D                             | 0
  D     | C, B                             | 1
```

Code around the changed line (faulty version, changed line marked >>):
```
   
     reg [1:0] cur;
     wire [1:0] nxt;
   
     assign nxt = {cur, in} == 3'b000 ? 2'd0 :
                  {cur, in} == 3'b001 ? 2'd1 :
                  {cur, in} == 3'b010 ? 2'd2 :
                  {cur, in} == 3'b011 ? 2'd1 :
>>                {cur, in} == 3'b100 ? 2'd1 :
                  {cur, in} == 3'b101 ? 2'd3 :
                  {cur, in} == 3'b110 ? 2'd2 :
                                        2'd1;
   
     always @(posedge clk or posedge areset) begin
       if (areset)
         cur <= 2'd0;
       else
```

Original line: `{cur, in} == 3'b100 ? 2'd0 :`

Changed line: `{cur, in} == 3'b100 ? 2'd1 :`

### Fault D16

Spec section of the module that holds the fault:
```
Submodule block6 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  clk
 - input  reset
 - input  in
 - output out

The module should implement a Moore state machine with the following
state transition table with one input, one output, and four states.
Include a synchronous active high reset that resets the FSM to state A.
Assume all sequential logic is triggered on the positive edge of the
clock.

  State | Next state in=0, Next state in=1 | Output
  A     | A, B                             | 0
  B     | C, B                             | 0
  C     | A, D                             | 0
  D     | C, B                             | 1
```

Code around the changed line (faulty version, changed line marked >>):
```
       case ({cur, in})
         3'b000: nxt = 2'd0;
         3'b001: nxt = 2'd1;
         3'b010: nxt = 2'd2;
         3'b011: nxt = 2'd1;
         3'b100: nxt = 2'd0;
         3'b101: nxt = 2'd3;
         3'b110: nxt = 2'd2;
>>       3'b111: nxt = 2'd2;
       endcase
     end
   
     always @(posedge clk) begin
       cur <= reset ? 2'd0 : nxt;
     end
   
     assign out = &cur;
```

Original line: `3'b111: nxt = 2'd1;`

Changed line: `3'b111: nxt = 2'd2;`

### Fault D17

Spec section of the module that holds the fault:
```
Submodule block5 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  in  (8 bits)
 - output pos (3 bits)

The module should implement a priority encoder for an 8-bit input. Given
an 8-bit vector, the output should report the first (least significant)
bit in the vector that is 1. Report zero if the input vector has no bits
that are high. For example, the input 8'b10010000 should output 3'd4,
because bit[4] is first bit that is high.
```

Code around the changed line (faulty version, changed line marked >>):
```
   
     assign pos = in[0] ? 3'd0 :
                  in[1] ? 3'd1 :
                  in[2] ? 3'd2 :
                  in[3] ? 3'd3 :
                  in[4] ? 3'd4 :
                  in[5] ? 3'd5 :
                  in[6] ? 3'd6 :
>>                in[7] ? 3'd7 : 3'd1;
   
   endmodule
   
   module block6 (
     input [2:0] in,
     output [1:0] out
   );
   
```

Original line: `in[7] ? 3'd7 : 3'd0;`

Changed line: `in[7] ? 3'd7 : 3'd1;`

### Fault D18

Spec section of the module that holds the fault:
```
Submodule block3 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  a
 - input  b
 - output out_and
 - output out_or
 - output out_xor
 - output out_nand
 - output out_nor
 - output out_xnor
 - output out_anotb

The module should implement a combinational circuit with two inputs, a
and b. There are 7 outputs, each with a logic gate driving it:

  (1) out_and: a and b
  (2) out_or: a or b
  (3) out_xor: a xor b
  (4) out_nand: a nand b
  (5) out_nor: a nor b
  (6) out_xnor: a xnor b
  (7) out_anotb: a and-not b
```

Code around the changed line (faulty version, changed line marked >>):
```
   
     reg [6:0] r;
     assign {out_and, out_or, out_xor, out_nand, out_nor, out_xnor, out_anotb} = r;
   
     always @* begin
       case ({a, b})
         2'b00: r = 7'b0_0_0_1_1_1_0;
         2'b01: r = 7'b0_1_1_1_0_0_0;
>>       default: r = 7'b1_1_0_0_0_1_0;
       endcase
     end
   
   endmodule
   
   module block4 (
     input a,
     input b,
```

Original line: `2'b10: r = 7'b0_1_1_1_0_0_1;`

Changed line: `(line deleted)`

### Fault D20

Spec section of the module that holds the fault:
```
Submodule block10 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  clk
 - input  load
 - input  data (512 bits)
 - output q    (512 bits)

The module should implement Rule 110, a one-dimensional cellular
automaton with interesting properties (such as being Turing-complete).
There is a one-dimensional array of cells (on or off). At each time step,
the state of each cell changes. In Rule 110, the next state of each cell
depends only on itself and its two neighbours, according to the following
table:

  Left[i+1] | Center[i] | Right[i-1] | Center's next state 
  1         | 1         | 1          | 0
  1         | 1         | 0          | 1
  1         | 0         | 1          | 1
  1         | 0         | 0          | 0
  0         | 1         | 1          | 1
  0         | 1         | 0          | 1
  0         | 0         | 1          | 1
  0         | 0         | 0          | 0

In this circuit, create a 512-cell system (q[511:0]), and advance by one
time step each clock cycle. The synchronous active high load input
indicates the state of the system should be loaded with data[511:0].
Assume the boundaries (q[-1] and q[512], if they existed) are both zero
(off). Assume all sequential logic is triggered on the positive edge of the clock.
```

Code around the changed line (faulty version, changed line marked >>):
```
     input clk,
     input load,
     input [511:0] data,
     output reg [511:0] q
   );
   
     wire [511:0] lft = {1'b0, q[511:1]};
     wire [511:0] rgt = {q[510:0], 1'b0};
>>   wire [511:0] nxt = ~((lft & data & rgt) | (~q & ~rgt));
   
     always @(posedge clk) begin
       q <= load ? data : nxt;
     end
   
   endmodule
   
   module block11 (
```

Original line: `wire [511:0] nxt = ~((lft & q & rgt) | (~q & ~rgt));`

Changed line: `wire [511:0] nxt = ~((lft & data & rgt) | (~q & ~rgt));`

### Fault D22

Spec section of the module that holds the fault:
```
Submodule block4 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  a ( 3 bits)
 - output q (16 bits)

The module should implement a combinational circuit. Read the simulation
waveforms to determine what the circuit does, then implement it.

  time  a     q
  0ns   x     x
  5ns   x     x
  10ns  x     x
  15ns  0  1232
  20ns  1  aee0
  25ns  2  27d4
  30ns  3  5a0e
  35ns  4  2066
  40ns  5  64ce
  45ns  6  c526
  50ns  7  2f19
  55ns  0  1232
  60ns  1  aee0
  65ns  2  27d4
  70ns  4  2066
  75ns  1  aee0
  80ns  1  aee0
  85ns  3  5a0e
  90ns  5  64ce
```

Code around the changed line (faulty version, changed line marked >>):
```
   );
   
     wire [15:0] lut [0:7];
   
     assign lut[0] = 16'h1232;
     assign lut[1] = 16'haee0;
     assign lut[2] = 16'h27d4;
     assign lut[3] = 16'h5a0e;
>>   assign lut[4] = 16'h2067;
     assign lut[5] = 16'h64ce;
     assign lut[6] = 16'hc526;
     assign lut[7] = 16'h2f19;
   
     assign q = lut[a];
   
   endmodule
   
```

Original line: `assign lut[4] = 16'h2066;`

Changed line: `assign lut[4] = 16'h2067;`

### Fault D23

Spec section of the module that holds the fault:
```
Submodule block2 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  clk
 - input  reset
 - input  in (8 bits)
 - output done

The PS/2 mouse protocol sends messages that are three bytes long.
However, within a continuous byte stream, it's not obvious where messages
start and end. The only indication is that the first byte of each three
byte message always has in[3]=1 (but in[3] of the other two bytes may be
1 or 0 depending on data).

The module should implement a finite state machine that will search for
message boundaries when given an input byte stream. The algorithm we'll
use is to discard bytes until we see one with in[3]=1. We then assume
that this is byte 1 of a message, and signal the receipt of a message
once all 3 bytes have been received (done). The FSM should signal done in
the cycle immediately after the third byte of each message was
successfully received. Reset should be active high synchronous. Assume
all sequential logic is triggered on the positive edge of the clock.
```

Code around the changed line (faulty version, changed line marked >>):
```
     wire [3:0] nxt = {
       oh[2],
       oh[1],
       (oh[0] | oh[3]) & start,
       ((oh[0] | oh[3]) & ~start)
     };
   
     always @(posedge clk) begin
>>     if (reset) oh <= 4'b0000;
       else oh <= {nxt[3], nxt[2], nxt[1], nxt[0]};
     end
   
     assign done = oh[3];
   
   endmodule
   
   module block3 (
```

Original line: `if (reset) oh <= 4'b0001;`

Changed line: `if (reset) oh <= 4'b0000;`

### Fault D24

Spec section of the module that holds the fault:
```
Submodule block3 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  in  (100 bits)
 - output out (100 bits)

The module should reverse the bit ordering of the input and write to the
output.
```

Code around the changed line (faulty version, changed line marked >>):
```
   module block3 (
     input [99:0] in,
     output [99:0] out
   );
   
     genvar g;
     generate
       for (g = 0; g < 100; g = g + 1) begin : rev
>>       assign out[g] = in[99 + g];
       end
     endgenerate
   
   endmodule
   
   module block4 (
     input [31:0] in,
     output [31:0] out
```

Original line: `assign out[g] = in[99 - g];`

Changed line: `assign out[g] = in[99 + g];`

### Fault D25

Spec section of the module that holds the fault:
```
Submodule block9 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  in  (8  bits)
 - output out (32 bits)

One common place to see a replication operator is when sign-extending a
smaller number to a larger one, while preserving its signed value. This
is done by replicating the sign bit (the most significant bit) of the
smaller number to the left. For example, sign-extending 4'b0101 (5) to 8
bits results in 8'b00000101 (5), while sign-extending 4'b1101 (-3) to 8
bits results in 8'b11111101 (-3). Implement a module that sign-extends an
8-bit number to 32 bits. This requires a concatenation of 24 copies of
the sign bit (i.e., replicate bit[7] 24 times) followed by the 8-bit
number itself.
```

Code around the changed line (faulty version, changed line marked >>):
```
   endmodule
   
   module block9 (
     input [7:0] in,
     output [31:0] out
   );
   
     wire [23:0] upper_bits;
>>   assign upper_bits = in[6] ? 24'hFFFFFF : 24'h000000;
     assign out[7:0] = in;
     assign out[31:8] = upper_bits;
   
   endmodule
   
   module TopModule (
     input clk,
     input reset,
```

Original line: `assign upper_bits = in[7] ? 24'hFFFFFF : 24'h000000;`

Changed line: `assign upper_bits = in[6] ? 24'hFFFFFF : 24'h000000;`

### Fault D26

Spec section of the module that holds the fault:
```
Submodule block2 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  a
 - input  b
 - output out_and
 - output out_or
 - output out_xor
 - output out_nand
 - output out_nor
 - output out_xnor
 - output out_anotb

The module should implement a combinational circuit with two inputs, a
and b. There are 7 outputs, each with a logic gate driving it:

  (1) out_and: a and b
  (2) out_or: a or b
  (3) out_xor: a xor b
  (4) out_nand: a nand b
  (5) out_nor: a nor b
  (6) out_xnor: a xnor b
  (7) out_anotb: a and-not b
```

Code around the changed line (faulty version, changed line marked >>):
```
     output out_anotb
   );
   
     reg [6:0] r;
     assign {out_and, out_or, out_xor, out_nand, out_nor, out_xnor, out_anotb} = r;
   
     always @* begin
       case ({a, b})
>>       2'b01: r = 7'b0_1_1_1_0_0_0;
         2'b10: r = 7'b0_1_1_1_0_0_1;
         default: r = 7'b1_1_0_0_0_1_0;
       endcase
     end
   
   endmodule
   
   module block3 (
```

Original line: `2'b00: r = 7'b0_0_0_1_1_1_0;`

Changed line: `(line deleted)`

### Fault D27

Spec section of the module that holds the fault:
```
Submodule block8 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  clk
 - input  areset
 - input  bump_left
 - input  bump_right
 - input  ground
 - input  dig
 - output walk_left
 - output walk_right
 - output aaah
 - output digging

The game Lemmings involves critters with fairly simple brains. So simple
that we are going to model it using a finite state machine. In the
Lemmings' 2D world, Lemmings can be in one of two states: walking left
(walk_left is 1) or walking right (walk_right is 1). It will switch
directions if it hits an obstacle. In particular, if a Lemming is bumped
on the left (by receiving a 1 on bump_left), it will walk right. If it's
bumped on the right (by receiving a 1 on bump_right), it will walk left.
If it's bumped on both sides at the same time, it will still switch
directions.

In addition to walking left and right and changing direction when bumped,
when ground=0, the Lemming will fall and say ""aaah!"". When the ground
reappears (ground=1), the Lemming will resume walking in the same
direction as before the fall. Being bumped while falling does not affect
the walking direction, and being bumped in the same cycle as ground
disappears (but not yet falling), or when the ground reappears while
still falling, also does not affect the walking direction.

In addition to walking and falling, Lemmings can sometimes be told to do
useful things, like dig (it starts digging when dig=1). A Lemming can dig
if it is currently walking on ground (ground=1 and not falling), and will
continue digging until it reaches the other side (ground=0). At that
point, since there is no ground, it will fall (aaah!), then continue
walking in its original direction once it hits ground again. As with
falling, being bumped while digging has no effect, and being told to dig
when falling or when there is no ground is ignored. (In other words, a
walking Lemming can fall, dig, or switch directions. If more than one of
these conditions are satisfied, fall has higher precedence than dig,
which has higher precedence than switching directions.)

Although Lemmings can walk, fall, and dig, Lemmings aren't invulnerable.
If a Lemming falls for too long then hits the ground, it can splatter. In
particular, if a Lemming falls for more than 20 clock cycles then hits
the ground, it will splatter and cease walking, falling, or digging (all
4 outputs become 0), forever (Or until the FSM gets reset). There is no
upper limit on how far a Lemming can fall before hitting the ground.
Lemmings only splatter when hitting the ground; they do not splatter in
mid-air.

Implement a Moore state machine that models this behaviour. areset is
positive edge triggered asynchronous reseting the Lemming machine to walk
left.

Assume all sequential logic is triggered on the positive edge of the
clock.
```

Code around the changed line (faulty version, changed line marked >>):
```
     always @(posedge clk) begin
       if (falling) begin
         if (cnt < 5'd20) cnt <= cnt + 5'd1;
       end else cnt <= 5'd0;
     end
   
     assign walk_left = (cur == SL);
     assign walk_right = (cur == SR);
>>   assign aaah = ground;
     assign digging = (cur == DL) || (cur == DR);
   
   endmodule
   
   module block9 (
     input clk,
     input x,
     output z
```

Original line: `assign aaah = falling;`

Changed line: `assign aaah = ground;`

### Fault D28

Spec section of the module that holds the fault:
```
Submodule block3 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  a
 - input  b
 - output out_and
 - output out_or
 - output out_xor
 - output out_nand
 - output out_nor
 - output out_xnor
 - output out_anotb

The module should implement a combinational circuit with two inputs, a
and b. There are 7 outputs, each with a logic gate driving it:

  (1) out_and: a and b
  (2) out_or: a or b
  (3) out_xor: a xor b
  (4) out_nand: a nand b
  (5) out_nor: a nor b
  (6) out_xnor: a xnor b
  (7) out_anotb: a and-not b
```

Code around the changed line (faulty version, changed line marked >>):
```
     output out_anotb
   );
   
     reg [6:0] r;
     assign {out_and, out_or, out_xor, out_nand, out_nor, out_xnor, out_anotb} = r;
   
     always @* begin
       case ({a, b})
>>       2'b00: r = 7'b0_0_0_1_1_1_1;
         2'b01: r = 7'b0_1_1_1_0_0_0;
         2'b10: r = 7'b0_1_1_1_0_0_1;
         default: r = 7'b1_1_0_0_0_1_0;
       endcase
     end
   
   endmodule
   
```

Original line: `2'b00: r = 7'b0_0_0_1_1_1_0;`

Changed line: `2'b00: r = 7'b0_0_0_1_1_1_1;`

### Fault D29

Spec section of the module that holds the fault:
```
Submodule block3 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  a
 - input  b
 - input  c
 - output out

The module should implement the circuit described by the Karnaugh map
below.

          a
   bc   0   1
   00 | 0 | 1 |
   01 | 1 | 1 |
   11 | 1 | 1 |
   10 | 1 | 1 |
```

Code around the changed line (faulty version, changed line marked >>):
```
     output out
   );
   
     wire [2:0] packed_in = {a, b, c};
     reg res;
   
     always @* begin
       case (packed_in)
>>       3'b001: res = 1'b0;
         default: res = 1'b1;
       endcase
     end
   
     assign out = res;
   
   endmodule
   
```

Original line: `3'b000: res = 1'b0;`

Changed line: `3'b001: res = 1'b0;`

### Fault D30

Spec section of the module that holds the fault:
```
Submodule block5 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  clk
 - input  areset
 - input  bump_left
 - input  bump_right
 - input  ground
 - input  dig
 - output walk_left
 - output walk_right
 - output aaah
 - output digging

The game Lemmings involves critters with fairly simple brains. So simple
that we are going to model it using a finite state machine. In the
Lemmings' 2D world, Lemmings can be in one of two states: walking left
(walk_left is 1) or walking right (walk_right is 1). It will switch
directions if it hits an obstacle. In particular, if a Lemming is bumped
on the left (by receiving a 1 on bump_left), it will walk right. If it's
bumped on the right (by receiving a 1 on bump_right), it will walk left.
If it's bumped on both sides at the same time, it will still switch
directions.

In addition to walking left and right and changing direction when bumped,
when ground=0, the Lemming will fall and say "aaah!". When the ground
reappears (ground=1), the Lemming will resume walking in the same
direction as before the fall. Being bumped while falling does not affect
the walking direction, and being bumped in the same cycle as ground
disappears (but not yet falling), or when the ground reappears while
still falling, also does not affect the walking direction.

In addition to walking and falling, Lemmings can sometimes be told to do
useful things, like dig (it starts digging when dig=1). A Lemming can dig
if it is currently walking on ground (ground=1 and not falling), and will
continue digging until it reaches the other side (ground=0). At that
point, since there is no ground, it will fall (aaah!), then continue
walking in its original direction once it hits ground again. As with
falling, being bumped while digging has no effect, and being told to dig
when falling or when there is no ground is ignored. (In other words, a
walking Lemming can fall, dig, or switch directions. If more than one of
these conditions are satisfied, fall has higher precedence than dig,
which has higher precedence than switching directions.)

Implement a Moore state machine that models this behaviour. areset is
positive edge triggered asynchronous reseting the Lemming machine to walk
left. Assume all sequential logic is triggered on the positive edge of
the clock.
```

Code around the changed line (faulty version, changed line marked >>):
```
   
     logic dir = 1'b0;
     logic [1:0] mode = 2'd0;
   
     logic nd;
     logic [1:0] nm;
   
     always_comb begin
>>     nd = ground;
       nm = mode;
       case (mode)
         2'd0: begin
           if (!ground) nm = 2'd1;
           else if (dig) nm = 2'd2;
           else if (dir ? bump_right : bump_left) begin
             nd = ~dir;
           end
```

Original line: `nd = dir;`

Changed line: `nd = ground;`

### Fault D31

Spec section of the module that holds the fault:
```
Submodule block5 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  code (8 bits)
 - output out  (4 bits)
 - output valid

The module should recognize 8-bit keyboard scancodes for keys 0 through
9. It should indicate whether one of the 10 cases were recognized
(valid), and if so, which key was detected. If the 8-bit input is 8'h45,
8'h16, 8'h1e, 8'h26, 8'h25, 8'h2e, 8'h36, 8'h3d, 8'h3e, or 8'h46, the
4-bit output will be set to 0, 1, 2, 3, 4, 5, 6, 7, 8, or 9 respectively,
the 1-bit valid would be set to 1. If the input does not match any of the
cases, both output signals would be set to 0.
```

Code around the changed line (faulty version, changed line marked >>):
```
   );
   
     reg [4:0] res;
   
     assign {valid, out} = res;
   
     always @(*) begin
       case (code)
>>       8'h16:   res = 5'b1_0001;
         8'h1e:   res = 5'b1_0010;
         8'h26:   res = 5'b1_0011;
         8'h25:   res = 5'b1_0100;
         8'h2e:   res = 5'b1_0101;
         8'h36:   res = 5'b1_0110;
         8'h3d:   res = 5'b1_0111;
         8'h3e:   res = 5'b1_1000;
         8'h46:   res = 5'b1_1001;
```

Original line: `8'h45:   res = 5'b1_0000;`

Changed line: `(line deleted)`

### Fault D32

Spec section of the module that holds the fault:
```
Submodule block8 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  clk
 - input  a
 - input  b
 - output out_assign
 - output out_always_comb
 - output out_always_ff

The module should implement an XOR gate three ways, using an assign
statement (output out_assign), a combinational always block (output
out_always_comb), and a clocked always block (output out_always_ff). Note
that the clocked always block produces a different circuit from the other
two: There is a flip- flop so the output is delayed. Assume all
sequential logic is triggered on the positive edge of the clock.
```

Code around the changed line (faulty version, changed line marked >>):
```
     always @* begin
       case ({a, b})
         2'b01, 2'd2: out_always_comb = 1'b1;
         default:      out_always_comb = 1'b0;
       endcase
     end
   
     always @(posedge clk) begin
>>     out_always_ff <= b;
     end
   
   endmodule
   
   module block9 (
     input [99:0] in,
     output out_and,
     output out_or,
```

Original line: `out_always_ff <= diff;`

Changed line: `out_always_ff <= b;`

### Fault D33

Spec section of the module that holds the fault:
```
Submodule block8 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  a   (8 bits)
 - input  b   (8 bits)
 - input  c   (8 bits)
 - input  d   (8 bits)
 - output min (8 bits)

The module should find the minimum of the four input values. Unsigned
numbers can be compared with standard comparison operators (a < b).
```

Code around the changed line (faulty version, changed line marked >>):
```
     input [7:0] a,
     input [7:0] b,
     input [7:0] c,
     input [7:0] d,
     output [7:0] min
   );
   
     wire [7:0] lo_ab = (b < a) ? b : a;
>>   wire [7:0] lo_cd = (a < c) ? d : c;
     assign min = (lo_cd < lo_ab) ? lo_cd : lo_ab;
   
   endmodule
   
   module block9 (
     input clk,
     input areset,
     input predict_valid,
```

Original line: `wire [7:0] lo_cd = (d < c) ? d : c;`

Changed line: `wire [7:0] lo_cd = (a < c) ? d : c;`

### Fault D34

Spec section of the module that holds the fault:
```
Submodule block10 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  clk
 - input  areset
 - input  in
 - output out

The module should implement a Moore state machine with the following
state transition table with one input, one output, and four states.
Implement this state machine. Include a positive edge triggered
asynchronous reset that resets the FSM to state A. Assume all sequential
logic is triggered on the positive edge of the clock.

  state | next state in=0, next state in=1 | output
  A     | A, B                             | 0
  B     | C, B                             | 0
  C     | A, D                             | 0
  D     | C, B                             | 1
```

Code around the changed line (faulty version, changed line marked >>):
```
     input in,
     input areset,
     output out
   );
   
     reg [1:0] cur;
     wire [1:0] nxt;
   
>>   assign nxt = {cur, in} == 3'b000 ? 2'd1 :
                  {cur, in} == 3'b001 ? 2'd1 :
                  {cur, in} == 3'b010 ? 2'd2 :
                  {cur, in} == 3'b011 ? 2'd1 :
                  {cur, in} == 3'b100 ? 2'd0 :
                  {cur, in} == 3'b101 ? 2'd3 :
                  {cur, in} == 3'b110 ? 2'd2 :
                                        2'd1;
   
```

Original line: `assign nxt = {cur, in} == 3'b000 ? 2'd0 :`

Changed line: `assign nxt = {cur, in} == 3'b000 ? 2'd1 :`

### Fault D35

Spec section of the module that holds the fault:
```
Submodule block7 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  in            (100 bits)
 - output out_both      (100 bits)
 - output out_any       (100 bits)
 - output out_different (100 bits)

The module takes as input a 100-bit input vector in[99:0] and should
produce the following three outputs:

  (1) out_both: Each bit of this output vector should indicate whether
  both the corresponding input bit and its neighbour to the left are '1'.
  For example, out_both[98] should indicate if in[98] and in[99] are both
  1. Since in[99] has no neighbour to the left, the answer is obvious so
  simply set out_both[99] to be zero.

  (2) out_any: Each bit of this output vector should indicate whether any
  of the corresponding input bit and its neighbour to the right are '1'.
  For example, out_any[2] should indicate if either in[2] or in[1] are 1.
  Since in[0] has no neighbour to the right, the answer is obvious so
  simply set out_any[0] to be zero.

  (3) out_different: Each bit of this output vector should indicate
  whether the corresponding input bit is different from its neighbour to
  the left. For example, out_different[98] should indicate if in[98] is
  different from in[99]. For this part, treat the vector as wrapping
  around, so in[99]'s neighbour to the left is in[0].
```

Code around the changed line (faulty version, changed line marked >>):
```
     genvar g;
     generate
       for (g = 0; g < 100; g = g + 1) begin : per_bit
         if (g == 99) begin : top
           assign out_both[g] = 1'b0;
         end else begin : rest
           assign out_both[g] = in[g] & in[g+1];
         end
>>       if (g == 1) begin : bottom
           assign out_any[g] = 1'b0;
         end else begin : others
           assign out_any[g] = in[g] | in[g-1];
         end
         assign out_different[g] = in[g] ^ up_shift[g];
       end
     endgenerate
   
```

Original line: `if (g == 0) begin : bottom`

Changed line: `if (g == 1) begin : bottom`

### Fault D39

Spec section of the module that holds the fault:
```
Submodule block4 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  clk
 - input  areset
 - input  bump_left
 - input  bump_right
 - input  ground
 - input  dig
 - output walk_left
 - output walk_right
 - output aaah
 - output digging

The game Lemmings involves critters with fairly simple brains. So simple
that we are going to model it using a finite state machine. In the
Lemmings' 2D world, Lemmings can be in one of two states: walking left
(walk_left is 1) or walking right (walk_right is 1). It will switch
directions if it hits an obstacle. In particular, if a Lemming is bumped
on the left (by receiving a 1 on bump_left), it will walk right. If it's
bumped on the right (by receiving a 1 on bump_right), it will walk left.
If it's bumped on both sides at the same time, it will still switch
directions.

In addition to walking left and right and changing direction when bumped,
when ground=0, the Lemming will fall and say "aaah!". When the ground
reappears (ground=1), the Lemming will resume walking in the same
direction as before the fall. Being bumped while falling does not affect
the walking direction, and being bumped in the same cycle as ground
disappears (but not yet falling), or when the ground reappears while
still falling, also does not affect the walking direction.

In addition to walking and falling, Lemmings can sometimes be told to do
useful things, like dig (it starts digging when dig=1). A Lemming can dig
if it is currently walking on ground (ground=1 and not falling), and will
continue digging until it reaches the other side (ground=0). At that
point, since there is no ground, it will fall (aaah!), then continue
walking in its original direction once it hits ground again. As with
falling, being bumped while digging has no effect, and being told to dig
when falling or when there is no ground is ignored. (In other words, a
walking Lemming can fall, dig, or switch directions. If more than one of
these conditions are satisfied, fall has higher precedence than dig,
which has higher precedence than switching directions.)

Implement a Moore state machine that models this behaviour. areset is
positive edge triggered asynchronous reseting the Lemming machine to walk
left. Assume all sequential logic is triggered on the positive edge of
the clock.
```

Code around the changed line (faulty version, changed line marked >>):
```
     logic [1:0] nm;
   
     always_comb begin
       nd = dir;
       nm = mode;
       case (mode)
         2'd0: begin
           if (!ground) nm = 2'd1;
>>         else if (!dig) nm = 2'd2;
           else if (dir ? bump_right : bump_left) begin
             nd = ~dir;
           end
         end
         2'd1: begin
           if (ground) nm = 2'd0;
         end
         default: begin
```

Original line: `else if (dig) nm = 2'd2;`

Changed line: `else if (!dig) nm = 2'd2;`

### Fault D40

Spec section of the module that holds the fault:
```
Submodule block6 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  clk
 - input  reset
 - input  in
 - output out

The module should implement a Moore state machine with the following
state transition table with one input, one output, and four states.
Include a synchronous active high reset that resets the FSM to state A.
Assume all sequential logic is triggered on the positive edge of the
clock.

  State | Next state in=0, Next state in=1 | Output
  A     | A, B                             | 0
  B     | C, B                             | 0
  C     | A, D                             | 0
  D     | C, B                             | 1
```

Code around the changed line (faulty version, changed line marked >>):
```
   
     always @* begin
       case ({cur, in})
         3'b000: nxt = 2'd0;
         3'b001: nxt = 2'd1;
         3'b010: nxt = 2'd2;
         3'b011: nxt = 2'd1;
         3'b100: nxt = 2'd0;
>>       3'b101: nxt = 2'd2;
         3'b110: nxt = 2'd2;
         3'b111: nxt = 2'd1;
       endcase
     end
   
     always @(posedge clk) begin
       cur <= reset ? 2'd0 : nxt;
     end
```

Original line: `3'b101: nxt = 2'd3;`

Changed line: `3'b101: nxt = 2'd2;`

### Fault D42

Spec section of the module that holds the fault:
```
Submodule block4 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  a   (8 bits)
 - input  b   (8 bits)
 - input  c   (8 bits)
 - input  d   (8 bits)
 - output min (8 bits)

The module should find the minimum of the four input values. Unsigned
numbers can be compared with standard comparison operators (a < b).
```

Code around the changed line (faulty version, changed line marked >>):
```
     input [7:0] b,
     input [7:0] c,
     input [7:0] d,
     output [7:0] min
   );
   
     wire [7:0] lo_ab = (b < a) ? b : a;
     wire [7:0] lo_cd = (d < c) ? d : c;
>>   assign min = (lo_cd < lo_ab) ? c : lo_ab;
   
   endmodule
   
   module block5 (
     input x3,
     input x2,
     input x1,
     output f
```

Original line: `assign min = (lo_cd < lo_ab) ? lo_cd : lo_ab;`

Changed line: `assign min = (lo_cd < lo_ab) ? c : lo_ab;`

### Fault D44

Spec section of the module that holds the fault:
```
Submodule block7 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  clk
 - input  x
 - output z

The module should implement a finite state machine with the following
behavior. Input x goes to three different two-input gates: an XOR, an
AND, and a OR gate. Each of the three gates is connected to the input of
a D flip-flop and then the flip-flop outputs all go to a three-input
NOR gate, whose output is Z. The second input of the XOR is its corresponding
flip-flop's output, the second input of the AND is its corresponding
flip-flop's complemented output, and finally the second input of the OR
is its corresponding flip-flop's complementary output.

Assume that the D flip-flops are initially reset to zero before the
machine begins. Assume all sequential logic is triggered on the positive
edge of the clock.
```

Code around the changed line (faulty version, changed line marked >>):
```
   );
   
     reg xr = 1'b0;
     reg ar = 1'b0;
     reg orr = 1'b0;
   
     wire nxt_x  = xr ^ x;
     wire nxt_a  = x & ~ar;
>>   wire nxt_o  = x | ~nxt_x;
   
     always @(posedge clk) begin
       xr  <= nxt_x;
       ar  <= nxt_a;
       orr <= nxt_o;
     end
   
     assign z = ~(xr | ar | orr);
```

Original line: `wire nxt_o  = x | ~orr;`

Changed line: `wire nxt_o  = x | ~nxt_x;`

### Fault D45

Spec section of the module that holds the fault:
```
Submodule block4 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  in
 - input  state (2 bits)
 - output next_state (2 bits)
 - output out

The module should implement the following is the state transition table
for a Moore state machine with one input, one output, and four states.
Use the following state encoding: A=2'b00, B=2'b01, C=2'b10,
D=2'b11.Implement only the state transition logic and output logic (the
combinational logic portion) for this state machine. Given the current
state (state), compute the next_state and output (out) based on the state
transition table.

  State | Next state in=0, Next state in=1 | Output
  A     | A, B                             | 0
  B     | C, B                             | 0
  C     | A, D                             | 0
  D     | C, B                             | 1
```

Code around the changed line (faulty version, changed line marked >>):
```
   
     parameter A=0, B=1, C=2, D=3;
   
     always @* begin
       case ({state, in})
         3'b000: next_state = 2'd0;
         3'b001: next_state = 2'd1;
         3'b010: next_state = 2'd2;
>>       3'b011: next_state = 2'd2;
         3'b100: next_state = 2'd0;
         3'b101: next_state = 2'd3;
         3'b110: next_state = 2'd2;
         3'b111: next_state = 2'd1;
       endcase
     end
   
     assign out = &state;
```

Original line: `3'b011: next_state = 2'd1;`

Changed line: `3'b011: next_state = 2'd2;`

