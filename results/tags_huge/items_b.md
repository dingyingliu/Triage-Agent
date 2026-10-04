### Fault F01

Spec section of the module that holds the fault:
```
Submodule block70 has the following interface. All input and output ports are one bit unless otherwise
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
     output out
   );
   
     logic y;
   
     always_comb begin
       case ({a, b, c, d})
         4'b0000: y = 1'b1;
>>       4'b0101: y = 1'b1;
         4'b1000: y = 1'b1;
         4'b0001: y = 1'b1;
         4'b1001: y = 1'b1;
         4'b0111: y = 1'b1;
         4'b1111: y = 1'b1;
         4'b1011: y = 1'b1;
         4'b0010: y = 1'b1;
         4'b0110: y = 1'b1;
```

Original line: `4'b0100: y = 1'b1;`

Changed line: `4'b0101: y = 1'b1;`

### Fault F02

Spec section of the module that holds the fault:
```
Submodule block70 has the following interface. All input and output ports are one bit unless otherwise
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
     always_comb begin
       case ({a, b, c, d})
         4'b0000: y = 1'b1;
         4'b0100: y = 1'b1;
         4'b1000: y = 1'b1;
         4'b0001: y = 1'b1;
         4'b1001: y = 1'b1;
         4'b0111: y = 1'b1;
>>       4'b1110: y = 1'b1;
         4'b1011: y = 1'b1;
         4'b0010: y = 1'b1;
         4'b0110: y = 1'b1;
         default: y = 1'b0;
       endcase
     end
   
     assign out = y;
```

Original line: `4'b1111: y = 1'b1;`

Changed line: `4'b1110: y = 1'b1;`

### Fault F03

Spec section of the module that holds the fault:
```
Submodule block115 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  in  (4 bits)
 - output pos (2 bits)

The module should implement a priority encoder. A priority encoder is a
combinational circuit that, when given an input bit vector, outputs the
position of the first 1 bit in the vector. For example, a 8-bit priority
encoder given the input 8'b10010000 would output 3'd4, because bit[4] is
first bit that is high. Build a 4-bit priority encoder. For this problem,
if none of the input bits are high (i.e., input is zero), output zero.
Note that a 4-bit number has 16 possible combinations.
```

Code around the changed line (faulty version, changed line marked >>):
```
   module block115 (
     input  [3:0] in,
     output reg [1:0] pos
   );
   
     always @(*) begin
       if (in[0])
>>       pos = 2'd1;
       else if (in[1])
         pos = 2'd1;
       else if (in[2])
         pos = 2'd2;
       else if (in[3])
         pos = 2'd3;
       else
         pos = 2'd0;
```

Original line: `pos = 2'd0;`

Changed line: `pos = 2'd1;`

### Fault F04

Spec section of the module that holds the fault:
```
Submodule block115 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  in  (4 bits)
 - output pos (2 bits)

The module should implement a priority encoder. A priority encoder is a
combinational circuit that, when given an input bit vector, outputs the
position of the first 1 bit in the vector. For example, a 8-bit priority
encoder given the input 8'b10010000 would output 3'd4, because bit[4] is
first bit that is high. Build a 4-bit priority encoder. For this problem,
if none of the input bits are high (i.e., input is zero), output zero.
Note that a 4-bit number has 16 possible combinations.
```

Code around the changed line (faulty version, changed line marked >>):
```
     input  [3:0] in,
     output reg [1:0] pos
   );
   
     always @(*) begin
       if (in[0])
         pos = 2'd0;
       else if (in[1])
>>       pos = 2'd2;
       else if (in[2])
         pos = 2'd2;
       else if (in[3])
         pos = 2'd3;
       else
         pos = 2'd0;
     end
   
```

Original line: `pos = 2'd1;`

Changed line: `pos = 2'd2;`

### Fault F05

Spec section of the module that holds the fault:
```
Submodule block115 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  in  (4 bits)
 - output pos (2 bits)

The module should implement a priority encoder. A priority encoder is a
combinational circuit that, when given an input bit vector, outputs the
position of the first 1 bit in the vector. For example, a 8-bit priority
encoder given the input 8'b10010000 would output 3'd4, because bit[4] is
first bit that is high. Build a 4-bit priority encoder. For this problem,
if none of the input bits are high (i.e., input is zero), output zero.
Note that a 4-bit number has 16 possible combinations.
```

Code around the changed line (faulty version, changed line marked >>):
```
   );
   
     always @(*) begin
       if (in[0])
         pos = 2'd0;
       else if (in[1])
         pos = 2'd1;
       else if (in[2])
>>       pos = 2'd3;
       else if (in[3])
         pos = 2'd3;
       else
         pos = 2'd0;
     end
   
   endmodule
   
```

Original line: `pos = 2'd2;`

Changed line: `pos = 2'd3;`

### Fault F06

Spec section of the module that holds the fault:
```
Submodule block115 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  in  (4 bits)
 - output pos (2 bits)

The module should implement a priority encoder. A priority encoder is a
combinational circuit that, when given an input bit vector, outputs the
position of the first 1 bit in the vector. For example, a 8-bit priority
encoder given the input 8'b10010000 would output 3'd4, because bit[4] is
first bit that is high. Build a 4-bit priority encoder. For this problem,
if none of the input bits are high (i.e., input is zero), output zero.
Note that a 4-bit number has 16 possible combinations.
```

Code around the changed line (faulty version, changed line marked >>):
```
     always @(*) begin
       if (in[0])
         pos = 2'd0;
       else if (in[1])
         pos = 2'd1;
       else if (in[2])
         pos = 2'd2;
       else if (in[3])
>>       pos = 2'd2;
       else
         pos = 2'd0;
     end
   
   endmodule
   
```

Original line: `pos = 2'd3;`

Changed line: `pos = 2'd2;`

### Fault F07

Spec section of the module that holds the fault:
```
Submodule block115 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  in  (4 bits)
 - output pos (2 bits)

The module should implement a priority encoder. A priority encoder is a
combinational circuit that, when given an input bit vector, outputs the
position of the first 1 bit in the vector. For example, a 8-bit priority
encoder given the input 8'b10010000 would output 3'd4, because bit[4] is
first bit that is high. Build a 4-bit priority encoder. For this problem,
if none of the input bits are high (i.e., input is zero), output zero.
Note that a 4-bit number has 16 possible combinations.
```

Code around the changed line (faulty version, changed line marked >>):
```
         pos = 2'd0;
       else if (in[1])
         pos = 2'd1;
       else if (in[2])
         pos = 2'd2;
       else if (in[3])
         pos = 2'd3;
       else
>>       pos = 2'd1;
     end
   
   endmodule
   
```

Original line: `pos = 2'd0;`

Changed line: `pos = 2'd1;`

### Fault F08

Spec section of the module that holds the fault:
```
Submodule block1 has the following interface. All input and output ports are one bit unless otherwise
specified.

 - input  in (4 bits)
 - output out_and
 - output out_or
 - output out_xor

The module should implement a combinational circuit with four inputs,
in[3:0]. There are 3 outputs:

  (1) out_and : output of a 4-input AND gate
  (2) out_or  : output of a 4-input OR  gate
  (3) out_xor : output of a 4-input XOR gate
```

Code around the changed line (faulty version, changed line marked >>):
```
   );
   
     wire a0 = in[0];
     wire a1 = in[1];
     wire a2 = in[2];
     wire a3 = in[3];
   
     wire p01 = a0 & a1;
>>   wire p23 = a2 & p01;
     assign out_and = p01 & p23;
   
     wire s01 = a0 | a1;
     wire s23 = a2 | a3;
     assign out_or = s01 | s23;
   
     wire x01 = a0 ^ a1;
     wire x23 = a2 ^ a3;
```

Original line: `wire p23 = a2 & a3;`

Changed line: `wire p23 = a2 & p01;`

### Fault F09

Spec section of the module that holds the fault:
```
Submodule block128 has the following interface. All input and output ports are one bit unless otherwise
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
   
     always @(posedge clk) begin
       if (reset)
         cur <= 2'b00;
       else
         cur <= nxt;
     end
   
>>   assign out = (nxt == 2'b11);
   
   endmodule
   
```

Original line: `assign out = (cur == 2'b11);`

Changed line: `assign out = (nxt == 2'b11);`

### Fault F10

Spec section of the module that holds the fault:
```
Submodule block119 has the following interface. All input and output ports are one bit unless otherwise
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
   );
   
     logic [99:0] left_pair;
     logic [99:0] right_pair;
     logic [99:0] wrap_left;
   
     assign left_pair  = {1'b0, in[98:0] & in[99:1]};
     assign right_pair = {in[98:0] | in[99:1], 1'b0};
>>   assign wrap_left  = {in[0], right_pair[99:1]};
   
     assign out_both      = left_pair;
     assign out_any       = right_pair;
     assign out_different = in ^ wrap_left;
   
   endmodule
   
```

Original line: `assign wrap_left  = {in[0], in[99:1]};`

Changed line: `assign wrap_left  = {in[0], right_pair[99:1]};`

### Fault F11

Spec section of the module that holds the fault:
```
Submodule block160 has the following interface. All input and output ports are one bit unless otherwise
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
   
     reg qa = 1'b0;
     reg qb = 1'b0;
     reg qc = 1'b0;
   
>>   wire na = qb ^ x;
     wire nb = (~qb) & x;
     wire nc = (~qc) | x;
   
     always @(posedge clk) begin
       qa <= na;
       qb <= nb;
       qc <= nc;
     end
```

Original line: `wire na = qa ^ x;`

Changed line: `wire na = qb ^ x;`

### Fault F12

Spec section of the module that holds the fault:
```
Submodule block113 has the following interface. All input and output ports are one bit unless otherwise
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
         1'b1: nxt = { q[2] ^ x, x & ~q[1], x | ~q[0] };
       endcase
     end
   
     always_ff @(posedge clk) begin
       q <= nxt;
     end
   
>>   assign z = ~(nxt[0] | q[1] | q[2]);
   
   endmodule
   
```

Original line: `assign z = ~(q[0] | q[1] | q[2]);`

Changed line: `assign z = ~(nxt[0] | q[1] | q[2]);`

### Fault F13

Spec section of the module that holds the fault:
```
Submodule block84 has the following interface. All input and output ports are one bit unless otherwise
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
   
     wire [1:0] jk_pair;
     reg q_next;
   
     assign jk_pair = {j, k};
   
     always @(*) begin
       case (jk_pair)
         2'b01: q_next = 1'b0;
         2'b10: q_next = 1'b1;
         default: q_next = ~Q;
       endcase
     end
   
     always @(posedge clk)
       Q <= q_next;
   
```

Original line: `2'b00: q_next = Q;`

Changed line: `(line deleted)`
