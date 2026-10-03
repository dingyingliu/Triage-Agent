### Fault D46

Spec section of the module that holds the fault:
```
Submodule block1 has the following interface. All input and output ports are one bit unless otherwise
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
   
   module block2 (
     input [3:0] x,
     output logic f
```

Original line: `default: res = 5'b0_0000;`

Changed line: `default: res = 5'b0_0001;`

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
     input areset,
     output out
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
   
     always @(posedge clk or posedge areset) begin
```

Original line: `{cur, in} == 3'b001 ? 2'd1 :`

Changed line: `{cur, in} == 3'b001 ? 2'd2 :`

### Fault D48

Spec section of the module that holds the fault:
```
Submodule block5 has the following interface. All input and output ports are one bit unless otherwise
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

### Fault D49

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
   
     wire [15:0] lut [0:7];
   
     assign lut[0] = 16'h1232;
     assign lut[1] = 16'haee0;
     assign lut[2] = 16'h27d4;
     assign lut[3] = 16'h5a0e;
     assign lut[4] = 16'h2066;
>>   assign lut[5] = 16'h64cf;
     assign lut[6] = 16'hc526;
     assign lut[7] = 16'h2f19;
   
     assign q = lut[a];
   
   endmodule
   
   module block11 (
```

Original line: `assign lut[5] = 16'h64ce;`

Changed line: `assign lut[5] = 16'h64cf;`

### Fault D51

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
         3'b101: nxt = 2'd3;
>>       3'b110: nxt = 2'd3;
         3'b111: nxt = 2'd1;
       endcase
     end
   
     always @(posedge clk) begin
       cur <= reset ? 2'b00 : nxt;
     end
   
```

Original line: `3'b110: nxt = 2'd2;`

Changed line: `3'b110: nxt = 2'd3;`

### Fault D52

Spec section of the module that holds the fault:
```
Submodule block7 has the following interface. All input and output ports are one bit unless otherwise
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
           else if (dir ? bump_right : bump_left) begin
             nd = ~dir;
           end
         end
         2'd1: begin
           if (ground) nm = 2'd0;
         end
         default: begin
>>         if (!ground) nm = 2'd2;
         end
       endcase
     end
   
     always @(posedge clk or posedge areset) begin
       if (areset) begin
         dir <= 1'b0;
         mode <= 2'd0;
```

Original line: `if (!ground) nm = 2'd1;`

Changed line: `if (!ground) nm = 2'd2;`

### Fault D53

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
     reg [4:0] res;
   
     assign {valid, out} = res;
   
     always @(*) begin
       case (code)
         8'h45:   res = 5'b1_0000;
         8'h16:   res = 5'b1_0001;
>>       8'h1f:   res = 5'b1_0010;
         8'h26:   res = 5'b1_0011;
         8'h25:   res = 5'b1_0100;
         8'h2e:   res = 5'b1_0101;
         8'h36:   res = 5'b1_0110;
         8'h3d:   res = 5'b1_0111;
         8'h3e:   res = 5'b1_1000;
         8'h46:   res = 5'b1_1001;
         default: res = 5'd0;
```

Original line: `8'h1e:   res = 5'b1_0010;`

Changed line: `8'h1f:   res = 5'b1_0010;`

### Fault D54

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
     reg [1:0] cur;
     wire [1:0] nxt;
   
     assign nxt = {cur, in} == 3'b000 ? 2'd0 :
                  {cur, in} == 3'b001 ? 2'd1 :
                  {cur, in} == 3'b010 ? 2'd2 :
                  {cur, in} == 3'b011 ? 2'd1 :
                  {cur, in} == 3'b100 ? 2'd0 :
>>                {cur, in} == 3'b101 ? 2'd2 :
                  {cur, in} == 3'b110 ? 2'd2 :
                                        2'd1;
   
     always @(posedge clk or posedge areset) begin
       if (areset)
         cur <= 2'd0;
       else
         cur <= nxt;
```

Original line: `{cur, in} == 3'b101 ? 2'd3 :`

Changed line: `{cur, in} == 3'b101 ? 2'd2 :`

### Fault D55

Spec section of the module that holds the fault:
```
Submodule block5 has the following interface. All input and output ports are one bit unless otherwise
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
   
   module block6 (
```

Original line: `2'b01: Q <= 1'b0;`

Changed line: `2'b01: Q <= 1'b1;`

### Fault D56

Spec section of the module that holds the fault:
```
Submodule block9 has the following interface. All input and output ports are one bit unless otherwise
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
         dir <= 1'b0;
         mode <= 2'd0;
       end else begin
         dir <= nd;
         mode <= nm;
       end
     end
   
>>   assign walk_left = (mode == 2'd1) & ~dir;
     assign walk_right = (mode == 2'd0) & dir;
     assign aaah = (mode == 2'd1);
     assign digging = (mode == 2'd2);
   
   endmodule
   
   module block10 (
     input clk,
```

Original line: `assign walk_left = (mode == 2'd0) & ~dir;`

Changed line: `assign walk_left = (mode == 2'd1) & ~dir;`

### Fault D57

Spec section of the module that holds the fault:
```
Submodule block4 has the following interface. All input and output ports are one bit unless otherwise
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
   
     assign nxt = {cur, in} == 3'b000 ? 2'd0 :
                  {cur, in} == 3'b001 ? 2'd1 :
                  {cur, in} == 3'b010 ? 2'd2 :
>>                {cur, in} == 3'b011 ? 2'd2 :
                  {cur, in} == 3'b100 ? 2'd0 :
                  {cur, in} == 3'b101 ? 2'd3 :
                  {cur, in} == 3'b110 ? 2'd2 :
                                        2'd1;
   
     always @(posedge clk or posedge areset) begin
       if (areset)
         cur <= 2'd0;
```

Original line: `{cur, in} == 3'b011 ? 2'd1 :`

Changed line: `{cur, in} == 3'b011 ? 2'd2 :`

### Fault D58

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
     input [7:0] b,
     input [7:0] c,
     input [7:0] d,
     output [7:0] min
   );
   
     wire [7:0] lo_ab = (a > b) ? b : a;
     wire [7:0] lo_cd = (d < c) ? d : c;
>>   assign min = (lo_cd < c) ? lo_cd : lo_ab;
   
   endmodule
   
   module TopModule (
     input clk,
     input reset,
     input block1_predict_valid,
     input block1_predict_taken,
```

Original line: `assign min = (lo_cd < lo_ab) ? lo_cd : lo_ab;`

Changed line: `assign min = (lo_cd < c) ? lo_cd : lo_ab;`

### Fault D59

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
     always @* begin
       case ({state, in})
         3'b000: next_state = 2'd0;
         3'b001: next_state = 2'd1;
         3'b010: next_state = 2'd2;
         3'b011: next_state = 2'd1;
         3'b100: next_state = 2'd0;
         3'b101: next_state = 2'd3;
>>       3'b110: next_state = 2'd3;
         3'b111: next_state = 2'd1;
       endcase
     end
   
     assign out = &state;
   
   endmodule
   
```

Original line: `3'b110: next_state = 2'd2;`

Changed line: `3'b110: next_state = 2'd3;`

### Fault D63

Spec section of the module that holds the fault:
```
Submodule block1 has the following interface. All input and output ports are one bit unless otherwise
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
         2'd0: begin
           if (!ground) nm = 2'd1;
           else if (dig) nm = 2'd2;
           else if (dir ? bump_right : bump_left) begin
             nd = ~dir;
           end
         end
         2'd1: begin
>>         if (ground) nm = 2'd1;
         end
         default: begin
           if (!ground) nm = 2'd1;
         end
       endcase
     end
   
     always @(posedge clk or posedge areset) begin
```

Original line: `if (ground) nm = 2'd0;`

Changed line: `if (ground) nm = 2'd1;`

### Fault D64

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
>>       assign out[g] = in[98 - g];
       end
     endgenerate
   
   endmodule
   
   module block4 (
     input [2:0] sel,
     input [3:0] data0,
```

Original line: `assign out[g] = in[99 - g];`

Changed line: `assign out[g] = in[98 - g];`

### Fault D65

Spec section of the module that holds the fault:
```
Submodule block7 has the following interface. All input and output ports are one bit unless otherwise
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
     output out
   );
   
     parameter A=0, B=1, C=2, D=3;
   
     always @* begin
       case ({state, in})
         3'b000: next_state = 2'd0;
>>       3'b001: next_state = 2'd2;
         3'b010: next_state = 2'd2;
         3'b011: next_state = 2'd1;
         3'b100: next_state = 2'd0;
         3'b101: next_state = 2'd3;
         3'b110: next_state = 2'd2;
         3'b111: next_state = 2'd1;
       endcase
     end
```

Original line: `3'b001: next_state = 2'd1;`

Changed line: `3'b001: next_state = 2'd2;`

### Fault D66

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
   
     assign nxt = {cur, in} == 3'b000 ? 2'd0 :
                  {cur, in} == 3'b001 ? 2'd1 :
                  {cur, in} == 3'b010 ? 2'd2 :
                  {cur, in} == 3'b011 ? 2'd1 :
                  {cur, in} == 3'b100 ? 2'd0 :
                  {cur, in} == 3'b101 ? 2'd3 :
                  {cur, in} == 3'b110 ? 2'd2 :
>>                                      2'd2;
   
     always @(posedge clk or posedge areset) begin
       if (areset)
         cur <= 2'd0;
       else
         cur <= nxt;
     end
   
```

Original line: `2'd1;`

Changed line: `2'd2;`

### Fault D68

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

### Fault D69

Spec section of the module that holds the fault:
```
Submodule block11 has the following interface. All input and output ports are one bit unless otherwise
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
         8'h2e:   res = 5'b1_0101;
>>       8'h37:   res = 5'b1_0110;
         8'h3d:   res = 5'b1_0111;
         8'h3e:   res = 5'b1_1000;
         8'h46:   res = 5'b1_1001;
         default: res = 5'b0_0000;
       endcase
     end
   
   endmodule
```

Original line: `8'h36:   res = 5'b1_0110;`

Changed line: `8'h37:   res = 5'b1_0110;`

### Fault D71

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
       if (reset) oh <= 4'h1;
       else oh <= {nxt[3], nxt[2], nxt[1], nxt[0]};
     end
   
>>   assign done = nxt[3];
   
   endmodule
   
   module block6 (
     input clk,
     input areset,
     input bump_left,
     input bump_right,
```

Original line: `assign done = oh[3];`

Changed line: `assign done = nxt[3];`

### Fault D72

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

### Fault D73

Spec section of the module that holds the fault:
```
Submodule block6 has the following interface. All input and output ports are one bit unless otherwise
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

### Fault D75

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
   );
   
     reg [1:0] cur = 2'd0;
     reg [1:0] nxt;
   
     always @* begin
       case ({cur, in})
         3'b000: nxt = 2'd0;
>>       3'b001: nxt = 2'd2;
         3'b010: nxt = 2'd2;
         3'b011: nxt = 2'd1;
         3'b100: nxt = 2'd0;
         3'b101: nxt = 2'd3;
         3'd6: nxt = 2'd2;
         3'b111: nxt = 2'd1;
       endcase
     end
```

Original line: `3'b001: nxt = 2'd1;`

Changed line: `3'b001: nxt = 2'd2;`

### Fault D78

Spec section of the module that holds the fault:
```
Submodule block3 has the following interface. All input and output ports are one bit unless otherwise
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
         if (g == 99) begin : top
           assign out_both[g] = 1'b0;
         end else begin : rest
           assign out_both[g] = in[g] & in[g+1];
         end
         if (g == 0) begin : bottom
           assign out_any[g] = 1'b0;
         end else begin : others
>>         assign out_any[g] = in[g] | up_shift[g-1];
         end
         assign out_different[g] = in[g] ^ up_shift[g];
       end
     endgenerate
   
   endmodule
   
   module block4 (
```

Original line: `assign out_any[g] = in[g] | in[g-1];`

Changed line: `assign out_any[g] = in[g] | up_shift[g-1];`

### Fault D79

Spec section of the module that holds the fault:
```
Submodule block3 has the following interface. All input and output ports are one bit unless otherwise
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

### Fault D80

Spec section of the module that holds the fault:
```
Submodule block2 has the following interface. All input and output ports are one bit unless otherwise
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
       for (idx = 0; idx < 100; idx = idx + 1)
         acc = acc + {6'd0, in[idx]};
     end
   
     assign ones_count = acc;
   
     assign out_and = (ones_count == 7'd100);
     assign out_or  = (ones_count != 7'd0);
>>   assign out_xor = ones_count[1];
   
   endmodule
   
   module block3 (
     input clk,
     input in,
     input areset,
     output out
```

Original line: `assign out_xor = ones_count[0];`

Changed line: `assign out_xor = ones_count[1];`

### Fault D81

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
   
   module block2 (
     input [31:0] in,
     output [31:0] out
```

Original line: `assign heater = h_r;`

Changed line: `assign heater = fan_on;`

### Fault D82

Spec section of the module that holds the fault:
```
Submodule block10 has the following interface. All input and output ports are one bit unless otherwise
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
     wire nxt_o  = ~orr | x;
   
     always @(posedge clk) begin
       xr  <= nxt_x;
       ar  <= nxt_a;
       orr <= nxt_o;
     end
   
>>   assign z = ~(xr | ar | nxt_x);
   
   endmodule
   
   module TopModule (
     input clk,
     input reset,
     input [7:0] block1_in,
     input block2_in_hi,
```

Original line: `assign z = ~(xr | ar | orr);`

Changed line: `assign z = ~(xr | ar | nxt_x);`

### Fault D83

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

### Fault D84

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
         8'h16:   res = 5'b1_0001;
         8'h1e:   res = 5'b1_0010;
         8'h26:   res = 5'b1_0011;
         8'h25:   res = 5'b1_0100;
         8'h2e:   res = 5'b1_0101;
         8'h36:   res = 5'b1_0110;
         8'h3d:   res = 5'b1_0111;
         8'h3e:   res = 5'b1_1000;
>>       8'h46:   res = 5'b1_1000;
         default: res = 5'b0_0000;
       endcase
     end
   
   endmodule
   
   module block8 (
     input a,
```

Original line: `8'h46:   res = 5'b1_1001;`

Changed line: `8'h46:   res = 5'b1_1000;`

### Fault D85

Spec section of the module that holds the fault:
```
Submodule block6 has the following interface. All input and output ports are one bit unless otherwise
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
     assign overflow = (a[7] & b[7] & ~total[7]) | (~b[7] & ~a[7] & total[7]);
   
   endmodule
   
   module TopModule (
     input clk,
     input reset,
     input [7:0] block1_d,
```

Original line: `assign s = total;`

Changed line: `assign s = a;`

### Fault D88

Spec section of the module that holds the fault:
```
Submodule block7 has the following interface. All input and output ports are one bit unless otherwise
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
   
   module block8 (
     input clk,
```

Original line: `assign lut[6] = 16'hc526;`

Changed line: `assign lut[6] = 16'hc527;`

### Fault D89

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
   );
   
     reg [4:0] res;
   
     assign {valid, out} = res;
   
     always @(*) begin
       case (code)
>>       8'h45:   res = 5'b1_0001;
         8'h16:   res = 5'b1_0001;
         8'h1e:   res = 5'b1_0010;
         8'h26:   res = 5'b1_0011;
         8'h25:   res = 5'b1_0100;
         8'h2e:   res = 5'b1_0101;
         8'h36:   res = 5'b1_0110;
         8'h3d:   res = 5'b1_0111;
         8'h3e:   res = 5'b1_1000;
```

Original line: `8'h45:   res = 5'b1_0000;`

Changed line: `8'h45:   res = 5'b1_0001;`

### Fault D90

Spec section of the module that holds the fault:
```
Submodule block11 has the following interface. All input and output ports are one bit unless otherwise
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
     output out
   );
   
     reg [1:0] cur;
     wire [1:0] nxt;
   
     assign nxt = {cur, in} == 3'b000 ? 2'd0 :
                  {cur, in} == 3'b001 ? 2'd1 :
>>                {cur, in} == 3'b010 ? 2'd3 :
                  {cur, in} == 3'b011 ? 2'd1 :
                  {cur, in} == 3'b100 ? 2'd0 :
                  {cur, in} == 3'b101 ? 2'd3 :
                  {cur, in} == 3'b110 ? 2'd2 :
                                        2'd1;
   
     always @(posedge clk or posedge areset) begin
       if (areset)
```

Original line: `{cur, in} == 3'b010 ? 2'd2 :`

Changed line: `{cur, in} == 3'b010 ? 2'd3 :`

### Fault D91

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
           h_r = 1'b0;
           a_r = too_hot;
         end
       endcase
     end
   
     assign heater = h_r;
     assign aircon = a_r;
>>   assign fan = mode | a_r | fan_on;
   
   endmodule
   
   module block2 (
     input [254:0] in,
     output [7:0] out
   );
   
```

Original line: `assign fan = h_r | a_r | fan_on;`

Changed line: `assign fan = mode | a_r | fan_on;`

### Fault D92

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
         3'd7: nxt = 2'd1;
       endcase
```

Original line: `3'b000: nxt = 2'd0;`

Changed line: `3'b000: nxt = 2'd1;`

