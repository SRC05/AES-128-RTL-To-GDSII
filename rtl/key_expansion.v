// AES-128 key expansion, one round key per call:
//   g(w3) = SubWord(RotWord(w3)) ^ {Rcon,24'h0}
//   w4 = w0 ^ g(w3); w5 = w1 ^ w4; w6 = w2 ^ w5; w7 = w3 ^ w6
module rot_word(input [31:0] w, output [31:0] y); assign y = {w[23:0], w[31:24]}; endmodule
module sub_word(input [31:0] w, output [31:0] y);
  sbox s0(.a(w[31:24]), .y(y[31:24])); sbox s1(.a(w[23:16]), .y(y[23:16]));
  sbox s2(.a(w[15:8]),  .y(y[15:8]));  sbox s3(.a(w[7:0]),   .y(y[7:0]));
endmodule
module rcon(input [3:0] round, output reg [7:0] rc);  // Rcon for rounds 1..10
  always @* case (round)
    4'd1: rc = 8'h01; 4'd2: rc = 8'h02; 4'd3: rc = 8'h04; 4'd4: rc = 8'h08; 4'd5: rc = 8'h10;
    4'd6: rc = 8'h20; 4'd7: rc = 8'h40; 4'd8: rc = 8'h80; 4'd9: rc = 8'h1b; 4'd10: rc = 8'h36;
    default: rc = 8'h00; endcase
endmodule
module key_expansion(input [127:0] key_in, input [3:0] round, output [127:0] key_out);
  wire [31:0] w0 = key_in[127:96], w1 = key_in[95:64], w2 = key_in[63:32], w3 = key_in[31:0];
  wire [31:0] rot, sub; wire [7:0] rc;
  rot_word u_rot(.w(w3), .y(rot));
  sub_word u_sub(.w(rot), .y(sub));
  rcon     u_rc (.round(round), .rc(rc));
  wire [31:0] w4 = w0 ^ sub ^ {rc, 24'h0}, w5 = w1 ^ w4, w6 = w2 ^ w5, w7 = w3 ^ w6;
  assign key_out = {w4, w5, w6, w7};
endmodule
