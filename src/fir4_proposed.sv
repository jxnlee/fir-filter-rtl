// ECE260A Lab 3 -- proposed architecture
// 4-tap, w-bit unsigned averaging FIR filter (all coefficients = 1)
//   s = ar + br + cr + dr   (registered I/O, same ports/regs as reference fir4rca)
//
// Combinational adder = two-level carry-save (3:2) tree + parallel-prefix CPA
//   Level 1 CSA : ar + br + cr          -> s1 (w bits),   c1 (bits 1..w)
//   Level 2 CSA : s1 + c1 + dr          -> s2 (w+1 bits), c2 (bits 1..w+1)
//   Final CPA   : s2 + c2 (w+2 bits)    -> Sklansky (default) or Kogge-Stone prefix
// Critical path ~ 2 FA delays + log2(w+2) prefix levels + XOR,
// vs. ~3 cascaded w-bit ripple chains in the reference.
//
// PREFIX = 0 : Sklansky    (log2 n levels, minimum cells, higher fanout) -- default
// PREFIX = 1 : Kogge-Stone (log2 n levels, fanout 2, most cells/wiring)
module fir4_proposed #(parameter w = 16, parameter PREFIX = 0)(
  input                     clk,
                            reset,
  input        [w-1:0]      a,      // serial input -- filter sums 4 consecutive values
  output logic [w+1:0]      s);     // sum of 4 most recent values of a

  localparam int N = w + 2;          // width of final adder / output
  localparam int L = $clog2(N);      // number of prefix levels

// input delay line (registered input)
  logic        [w-1:0] ar, br, cr, dr;

// ---------------- carry-save tree ----------------
  logic [w-1:0] s1;                  // level-1 sum
  logic [w  :0] c1;                  // level-1 carry (weight shifted by 1)
  logic [w  :0] s2;                  // level-2 sum
  logic [w+1:0] c2;                  // level-2 carry

  always_comb begin
    c1[0] = 1'b0;
    for (int i = 0; i < w; i++)
      {c1[i+1], s1[i]} = ar[i] + br[i] + cr[i];         // full adders

    c2[0] = 1'b0;
    for (int i = 0; i < w; i++)
      {c2[i+1], s2[i]} = s1[i] + c1[i] + dr[i];         // full adders (bit 0 is a HA: c1[0]=0)
    s2[w]   = c1[w];                                    // nothing else at weight 2^w
    c2[w+1] = 1'b0;
  end

// ---------------- parallel-prefix CPA: sum = s2 + c2 ----------------
  logic [N-1:0] x, y;                // operands, zero-extended to N bits
  logic [N-1:0] pb, gb;              // bitwise propagate / generate
  logic [N-1:0] G [0:L];             // group generate per level
  logic [N-1:0] P [0:L];             // group propagate per level
  logic [N-1:0] cy;                  // carry into each bit
  logic [N-1:0] sum;

  always_comb begin
    x  = {1'b0, s2};
    y  = c2;
    pb = x ^ y;
    gb = x & y;

    G[0] = gb;
    P[0] = pb;
    for (int l = 0; l < L; l++) begin
      for (int i = 0; i < N; i++) begin
        int j;
        bit combine;
        if (PREFIX == 1) begin                          // Kogge-Stone
          combine = (i >= (1 << l));
          j       = i - (1 << l);
        end else begin                                  // Sklansky
          combine = ((i >> l) & 1) == 1;
          j       = ((i >> l) << l) - 1;
        end
        if (combine) begin
          G[l+1][i] = G[l][i] | (P[l][i] & G[l][j]);
          P[l+1][i] = P[l][i] & P[l][j];
        end else begin
          G[l+1][i] = G[l][i];
          P[l+1][i] = P[l][i];
        end
      end
    end

    // G[L][i] = generate of bits [i:0]; carry-in is 0
    cy[0] = 1'b0;
    for (int i = 1; i < N; i++)
      cy[i] = G[L][i-1];
    sum = pb ^ cy;                   // max value 4*(2^w-1) fits in N bits, no carry out
  end

// ---------------- sequential logic -- standardized for everyone ----------------
  always_ff @(posedge clk)
    if (reset) begin
      ar <= 'b0;
      br <= 'b0;
      cr <= 'b0;
      dr <= 'b0;
      s  <= 'b0;
    end
    else begin
      ar <= a;
      br <= ar;
      cr <= br;
      dr <= cr;
      s  <= sum;
    end

endmodule
