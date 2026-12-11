// Final round (round 10): SubBytes -> ShiftRows -> AddRoundKey (no MixColumns)
module final_round(input [127:0] state_in, input [127:0] round_key, output [127:0] state_out);
  wire [127:0] sb, sr;
  sub_bytes     u_sb (.state_in(state_in), .state_out(sb));
  shift_rows    u_sr (.state_in(sb),       .state_out(sr));
  add_round_key u_ark(.state_in(sr), .round_key(round_key), .state_out(state_out));
endmodule
