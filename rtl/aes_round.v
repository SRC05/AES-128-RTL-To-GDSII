// Main round (rounds 1-9): SubBytes -> ShiftRows -> MixColumns -> AddRoundKey
module aes_round(input [127:0] state_in, input [127:0] round_key, output [127:0] state_out);
  wire [127:0] sb, sr, mc;
  sub_bytes     u_sb (.state_in(state_in), .state_out(sb));
  shift_rows    u_sr (.state_in(sb),       .state_out(sr));
  mix_columns   u_mc (.state_in(sr),       .state_out(mc));
  add_round_key u_ark(.state_in(mc), .round_key(round_key), .state_out(state_out));
endmodule
