// Self-checking testbench for fir4_proposed (and the fir4rca_u reference).
// Runs directed corner cases + random vectors, compares both DUTs against a
// behavioral golden model every cycle, and prints a PASS/FAIL summary.
module tb_fir4_proposed;
  parameter int w      = 16;
  parameter int NRAND  = 5000;

  logic          clk   = 1'b0,
                 reset = 1'b1;
  logic [w-1:0]  a     = '0;
  wire  [w+1:0]  s_sk, s_ks, s_ref, s_tr;
  logic [w+1:0]  s_gold;
  logic [w-1:0]  ar, br, cr, dr;
  int            errors = 0, checks = 0;

  fir4_proposed #(.w(w), .PREFIX(0)) dut_sk (.clk, .reset, .a, .s(s_sk));   // Sklansky
  fir4_proposed #(.w(w), .PREFIX(1)) dut_ks (.clk, .reset, .a, .s(s_ks));   // Kogge-Stone
  fir4rca_u     #(.w(w))             dut_rf (.clk, .reset, .a, .s(s_ref));  // reference
  fir4_transposed #(.w(w))           dut_tr (.clk, .reset, .a, .s(s_tr));   // transposed form

  always #5ns clk = ~clk;

  // golden model: same pipeline as the DUT
  always_ff @(posedge clk)
    if (reset) {ar, br, cr, dr, s_gold} <= '0;
    else begin
      ar <= a;  br <= ar;  cr <= br;  dr <= cr;
      s_gold <= ar + br + cr + dr;
    end

  // check on the falling edge, after outputs have settled
  always @(negedge clk) if (!reset) begin
    checks++;
    if (s_sk !== s_gold || s_ks !== s_gold || s_ref !== s_gold || s_tr !== s_gold) begin
      errors++;
      if (errors <= 10)
        $display("MISMATCH t=%0t a=%h gold=%h sklansky=%h kogge=%h ref=%h transposed=%h",
                 $time, a, s_gold, s_sk, s_ks, s_ref, s_tr);
    end
  end

  task automatic drive(input logic [w-1:0] v);
    @(posedge clk) #1ns a = v;
  endtask

  initial begin
    repeat (2) @(posedge clk);
    #1ns reset = 1'b0;

    // directed: zeros, all ones (max sum 4*(2^w-1)), walking ones, alternating
    repeat (6) drive('0);
    repeat (6) drive('1);
    for (int i = 0; i < w; i++) drive(1 << i);
    repeat (4) drive({w/2{2'b10}});
    repeat (4) drive({w/2{2'b01}});
    drive('1); drive('0); drive('1); drive(1);   // long carry propagation
    // random
    for (int i = 0; i < NRAND; i++) drive($urandom);
    repeat (6) drive('0);

    @(negedge clk);
    if (errors == 0) $display("PASS: %0d cycles checked, 0 mismatches", checks);
    else             $display("FAIL: %0d mismatches in %0d cycles", errors, checks);
    $finish;
  end
endmodule
