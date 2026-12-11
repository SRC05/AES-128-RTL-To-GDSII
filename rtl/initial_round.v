// Initial round (round 0): AddRoundKey(plaintext, cipher key)
module initial_round(input [127:0] plaintext, input [127:0] key, output [127:0] state_out);
  add_round_key u_ark(.state_in(plaintext), .round_key(key), .state_out(state_out));
endmodule
