// SubBytes: 16 parallel S-boxes
module sub_bytes(input [127:0] state_in, output [127:0] state_out);
  genvar k;
  generate for (k = 0; k < 16; k = k + 1) begin : SBOX
    sbox u_sbox(.a(state_in[k*8 +: 8]), .y(state_out[k*8 +: 8]));
  end endgenerate
endmodule
