// SPDX-License-Identifier: Apache-2.0
// Standard 640x480 VGA timing; workshop-compatible interface.
`default_nettype none
module hvsync_generator (
    input wire clk, reset,
    output wire hsync, vsync, display_on,
    output reg [9:0] hpos, vpos
);
    always @(posedge clk) begin
        if (reset) begin
            hpos <= 0;
            vpos <= 0;
        end else if (hpos == 10'd799) begin
            hpos <= 0;
            vpos <= vpos == 10'd524 ? 10'd0 : vpos + 10'd1;
        end else begin
            hpos <= hpos + 10'd1;
        end
    end
    assign hsync = !(hpos >= 10'd656 && hpos < 10'd752);
    assign vsync = !(vpos >= 10'd490 && vpos < 10'd492);
    assign display_on = (hpos < 10'd640) && (vpos < 10'd480);
endmodule
