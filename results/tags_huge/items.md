### Fault F01

Spec section of the module that holds the fault:
```
Submodule block335 has the following interface. All input and output ports are one bit unless otherwise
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
         3'd2: nxt = 2'd2;
         3'b011: nxt = 2'd1;
         3'b100: nxt = 2'd0;
         3'b101: nxt = 2'd3;
>>       3'b110: nxt = 2'd3;
         3'b111: nxt = 2'd1;
       endcase
     end
   
     always @(posedge clk) begin
       cur <= reset ? 2'd0 : nxt;
     end
   
```

Original line: `3'b110: nxt = 2'd2;`

Changed line: `3'b110: nxt = 2'd3;`

### Fault F02

Spec section of the module that holds the fault:
```
Submodule block64 has the following interface. All input and output ports are one bit unless otherwise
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
   
     wire nxt_x  = x ^ xr;
     wire nxt_a  = ~ar & x;
>>   wire nxt_o  = x & ~orr;
   
     always @(posedge clk) begin
       xr  <= nxt_x;
       ar  <= nxt_a;
       orr <= nxt_o;
     end
   
     assign z = ~(ar | xr | orr);
```

Original line: `wire nxt_o  = x | ~orr;`

Changed line: `wire nxt_o  = x & ~orr;`

### Fault F03

Spec section of the module that holds the fault:
```
Submodule block98 has the following interface. All input and output ports are one bit unless otherwise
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
           assign out_both[g] = in[g+1] & in[g];
         end
         if (g == 0) begin : bottom
           assign out_any[g] = 1'b0;
         end else begin : others
>>         assign out_any[g] = in[g] & in[g-1];
         end
         assign out_different[g] = up_shift[g] ^ in[g];
       end
     endgenerate
   
   endmodule
   
```

Original line: `assign out_any[g] = in[g] | in[g-1];`

Changed line: `assign out_any[g] = in[g] & in[g-1];`

### Fault F04

Spec section of the module that holds the fault:
```
Submodule block193 has the following interface. All input and output ports are one bit unless otherwise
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
     wire falling = (cur == FL) || (cur == FR);
     wire long_fall = (cnt >= 5'd20);
   
     always @* begin
       nxt = cur;
       case (cur)
         SL: nxt = !ground ? FL : dig ? DL : bump_left ? SR : SL;
         SR: nxt = !ground ? FR : dig ? DR : bump_right ? SL : SR;
>>       FL: if (!ground) nxt = long_fall ? DD : SL;
         FR: if (ground) nxt = long_fall ? DD : SR;
         DL: if (!ground) nxt = FL;
         DR: if (!ground) nxt = FR;
         default: nxt = DD;
       endcase
     end
   
     always @(posedge clk or posedge areset) begin
```

Original line: `FL: if (ground) nxt = long_fall ? DD : SL;`

Changed line: `FL: if (!ground) nxt = long_fall ? DD : SL;`

### Fault F05

Spec section of the module that holds the fault:
```
Submodule block408 has the following interface. All input and output ports are one bit unless otherwise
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
     wire long_fall = (cnt >= 5'd20);
   
     always @* begin
       nxt = cur;
       case (cur)
         SL: nxt = !ground ? FL : dig ? DL : bump_left ? SR : SL;
         SR: nxt = !ground ? FR : dig ? DR : bump_right ? SL : SR;
         FL: if (ground) nxt = long_fall ? DD : SL;
>>       FR: if (!ground) nxt = long_fall ? DD : SR;
         DL: if (!ground) nxt = FL;
         DR: if (!ground) nxt = FR;
         default: nxt = DD;
       endcase
     end
   
     always @(posedge clk or posedge areset) begin
       if (areset) cur <= SL;
```

Original line: `FR: if (ground) nxt = long_fall ? DD : SR;`

Changed line: `FR: if (!ground) nxt = long_fall ? DD : SR;`
