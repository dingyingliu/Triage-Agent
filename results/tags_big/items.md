### Fault D01

Spec section of the module that holds the fault:
```
Submodule block4 has the following interface. All input and output ports are one bit unless otherwise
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
   
     always @(*) begin
       case (code)
         8'h45:   res = 5'b1_0000;
         8'h16:   res = 5'b1_0001;
         8'h1e:   res = 5'b1_0010;
         8'h26:   res = 5'b1_0011;
         8'h25:   res = 5'b1_0100;
>>       8'h2f:   res = 5'b1_0101;
         8'h36:   res = 5'b1_0110;
         8'h3d:   res = 5'b1_0111;
         8'h3e:   res = 5'b1_1000;
         8'h46:   res = 5'b1_1001;
         default: res = 5'b0_0000;
       endcase
     end
   
```

Original line: `8'h2e:   res = 5'b1_0101;`

Changed line: `8'h2f:   res = 5'b1_0101;`

### Fault D02

Spec section of the module that holds the fault:
```
Submodule block16 has the following interface. All input and output ports are one bit unless otherwise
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
     output out
   );
   
     reg [1:0] cur = 2'd0;
     reg [1:0] nxt;
   
     always @* begin
       case ({cur, in})
>>       3'b000: nxt = 2'd1;
         3'b001: nxt = 2'd1;
         3'b010: nxt = 2'd2;
         3'b011: nxt = 2'd1;
         3'b100: nxt = 2'd0;
         3'b101: nxt = 2'd3;
         3'b110: nxt = 2'd2;
         3'b111: nxt = 2'd1;
       endcase
```

Original line: `3'b000: nxt = 2'd0;`

Changed line: `3'b000: nxt = 2'd1;`

### Fault D03

Spec section of the module that holds the fault:
```
Submodule block23 has the following interface. All input and output ports are one bit unless otherwise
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
     assign bus[3] = d;
     assign bus[4] = e;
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
   
   module block24 (
```

Original line: `if (sel < 4'd9)`

Changed line: `if (sel < 4'd10)`

### Fault D04

Spec section of the module that holds the fault:
```
Submodule block35 has the following interface. All input and output ports are one bit unless otherwise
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

### Fault D05

Spec section of the module that holds the fault:
```
Submodule block13 has the following interface. All input and output ports are one bit unless otherwise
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
   
   module block14 (
```

Original line: `8'h3e:   res = 5'b1_1000;`

Changed line: `8'h3f:   res = 5'b1_1000;`

### Fault D06

Spec section of the module that holds the fault:
```
Submodule block20 has the following interface. All input and output ports are one bit unless otherwise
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
   
   module block20 (
     input [2:0] a,
     output [15:0] q
   );
   
     wire [15:0] lut [0:7];
   
>>   assign lut[0] = 16'h1233;
     assign lut[1] = 16'haee0;
     assign lut[2] = 16'h27d4;
     assign lut[3] = 16'h5a0e;
     assign lut[4] = 16'h2066;
     assign lut[5] = 16'h64ce;
     assign lut[6] = 16'hc526;
     assign lut[7] = 16'h2f19;
   
```

Original line: `assign lut[0] = 16'h1232;`

Changed line: `assign lut[0] = 16'h1233;`

### Fault D07

Spec section of the module that holds the fault:
```
Submodule block33 has the following interface. All input and output ports are one bit unless otherwise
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
       case (mode)
         2'd0: begin
           if (!ground) nm = 2'd1;
           else if (dig) nm = 2'd2;
           else if (dir ? bump_right : bump_left) begin
             nd = ~dir;
           end
         end
>>       2'd2: begin
           if (ground) nm = 2'd0;
         end
         default: begin
           if (!ground) nm = 2'd1;
         end
       endcase
     end
   
```

Original line: `2'd1: begin`

Changed line: `2'd2: begin`

### Fault D08

Spec section of the module that holds the fault:
```
Submodule block20 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  clk
 - input  areset
 - input  bump_left
 - input  bump_right
 - output walk_left
 - output walk_right

The module should implement a simple game called Lemmings which involves
critters with fairly simple brains. So simple that we are going to model
it using a finite state machine. In the Lemmings' 2D world, Lemmings can
be in one of two states: walking left (walk_left is 1) or walking right
(walk_right is 1). It will switch directions if it hits an obstacle. In
particular, if a Lemming is bumped on the left (by receiving a 1 on
bump_left), it will walk right. If it's bumped on the right (by receiving
a 1 on bump_right), it will walk left. If it's bumped on both sides at
the same time, it will still switch directions.

The module should implement a Moore state machine with two states, two
inputs, and one output (internal to the module) that models this
behaviour. areset is positive edge triggered asynchronous resetting the
Lemming machine to walk left. Assume all sequential logic is triggered on
the positive edge of the clock.
```

Code around the changed line (faulty version, changed line marked >>):
```
     reg facing_right;
   
     wire flip = facing_right ? bump_right : bump_left;
   
     always @(posedge clk or posedge areset) begin
       if (areset)
         facing_right <= 1'b0;
       else
>>       facing_right <= bump_right ^ flip;
     end
   
     assign walk_right = facing_right;
     assign walk_left = ~facing_right;
   
   endmodule
   
   module block21 (
```

Original line: `facing_right <= facing_right ^ flip;`

Changed line: `facing_right <= bump_right ^ flip;`

### Fault D09

Spec section of the module that holds the fault:
```
Submodule block1 has the following interface. All input and output ports are one bit unless otherwise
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

### Fault D10

Spec section of the module that holds the fault:
```
Submodule block28 has the following interface. All input and output ports are one bit unless otherwise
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
   
     reg [4:0] res;
   
     assign {valid, out} = res;
   
     always @(*) begin
       case (code)
         8'h45:   res = 5'b1_0000;
>>       8'h17:   res = 5'b1_0001;
         8'h1e:   res = 5'b1_0010;
         8'h26:   res = 5'b1_0011;
         8'h25:   res = 5'b1_0100;
         8'h2e:   res = 5'b1_0101;
         8'h36:   res = 5'b1_0110;
         8'h3d:   res = 5'b1_0111;
         8'h3e:   res = 5'b1_1000;
         8'h46:   res = 5'b1_1001;
```

Original line: `8'h16:   res = 5'b1_0001;`

Changed line: `8'h17:   res = 5'b1_0001;`

### Fault D11

Spec section of the module that holds the fault:
```
Submodule block19 has the following interface. All input and output ports are one bit unless otherwise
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
         2'b10: r = 7'b0_1_1_1_0_0_1;
>>       default: r = 7'b1_1_0_0_0_1_1;
       endcase
     end
   
   endmodule
   
   module block20 (
     input [15:0] a,
     input [15:0] b,
```

Original line: `default: r = 7'b1_1_0_0_0_1_0;`

Changed line: `default: r = 7'b1_1_0_0_0_1_1;`

### Fault D13

Spec section of the module that holds the fault:
```
Submodule block20 has the following interface. All input and output ports are one bit unless otherwise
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
     output z
   );
   
     reg xr = 1'b0;
     reg ar = 1'b0;
     reg orr = 1'b0;
   
     wire nxt_x  = xr ^ x;
>>   wire nxt_a  = orr & ~ar;
     wire nxt_o  = x | ~orr;
   
     always @(posedge clk) begin
       xr  <= nxt_x;
       ar  <= nxt_a;
       orr <= nxt_o;
     end
   
```

Original line: `wire nxt_a  = x & ~ar;`

Changed line: `wire nxt_a  = orr & ~ar;`

### Fault D14

Spec section of the module that holds the fault:
```
Submodule block44 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  in  (100 bits)
 - output out (100 bits)

The module should reverse the bit ordering of the input and write to the
output.
```

Code around the changed line (faulty version, changed line marked >>):
```
   module block44 (
     input [99:0] in,
     output [99:0] out
   );
   
     genvar g;
     generate
       for (g = 0; g < 100; g = g + 1) begin : rev
>>       assign out[g] = in[98 - g];
       end
     endgenerate
   
   endmodule
   
   module block45 (
     input clk,
     input areset,
```

Original line: `assign out[g] = in[99 - g];`

Changed line: `assign out[g] = in[98 - g];`

### Fault D15

Spec section of the module that holds the fault:
```
Submodule block20 has the following interface. All input and output ports are one bit unless otherwise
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
   module block20 (
     input [2:0] a,
     output [15:0] q
   );
   
     wire [15:0] lut [0:7];
   
     assign lut[0] = 16'h1232;
>>   assign lut[1] = 16'haee1;
     assign lut[2] = 16'h27d4;
     assign lut[3] = 16'h5a0e;
     assign lut[4] = 16'h2066;
     assign lut[5] = 16'h64ce;
     assign lut[6] = 16'hc526;
     assign lut[7] = 16'h2f19;
   
     assign q = lut[a];
```

Original line: `assign lut[1] = 16'haee0;`

Changed line: `assign lut[1] = 16'haee1;`

### Fault D16

Spec section of the module that holds the fault:
```
Submodule block1 has the following interface. All input and output ports are one bit unless otherwise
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
   
   module block2 (
```

Original line: `if (reset) oh <= 4'b0001;`

Changed line: `if (reset) oh <= 4'b0000;`

### Fault D17

Spec section of the module that holds the fault:
```
Submodule block24 has the following interface. All input and output ports are one bit unless otherwise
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
     output out_assign,
     output reg out_alwaysblock
   );
   
     assign out_assign = ~(~a | ~b);
   
     always @(*) begin
       case ({a, b})
>>       2'b10: out_alwaysblock = 1'b1;
         default: out_alwaysblock = 1'b0;
       endcase
     end
   
   endmodule
   
   module block25 (
     input [3:0] in,
```

Original line: `2'b11: out_alwaysblock = 1'b1;`

Changed line: `2'b10: out_alwaysblock = 1'b1;`

### Fault D18

Spec section of the module that holds the fault:
```
Submodule block6 has the following interface. All input and output ports are one bit unless otherwise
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
           if (!ground) nm = 2'd1;
           else if (dig) nm = 2'd2;
           else if (dir ? bump_right : bump_left) begin
>>           nd = ~dig;
           end
         end
         2'd1: begin
           if (ground) nm = 2'd0;
         end
         default: begin
           if (!ground) nm = 2'd1;
         end
```

Original line: `nd = ~dir;`

Changed line: `nd = ~dig;`

### Fault D19

Spec section of the module that holds the fault:
```
Submodule block3 has the following interface. All input and output ports are one bit unless otherwise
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
   
   module block4 (
     input [2:0] in,
     output [1:0] out
   );
```

Original line: `assign sum  = axb ^ cin;`

Changed line: `assign sum  = axb ^ a;`

### Fault D20

Spec section of the module that holds the fault:
```
Submodule block43 has the following interface. All input and output ports are one bit unless otherwise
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
         8'h3e:   res = 5'b1_1000;
         8'h46:   res = 5'b1_1001;
>>       default: res = 5'b0_0001;
       endcase
     end
   
   endmodule
   
   module block44 (
     input clk,
     input load,
```

Original line: `default: res = 5'b0_0000;`

Changed line: `default: res = 5'b0_0001;`

### Fault D21

Spec section of the module that holds the fault:
```
Submodule block36 has the following interface. All input and output ports are one bit unless otherwise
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
       ((oh[0] | oh[3]) & ~start)
     };
   
     always @(posedge clk) begin
       if (reset) oh <= 4'b0001;
       else oh <= {nxt[3], nxt[2], nxt[1], nxt[0]};
     end
   
>>   assign done = oh[2];
   
   endmodule
   
   module block37 (
     input mode,
     input too_cold,
     input too_hot,
     input fan_on,
```

Original line: `assign done = oh[3];`

Changed line: `assign done = oh[2];`

### Fault D22

Spec section of the module that holds the fault:
```
Submodule block15 has the following interface. All input and output ports are one bit unless otherwise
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
           if (!ground) nm = 2'd1;
           else if (dig) nm = 2'd2;
>>         else if (dir ? bump_left : bump_right) begin
             nd = ~dir;
           end
         end
         2'd1: begin
           if (ground) nm = 2'd0;
         end
         default: begin
           if (!ground) nm = 2'd1;
```

Original line: `else if (dir ? bump_right : bump_left) begin`

Changed line: `else if (dir ? bump_left : bump_right) begin`

### Fault D23

Spec section of the module that holds the fault:
```
Submodule block25 has the following interface. All input and output ports are one bit unless otherwise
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
     wire [15:0] lut [0:7];
   
     assign lut[0] = 16'h1232;
     assign lut[1] = 16'haee0;
     assign lut[2] = 16'h27d4;
     assign lut[3] = 16'h5a0e;
     assign lut[4] = 16'h2066;
     assign lut[5] = 16'h64ce;
>>   assign lut[6] = 16'hc527;
     assign lut[7] = 16'h2f19;
   
     assign q = lut[a];
   
   endmodule
   
   module block26 (
     input x3,
```

Original line: `assign lut[6] = 16'hc526;`

Changed line: `assign lut[6] = 16'hc527;`

### Fault D24

Spec section of the module that holds the fault:
```
Submodule block9 has the following interface. All input and output ports are one bit unless otherwise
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
   
     assign {valid, out} = res;
   
     always @(*) begin
       case (code)
         8'h45:   res = 5'b1_0000;
         8'h16:   res = 5'b1_0001;
         8'h1e:   res = 5'b1_0010;
>>       8'h27:   res = 5'b1_0011;
         8'h25:   res = 5'b1_0100;
         8'h2e:   res = 5'b1_0101;
         8'h36:   res = 5'b1_0110;
         8'h3d:   res = 5'b1_0111;
         8'h3e:   res = 5'b1_1000;
         8'h46:   res = 5'b1_1001;
         default: res = 5'b0_0000;
       endcase
```

Original line: `8'h26:   res = 5'b1_0011;`

Changed line: `8'h27:   res = 5'b1_0011;`

### Fault D25

Spec section of the module that holds the fault:
```
Submodule block17 has the following interface. All input and output ports are one bit unless otherwise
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
   );
   
     wire diff = (a | b) & ~(a & b);
   
     assign out_assign = diff;
   
     always @* begin
       case ({a, b})
>>       2'b01, 2'b11: out_always_comb = 1'b1;
         default:      out_always_comb = 1'b0;
       endcase
     end
   
     always @(posedge clk) begin
       out_always_ff <= diff;
     end
   
```

Original line: `2'b01, 2'b10: out_always_comb = 1'b1;`

Changed line: `2'b01, 2'b11: out_always_comb = 1'b1;`

### Fault D26

Spec section of the module that holds the fault:
```
Submodule block4 has the following interface. All input and output ports are one bit unless otherwise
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
         8'h16:   res = 5'b1_0001;
         8'h1e:   res = 5'b1_0010;
         8'h26:   res = 5'b1_0011;
         8'h25:   res = 5'b1_0100;
         8'h2e:   res = 5'b1_0101;
         8'h36:   res = 5'b1_0110;
         8'h3d:   res = 5'b1_0111;
         8'h3e:   res = 5'b1_1000;
>>       8'h47:   res = 5'b1_1001;
         default: res = 5'b0_0000;
       endcase
     end
   
   endmodule
   
   module block5 (
     input [2:0] in,
```

Original line: `8'h46:   res = 5'b1_1001;`

Changed line: `8'h47:   res = 5'b1_1001;`

### Fault D27

Spec section of the module that holds the fault:
```
Submodule block5 has the following interface. All input and output ports are one bit unless otherwise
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
       ((oh[0] | oh[3]) & ~start)
     };
   
     always @(posedge clk) begin
       if (reset) oh <= 4'b0001;
       else oh <= {nxt[3], nxt[2], nxt[1], nxt[0]};
     end
   
>>   assign done = nxt[3];
   
   endmodule
   
   module block6 (
     input [7:0] in,
     output [7:0] out
   );
   
```

Original line: `assign done = oh[3];`

Changed line: `assign done = nxt[3];`

### Fault D28

Spec section of the module that holds the fault:
```
Submodule block43 has the following interface. All input and output ports are one bit unless otherwise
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
     wire nxt_o  = x | ~orr;
   
     always @(posedge clk) begin
       xr  <= nxt_x;
       ar  <= nxt_a;
       orr <= nxt_o;
     end
   
>>   assign z = ~(xr | ar | nxt_x);
   
   endmodule
   
   module block44 (
     input clk,
     input j,
     input k,
     output reg Q
```

Original line: `assign z = ~(xr | ar | orr);`

Changed line: `assign z = ~(xr | ar | nxt_x);`

### Fault D29

Spec section of the module that holds the fault:
```
Submodule block18 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  clk
 - input  areset
 - input  bump_left
 - input  bump_right
 - input  ground
 - output walk_left
 - output walk_right
 - output aaah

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

Implement a Moore state machine that models this behaviour. areset is
positive edge triggered asynchronous reseting the Lemming machine to walk
left. Assume all sequential logic is triggered on the positive edge of
the clock.
```

Code around the changed line (faulty version, changed line marked >>):
```
     reg fall;
   
     always @(posedge clk, posedge areset) begin
       if (areset) begin
         dir <= 1'b0;
         fall <= 1'b0;
       end else begin
         fall <= ~ground;
>>       if (bump_right && !fall) begin
           if (dir == 1'b0 && bump_left) dir <= 1'b1;
           else if (dir == 1'b1 && bump_right) dir <= 1'b0;
         end
       end
     end
   
     assign walk_left = ~fall & ~dir;
     assign walk_right = ~fall & dir;
```

Original line: `if (ground && !fall) begin`

Changed line: `if (bump_right && !fall) begin`

### Fault D30

Spec section of the module that holds the fault:
```
Submodule block23 has the following interface. All input and output ports are one bit unless otherwise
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
   );
   
     wire diff = (a | b) & ~(a & b);
   
     assign out_assign = diff;
   
     always @* begin
       case ({a, b})
>>       2'b00, 2'b10: out_always_comb = 1'b1;
         default:      out_always_comb = 1'b0;
       endcase
     end
   
     always @(posedge clk) begin
       out_always_ff <= diff;
     end
   
```

Original line: `2'b01, 2'b10: out_always_comb = 1'b1;`

Changed line: `2'b00, 2'b10: out_always_comb = 1'b1;`

### Fault D31

Spec section of the module that holds the fault:
```
Submodule block27 has the following interface. All input and output ports are one bit unless otherwise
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
         mode <= 2'd0;
       end else begin
         dir <= nd;
         mode <= nm;
       end
     end
   
     assign walk_left = (mode == 2'd0) & ~dir;
>>   assign walk_right = (mode == 2'd1) & dir;
     assign aaah = (mode == 2'd1);
     assign digging = (mode == 2'd2);
   
   endmodule
   
   module block28 (
     input a,
     input b,
```

Original line: `assign walk_right = (mode == 2'd0) & dir;`

Changed line: `assign walk_right = (mode == 2'd1) & dir;`

### Fault D32

Spec section of the module that holds the fault:
```
Submodule block10 has the following interface. All input and output ports are one bit unless otherwise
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
   );
   
     reg [6:0] r;
     assign {out_and, out_or, out_xor, out_nand, out_nor, out_xnor, out_anotb} = r;
   
     always @* begin
       case ({a, b})
         2'b00: r = 7'b0_0_0_1_1_1_0;
>>       2'b10: r = 7'b0_1_1_1_0_0_1;
         default: r = 7'b1_1_0_0_0_1_0;
       endcase
     end
   
   endmodule
   
   module block11 (
     input [99:0] in,
```

Original line: `2'b01: r = 7'b0_1_1_1_0_0_0;`

Changed line: `(line deleted)`

### Fault D33

Spec section of the module that holds the fault:
```
Submodule block6 has the following interface. All input and output ports are one bit unless otherwise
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
>>   wire nxt_o  = x & ~orr;
   
     always @(posedge clk) begin
       xr  <= nxt_x;
       ar  <= nxt_a;
       orr <= nxt_o;
     end
   
     assign z = ~(xr | ar | orr);
```

Original line: `wire nxt_o  = x | ~orr;`

Changed line: `wire nxt_o  = x & ~orr;`

### Fault D34

Spec section of the module that holds the fault:
```
Submodule block17 has the following interface. All input and output ports are one bit unless otherwise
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
   
   module block18 (
     input a,
     input b,
```

Original line: `2'b10: r = 7'b0_1_1_1_0_0_1;`

Changed line: `(line deleted)`

### Fault D35

Spec section of the module that holds the fault:
```
Submodule block12 has the following interface. All input and output ports are one bit unless otherwise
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
     input k,
     output reg Q
   );
   
     always @(posedge clk) begin
       case ({j, k})
         2'b00: Q <= Q;
         2'b01: Q <= 1'b0;
>>       2'b10: Q <= 1'b0;
         2'b11: Q <= ~Q;
       endcase
     end
   
   endmodule
   
   module block13 (
     input clk,
```

Original line: `2'b10: Q <= 1'b1;`

Changed line: `2'b10: Q <= 1'b0;`

### Fault D36

Spec section of the module that holds the fault:
```
Submodule block7 has the following interface. All input and output ports are one bit unless otherwise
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
   module block7 (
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
   
   module block8 (
     input clk,
     input areset,
```

Original line: `wire [7:0] lo_ab = (b < a) ? b : a;`

Changed line: `wire [7:0] lo_ab = (c < a) ? b : a;`

### Fault D37

Spec section of the module that holds the fault:
```
Submodule block15 has the following interface. All input and output ports are one bit unless otherwise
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

### Fault D38

Spec section of the module that holds the fault:
```
Submodule block26 has the following interface. All input and output ports are one bit unless otherwise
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
           h_r = 1'b0;
           a_r = too_hot;
         end
       endcase
     end
   
     assign heater = h_r;
     assign aircon = a_r;
>>   assign fan = mode | a_r | fan_on;
   
   endmodule
   
   module block27 (
     input clk,
     input [7:0] d,
     input areset,
     output [7:0] q
```

Original line: `assign fan = h_r | a_r | fan_on;`

Changed line: `assign fan = mode | a_r | fan_on;`

### Fault D39

Spec section of the module that holds the fault:
```
Submodule block3 has the following interface. All input and output ports are one bit unless otherwise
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
     input j,
     input k,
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
   
   module block4 (
```

Original line: `2'b01: Q <= 1'b0;`

Changed line: `2'b01: Q <= 1'b1;`

### Fault D40

Spec section of the module that holds the fault:
```
Submodule block36 has the following interface. All input and output ports are one bit unless otherwise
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
   
   module block37 (
```

Original line: `2'b00: r = 7'b0_0_0_1_1_1_0;`

Changed line: `(line deleted)`

### Fault D41

Spec section of the module that holds the fault:
```
Submodule block42 has the following interface. All input and output ports are one bit unless otherwise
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

### Fault D42

Spec section of the module that holds the fault:
```
Submodule block16 has the following interface. All input and output ports are one bit unless otherwise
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
         end
         default: begin
           h_r = 1'b0;
           a_r = too_hot;
         end
       endcase
     end
   
>>   assign heater = fan_on;
     assign aircon = a_r;
     assign fan = h_r | a_r | fan_on;
   
   endmodule
   
   module block17 (
     input clk,
     input areset,
```

Original line: `assign heater = h_r;`

Changed line: `assign heater = fan_on;`

### Fault D43

Spec section of the module that holds the fault:
```
Submodule block2 has the following interface. All input and output ports are one bit unless otherwise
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
     output [15:0] q
   );
   
     wire [15:0] lut [0:7];
   
     assign lut[0] = 16'h1232;
     assign lut[1] = 16'haee0;
     assign lut[2] = 16'h27d4;
>>   assign lut[3] = 16'h5a0f;
     assign lut[4] = 16'h2066;
     assign lut[5] = 16'h64ce;
     assign lut[6] = 16'hc526;
     assign lut[7] = 16'h2f19;
   
     assign q = lut[a];
   
   endmodule
```

Original line: `assign lut[3] = 16'h5a0e;`

Changed line: `assign lut[3] = 16'h5a0f;`

### Fault D44

Spec section of the module that holds the fault:
```
Submodule block24 has the following interface. All input and output ports are one bit unless otherwise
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
     logic nd;
     logic [1:0] nm;
   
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
           if (ground) nm = 2'd0;
         end
```

Original line: `if (!ground) nm = 2'd1;`

Changed line: `if (!ground) nm = 2'd2;`

### Fault D45

Spec section of the module that holds the fault:
```
Submodule block32 has the following interface. All input and output ports are one bit unless otherwise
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
     input x,
     output z
   );
   
     reg xr = 1'b0;
     reg ar = 1'b0;
     reg orr = 1'b0;
   
>>   wire nxt_x  = ar ^ x;
     wire nxt_a  = x & ~ar;
     wire nxt_o  = ~orr | x;
   
     always @(posedge clk) begin
       xr  <= nxt_x;
       ar  <= nxt_a;
       orr <= nxt_o;
     end
```

Original line: `wire nxt_x  = xr ^ x;`

Changed line: `wire nxt_x  = ar ^ x;`

### Fault D46

Spec section of the module that holds the fault:
```
Submodule block16 has the following interface. All input and output ports are one bit unless otherwise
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
>>   wire [7:0] lo_cd = (d < lo_ab) ? d : c;
     assign min = (lo_cd < lo_ab) ? lo_cd : lo_ab;
   
   endmodule
   
   module block17 (
     input mode,
     input too_cold,
     input too_hot,
```

Original line: `wire [7:0] lo_cd = (d < c) ? d : c;`

Changed line: `wire [7:0] lo_cd = (d < lo_ab) ? d : c;`

### Fault D47

Spec section of the module that holds the fault:
```
Submodule block9 has the following interface. All input and output ports are one bit unless otherwise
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
     wire nxt_o  = x | ~orr;
   
     always @(posedge clk) begin
       xr  <= nxt_x;
       ar  <= nxt_a;
       orr <= nxt_o;
     end
   
>>   assign z = ~(xr | nxt_o | orr);
   
   endmodule
   
   module block10 (
     input clk,
     input [7:0] in,
     input reset,
     output done
```

Original line: `assign z = ~(xr | ar | orr);`

Changed line: `assign z = ~(xr | nxt_o | orr);`

### Fault D48

Spec section of the module that holds the fault:
```
Submodule block1 has the following interface. All input and output ports are one bit unless otherwise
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
>>   wire nxt_o  = nxt_a | ~orr;
   
     always @(posedge clk) begin
       xr  <= nxt_x;
       ar  <= nxt_a;
       orr <= nxt_o;
     end
   
     assign z = ~(xr | ar | orr);
```

Original line: `wire nxt_o  = x | ~orr;`

Changed line: `wire nxt_o  = nxt_a | ~orr;`

### Fault D49

Spec section of the module that holds the fault:
```
Submodule block22 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  clk
 - input  areset
 - input  bump_left
 - input  bump_right
 - input  ground
 - output walk_left
 - output walk_right
 - output aaah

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

Implement a Moore state machine that models this behaviour. areset is
positive edge triggered asynchronous reseting the Lemming machine to walk
left. Assume all sequential logic is triggered on the positive edge of
the clock.
```

Code around the changed line (faulty version, changed line marked >>):
```
     reg dir;
     reg fall;
   
     always @(posedge clk, posedge areset) begin
       if (areset) begin
         dir <= 1'b0;
         fall <= 1'b0;
       end else begin
>>       fall <= ~dir;
         if (ground && !fall) begin
           if (dir == 1'b0 && bump_left) dir <= 1'b1;
           else if (dir == 1'b1 && bump_right) dir <= 1'b0;
         end
       end
     end
   
     assign walk_left = ~fall & ~dir;
```

Original line: `fall <= ~ground;`

Changed line: `fall <= ~dir;`

### Fault D50

Spec section of the module that holds the fault:
```
Submodule block8 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  a
 - input  b
 - input  c
 - input  d
 - output out

The module should implement the circuit described by the Karnaugh map
below.

              ab
   cd   00  01  11  10
   00 | 1 | 1 | 0 | 1 |
   01 | 1 | 0 | 0 | 1 |
   11 | 0 | 1 | 1 | 1 |
   10 | 1 | 1 | 0 | 0 |
```

Code around the changed line (faulty version, changed line marked >>):
```
         4'b1100: r = 1'b0;
         4'b1101: r = 1'b0;
         4'b1110: r = 1'b0;
         4'b1111: r = 1'b1;
         default: r = 1'b0;
       endcase
     end
   
>>   assign out = (~r & ~b) | (~d & ~a) | (a & c & d) | (b & c & d);
   
   endmodule
   
   module block9 (
     input clk,
     input in,
     input reset,
     output out
```

Original line: `assign out = (~c & ~b) | (~d & ~a) | (a & c & d) | (b & c & d);`

Changed line: `assign out = (~r & ~b) | (~d & ~a) | (a & c & d) | (b & c & d);`

### Fault D51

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
     input a,
     input b,
     input c,
     input d,
```

Original line: `assign min = (lo_cd < lo_ab) ? lo_cd : lo_ab;`

Changed line: `assign min = (lo_cd < lo_ab) ? c : lo_ab;`

### Fault D52

Spec section of the module that holds the fault:
```
Submodule block6 has the following interface. All input and output ports are one bit unless otherwise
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
>>   wire [7:0] lo_cd = (d < c) ? lo_ab : c;
     assign min = (lo_cd < lo_ab) ? lo_cd : lo_ab;
   
   endmodule
   
   module block7 (
     input [15:0] a,
     input [15:0] b,
     input [15:0] c,
```

Original line: `wire [7:0] lo_cd = (d < c) ? d : c;`

Changed line: `wire [7:0] lo_cd = (d < c) ? lo_ab : c;`

### Fault D53

Spec section of the module that holds the fault:
```
Submodule block13 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  a (8 bits)
 - input  b (8 bits)
 - output s (8 bits)
 - output overflow

Assume that you have two 8-bit 2's complement numbers, a[7:0] and b[7:0].
The module should add these numbers to produce s[7:0]. Also compute
whether a (signed) overflow has occurred.
```

Code around the changed line (faulty version, changed line marked >>):
```
     input [7:0] b,
     output [7:0] s,
     output overflow
   );
   
     wire [7:0] total;
     wire carry_unused;
     assign {carry_unused, total} = {1'b0, a} + {1'b0, b};
>>   assign s = a;
     assign overflow = (a[7] & b[7] & ~total[7]) | (~a[7] & ~b[7] & total[7]);
   
   endmodule
   
   module block14 (
     input clk,
     input reset,
     output reg [3:0] q
```

Original line: `assign s = total;`

Changed line: `assign s = a;`

### Fault D55

Spec section of the module that holds the fault:
```
Submodule block9 has the following interface. All input and output ports are one bit unless otherwise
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
         2'b01, 2'b10: out_always_comb = 1'b1;
         default:      out_always_comb = 1'b0;
       endcase
     end
   
     always @(posedge clk) begin
>>     out_always_ff <= b;
     end
   
   endmodule
   
   module block10 (
     input in,
     input [1:0] state,
     output reg [1:0] next_state,
```

Original line: `out_always_ff <= diff;`

Changed line: `out_always_ff <= b;`

### Fault D56

Spec section of the module that holds the fault:
```
Submodule block17 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  clk
 - input  areset
 - input  bump_left
 - input  bump_right
 - input  ground
 - output walk_left
 - output walk_right
 - output aaah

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

Implement a Moore state machine that models this behaviour. areset is
positive edge triggered asynchronous reseting the Lemming machine to walk
left. Assume all sequential logic is triggered on the positive edge of
the clock.
```

Code around the changed line (faulty version, changed line marked >>):
```
     reg fall;
   
     always @(posedge clk, posedge areset) begin
       if (areset) begin
         dir <= 1'b0;
         fall <= 1'b0;
       end else begin
         fall <= ~ground;
>>       if (ground && !dir) begin
           if (dir == 1'b0 && bump_left) dir <= 1'b1;
           else if (dir == 1'b1 && bump_right) dir <= 1'b0;
         end
       end
     end
   
     assign walk_left = ~fall & ~dir;
     assign walk_right = ~fall & dir;
```

Original line: `if (ground && !fall) begin`

Changed line: `if (ground && !dir) begin`

