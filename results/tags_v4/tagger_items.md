### Fault D04

Spec section of the module that holds the fault:
```
Submodule block2 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  a
 - input  b
 - output out_assign
 - output out_alwaysblock

The module should implement an AND gate using both an assign statement
and a combinational always block.
```

Code around the changed line (faulty version, changed line marked >>):
```
   );
   
     assign out_assign = ~(~a | ~b);
   
     always @(*) begin
       case ({a, b})
>>       2'b10: out_alwaysblock = 1'b1;
         default: out_alwaysblock = 1'b0;
       endcase
     end
   
   endmodule
   
```

Original line: `2'b11: out_alwaysblock = 1'b1;`

Changed line: `2'b10: out_alwaysblock = 1'b1;`

### Fault D05

Spec section of the module that holds the fault:
```
Submodule block4 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  in (100 bits)
 - output out_and
 - output out_or
 - output out_xor

The module should implement a combinational circuit with 100 inputs,
in[99:0]. There are 3 outputs:

  (1) out_and : output of a 100-input AND gate
  (2) out_or  : output of a 100-input OR  gate
  (3) out_xor : output of a 100-input XOR gate
```

Code around the changed line (faulty version, changed line marked >>):
```
     end
   
     assign ones_count = acc;
   
     assign out_and = (ones_count == 7'd100);
     assign out_or  = (ones_count != 7'd0);
>>   assign out_xor = ones_count[1];
   
   endmodule
   
   module block5 (
     input [3:0] x,
     output logic f
```

Original line: `assign out_xor = ones_count[0];`

Changed line: `assign out_xor = ones_count[1];`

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
   
     wire [511:0] lft = {1'b0, q[511:1]};
     wire [511:0] rgt = {q[510:0], 1'b0};
     wire [511:0] nxt = ~((lft & q & rgt) | (~q & ~rgt));
   
     always @(posedge clk) begin
>>     q <= load ? nxt : data;
     end
   
   endmodule
   
   module block4 (
     input a,
```

Original line: `q <= load ? data : nxt;`

Changed line: `q <= load ? nxt : data;`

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
```

Original line: `8'h3e:   res = 5'b1_1000;`

Changed line: `8'h3f:   res = 5'b1_1000;`

### Fault D12

Spec section of the module that holds the fault:
```
Submodule block10 has the following interface. All input and output ports are one bit unless otherwise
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
   
     always_comb begin
       nd = dir;
       nm = mode;
       case (mode)
         2'd0: begin
>>         if (!ground) nm = 2'd2;
           else if (dig) nm = 2'd2;
           else if (dir ? bump_right : bump_left) begin
             nd = ~dir;
           end
         end
         2'd1: begin
```

Original line: `if (!ground) nm = 2'd1;`

Changed line: `if (!ground) nm = 2'd2;`

### Fault D13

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
       for (g = 0; g < 100; g = g + 1) begin : per_bit
         if (g == 99) begin : top
           assign out_both[g] = 1'b0;
         end else begin : rest
           assign out_both[g] = in[g+1] & in[g];
         end
>>       if (g == 1) begin : bottom
           assign out_any[g] = 1'b0;
         end else begin : others
           assign out_any[g] = in[g] | in[g-1];
         end
         assign out_different[g] = in[g] ^ up_shift[g];
       end
```

Original line: `if (g == 0) begin : bottom`

Changed line: `if (g == 1) begin : bottom`

### Fault D16

Spec section of the module that holds the fault:
```
Submodule block1 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  clk
 - input  reset
 - input  d (8 bits)
 - output q (8 bits)

Implement a module that includes 8 D flip-flops with active high
synchronous reset. The flip-flops must be reset to 0x34 rather than zero.
All DFFs should be triggered by the negative edge of clk.
```

Code around the changed line (faulty version, changed line marked >>):
```
     input clk,
     input [7:0] d,
     input reset,
     output reg [7:0] q
   );
   
>>   wire [7:0] nxt = reset ? 8'b00110101 : d;
   
     always @(negedge clk) begin
       q <= nxt;
     end
   
   endmodule
```

Original line: `wire [7:0] nxt = reset ? 8'b00110100 : d;`

Changed line: `wire [7:0] nxt = reset ? 8'b00110101 : d;`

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
   
     always @(posedge clk) begin
       if (reset) oh <= 4'b0001;
       else oh <= {nxt[3], nxt[2], nxt[1], nxt[0]};
     end
   
>>   assign done = oh[2];
   
   endmodule
   
   module block3 (
     input a,
     input b,
```

Original line: `assign done = oh[3];`

Changed line: `assign done = oh[2];`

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
   module block9 (
     input [7:0] in,
     output [31:0] out
   );
   
     wire [23:0] upper_bits;
>>   assign upper_bits = in[7] ? 24'hFFFFFF : 24'h000001;
     assign out[7:0] = in;
     assign out[31:8] = upper_bits;
   
   endmodule
   
   module TopModule (
```

Original line: `assign upper_bits = in[7] ? 24'hFFFFFF : 24'h000000;`

Changed line: `assign upper_bits = in[7] ? 24'hFFFFFF : 24'h000001;`

### Fault D26

Spec section of the module that holds the fault:
```
Submodule block10 has the following interface. All input and output ports are one bit unless otherwise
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
     assign lut[1] = 16'haee0;
     assign lut[2] = 16'h27d4;
     assign lut[3] = 16'h5a0e;
     assign lut[4] = 16'h2066;
     assign lut[5] = 16'h64ce;
     assign lut[6] = 16'hc526;
>>   assign lut[7] = 16'h2f1a;
   
     assign q = lut[a];
   
   endmodule
   
   module TopModule (
```

Original line: `assign lut[7] = 16'h2f19;`

Changed line: `assign lut[7] = 16'h2f1a;`

### Fault D29

Spec section of the module that holds the fault:
```
Submodule block6 has the following interface. All input and output ports are one bit unless otherwise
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
                  in[1] ? 3'd1 :
                  in[2] ? 3'd2 :
                  in[3] ? 3'd3 :
                  in[4] ? 3'd4 :
                  in[5] ? 3'd5 :
                  in[6] ? 3'd6 :
>>                in[7] ? 3'd7 : 3'd1;
   
   endmodule
   
   module TopModule (
     input clk,
     input reset,
```

Original line: `in[7] ? 3'd7 : 3'd0;`

Changed line: `in[7] ? 3'd7 : 3'd1;`

### Fault D30

Spec section of the module that holds the fault:
```
Submodule block4 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  a   (16 bits)
 - input  b   (16 bits)
 - input  c   (16 bits)
 - input  d   (16 bits)
 - input  e   (16 bits)
 - input  f   (16 bits)
 - input  g   (16 bits)
 - input  h   (16 bits)
 - input  i   (16 bits)
 - input  sel ( 4 bits)
 - output out (16 bits)

The module should implement a 16-bit wide, 9-to-1 multiplexer. sel=0
chooses a, sel=1 chooses b, etc. For the unused cases (sel=9 to 15), set
all output bits to '1'.
```

Code around the changed line (faulty version, changed line marked >>):
```
     assign bus[5] = f;
     assign bus[6] = g;
     assign bus[7] = h;
     assign bus[8] = i;
   
     always_comb begin
>>     if (sel < 4'd10)
         out = bus[sel];
       else
         out = 16'hFFFF;
     end
   
   endmodule
```

Original line: `if (sel < 4'd9)`

Changed line: `if (sel < 4'd10)`

### Fault D33

Spec section of the module that holds the fault:
```
Submodule block1 has the following interface. All input and output ports are one bit unless otherwise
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
   
     always @* begin
       case ({a, b})
         2'b00: r = 7'b0_0_0_1_1_1_0;
         2'b01: r = 7'b0_1_1_1_0_0_0;
         2'b10: r = 7'b0_1_1_1_0_0_1;
>>       default: r = 7'b1_1_0_0_0_1_1;
       endcase
     end
   
   endmodule
   
   module block2 (
```

Original line: `default: r = 7'b1_1_0_0_0_1_0;`

Changed line: `default: r = 7'b1_1_0_0_0_1_1;`

### Fault D37

Spec section of the module that holds the fault:
```
Submodule block2 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  clk
 - input  j
 - input  k
 - output Q

The module should implement a JK flip-flop with the following truth
table. Note: Qold is the output of the flip-flop before the positive
clock edge.

  J | K | Q
  0 | 0 | Qold
  0 | 1 | 0
  1 | 0 | 1
  1 | 1 | ~Qold
```

Code around the changed line (faulty version, changed line marked >>):
```
     output reg Q
   );
   
     always @(posedge clk) begin
       case ({j, k})
         2'b00: Q <= Q;
>>       2'b01: Q <= 1'b1;
         2'b10: Q <= 1'b1;
         2'b11: Q <= ~Q;
       endcase
     end
   
   endmodule
```

Original line: `2'b01: Q <= 1'b0;`

Changed line: `2'b01: Q <= 1'b1;`

### Fault D42

Spec section of the module that holds the fault:
```
Submodule block10 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  in  (100 bits)
 - output out (100 bits)

The module should reverse the bit ordering of the input and write to the
output.
```

Code around the changed line (faulty version, changed line marked >>):
```
     output [99:0] out
   );
   
     genvar g;
     generate
       for (g = 0; g < 100; g = g + 1) begin : rev
>>       assign out[g] = in[98 - g];
       end
     endgenerate
   
   endmodule
   
   module block11 (
```

Original line: `assign out[g] = in[99 - g];`

Changed line: `assign out[g] = in[98 - g];`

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
     reg xr = 1'b0;
     reg ar = 1'b0;
     reg orr = 1'b0;
   
     wire nxt_x  = xr ^ x;
     wire nxt_a  = x & ~ar;
>>   wire nxt_o  = x & ~orr;
   
     always @(posedge clk) begin
       xr  <= nxt_x;
       ar  <= nxt_a;
       orr <= nxt_o;
     end
```

Original line: `wire nxt_o  = x | ~orr;`

Changed line: `wire nxt_o  = x & ~orr;`

### Fault D47

Spec section of the module that holds the fault:
```
Submodule block8 has the following interface. All input and output ports are one bit unless otherwise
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
   );
   
     reg [1:0] cur;
     wire [1:0] nxt;
   
     assign nxt = {cur, in} == 3'b000 ? 2'b00 :
>>                {cur, in} == 3'b001 ? 2'd2 :
                  {cur, in} == 3'b010 ? 2'd2 :
                  {cur, in} == 3'b011 ? 2'd1 :
                  {cur, in} == 3'b100 ? 2'd0 :
                  {cur, in} == 3'b101 ? 2'd3 :
                  {cur, in} == 3'b110 ? 2'd2 :
                                        2'd1;
```

Original line: `{cur, in} == 3'b001 ? 2'd1 :`

Changed line: `{cur, in} == 3'b001 ? 2'd2 :`

### Fault D48

Spec section of the module that holds the fault:
```
Submodule block1 has the following interface. All input and output ports are one bit unless otherwise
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
>>       3'b100: nxt = 2'd1;
         3'b101: nxt = 2'd3;
         3'b110: nxt = 2'd2;
         3'b111: nxt = 2'd1;
       endcase
     end
   
```

Original line: `3'b100: nxt = 2'd0;`

Changed line: `3'b100: nxt = 2'd1;`

### Fault D49

Spec section of the module that holds the fault:
```
Submodule block4 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  x
 - input  y
 - output z

The module should implement the boolean function z = (x^y) & x.
```

Code around the changed line (faulty version, changed line marked >>):
```
   );
   
     reg result;
   
     always @* begin
       case ({x, y})
>>       2'b11:   result = 1'b1;
         default: result = 1'b0;
       endcase
     end
   
     assign z = result;
   
```

Original line: `2'b10:   result = 1'b1;`

Changed line: `2'b11:   result = 1'b1;`

### Fault D52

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
       case ({state, in})
         3'b000: next_state = 2'd0;
         3'b001: next_state = 2'd1;
         3'b010: next_state = 2'd2;
         3'b011: next_state = 2'd1;
         3'b100: next_state = 2'd0;
>>       3'b101: next_state = 2'd2;
         3'b110: next_state = 2'd2;
         3'b111: next_state = 2'd1;
       endcase
     end
   
     assign out = &state;
```

Original line: `3'b101: next_state = 2'd3;`

Changed line: `3'b101: next_state = 2'd2;`

