// Iterative AES-128 encryption core (FIPS-197). Byte order: byte0 = [127:120].
// start -> initial_round; rounds 1-9 loop through aes_round; round 10 uses final_round.
// key_expansion produces round key r from round key r-1 in the same cycle.
module aes_top(input clk, input rst, input start, input [127:0] plaintext, input [127:0] key,
               output reg [127:0] ciphertext, output busy, output reg done);
  reg  [127:0] state, round_key;   // state / key registers
  reg  [3:0]   round;              // 0 = idle, 1..10 = active round
  wire [127:0] init_out, round_out, final_out, next_key;

  initial_round u_init (.plaintext(plaintext), .key(key), .state_out(init_out));
  key_expansion u_kexp (.key_in(round_key), .round(round), .key_out(next_key));
  aes_round     u_round(.state_in(state), .round_key(next_key), .state_out(round_out));
  final_round   u_final(.state_in(state), .round_key(next_key), .state_out(final_out));

  assign busy = (round != 4'd0);

  always @(posedge clk) begin
    if (rst) begin
      state <= 0; round_key <= 0; round <= 0; ciphertext <= 0; done <= 0;
    end else begin
      done <= 1'b0;
      if (!busy && start) begin            // round 0
        state <= init_out; round_key <= key; round <= 4'd1;
      end else if (busy) begin
        round_key <= next_key;
        if (round == 4'd10) begin          // final round
          ciphertext <= final_out; state <= final_out; round <= 4'd0; done <= 1'b1;
        end else begin                     // rounds 1..9 loop
          state <= round_out; round <= round + 4'd1;
        end
      end
    end
  end
endmodule
