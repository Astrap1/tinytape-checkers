// SPDX-License-Identifier: Apache-2.0
// TinyTape Checkers: VGA graphics inspired by the workshop Checkers preset.
`default_nettype none
module tt_um_astrap1_tinytape_checkers (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire ena, clk, rst_n
);
    wire hsync, vsync, video_active;
    wire [9:0] pix_x, pix_y;
    reg [7:0] input_meta, input_sync;
    reg [5:0] palette;
    reg [6:0] phase;
    // Synchronize external switches. All sequential logic uses clk.
    always @(posedge clk) begin
        if (!rst_n) begin
            input_meta <= 0;
            input_sync <= 0;
            palette <= 0;
            phase <= 0;
        end else begin
            input_meta <= ui_in;
            input_sync <= input_meta;
            // Update during vertical blanking to avoid tearing.
            if (pix_x == 10'd799 && pix_y == 10'd524) begin
                palette <= input_sync[5:0];
                if (!input_sync[6])
                    phase <= input_sync[7] ? phase - 7'd1 : phase + 7'd1;
            end
        end
    end
    wire [9:0] moving_x = pix_x + {2'b00, phase, 1'b0};
    wire [9:0] moving_y = pix_y + {3'b000, phase};
    wire checker_bit = moving_x[6] ^ moving_y[6];
    wire [5:0] bright_color = ~palette;
    wire [5:0] other_color = bright_color ^ 6'b10_10_10;
    wire [5:0] rgb = video_active ?
        (checker_bit ? bright_color : other_color) : 6'b00_00_00;
    wire [1:0] red = rgb[5:4];
    wire [1:0] green = rgb[3:2];
    wire [1:0] blue = rgb[1:0];
    // TinyVGA PMOD order, matching the workshop reference.
    assign uo_out = {hsync, blue[0], green[0], red[0],
                     vsync, blue[1], green[1], red[1]};
    assign uio_out = 8'b0;
    assign uio_oe = 8'b0;
    wire _unused_ok = &{ena, uio_in, 1'b0};
    hvsync_generator hvsync_gen (
        .clk(clk), .reset(!rst_n), .hsync(hsync), .vsync(vsync),
        .display_on(video_active), .hpos(pix_x), .vpos(pix_y)
    );
endmodule
