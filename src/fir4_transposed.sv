// ECE260A Lab 3 -- transposed-form 4-tap, w-bit unsigned averaging FIR filter
//   s = x(n-1) + x(n-2) + x(n-3) + x(n-4)   -- same function, latency, ports,
//   input register (ar) and output register (s) as the reference fir4rca_u.
//
// Idea: the four taps are delayed copies of the same input, so partial sums
// can be built ahead of time and held in registers. Only one delay register
// (br) is kept; cr/dr are replaced by two partial-sum registers:
//   U <= ar + br      one cycle later U = old (cr + dr)        (w+1 bits)
//   T <= ar + U       one cycle later T = old (br + cr + dr)   (w+2 bits)
//   s <= ar + T       = ar + br + cr + dr of the reference
// Every register-to-register path is ONE two-operand addition instead of a
// four-operand one. Each '+' is behavioral so DC can choose a fast DesignWare
// adder. Flops: 16 (ar) + 16 (br) + 17 (U) + 18 (T) + 18 (s) = 85 vs 82.
// After reset br = U = T = 0, matching the reference's all-zero delay line,
// so the output sequence is identical cycle for cycle.
module fir4_transposed #(parameter w = 16)(
  input                     clk,
                            reset,
  input        [w-1:0]      a,      // serial input -- filter sums 4 consecutive values
  output logic [w+1:0]      s);     // sum of 4 most recent values of a

  logic [w-1:0] ar, br;             // input register and one delay
  logic [w  :0] U;                  // partial sum of 2 taps
  logic [w+1:0] T;                  // partial sum of 3 taps

  always_ff @(posedge clk)
    if (reset) begin
      ar <= 'b0;
      br <= 'b0;
      U  <= 'b0;
      T  <= 'b0;
      s  <= 'b0;
    end
    else begin
      ar <= a;
      br <= ar;
      U  <= ar + br;                // w+1 bits
      T  <= ar + U;                 // w+2 bits
      s  <= ar + T;                 // w+2 bits; max 4*(2^w-1) fits
    end

endmodule
