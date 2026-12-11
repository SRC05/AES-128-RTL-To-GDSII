// MixColumns: each column x [02 03 01 01; 01 02 03 01; 01 01 02 03; 03 01 01 02] in GF(2^8)
module mix_columns(input [127:0] state_in, output [127:0] state_out);
  function [7:0] xtime(input [7:0] a); xtime = {a[6:0], 1'b0} ^ (a[7] ? 8'h1b : 8'h00); endfunction
  function [31:0] mix_col(input [31:0] c);
    reg [7:0] a0, a1, a2, a3;
    begin
      {a0, a1, a2, a3} = c;
      mix_col = {xtime(a0) ^ xtime(a1) ^ a1 ^ a2 ^ a3,
                 a0 ^ xtime(a1) ^ xtime(a2) ^ a2 ^ a3,
                 a0 ^ a1 ^ xtime(a2) ^ xtime(a3) ^ a3,
                 xtime(a0) ^ a0 ^ a1 ^ a2 ^ xtime(a3)};
    end
  endfunction
  assign state_out = {mix_col(state_in[127:96]), mix_col(state_in[95:64]),
                      mix_col(state_in[63:32]),  mix_col(state_in[31:0])};
endmodule
