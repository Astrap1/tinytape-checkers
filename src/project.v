// SPDX-License-Identifier: Apache-2.0
// A1 Alien Patrol; registered module name retained for shuttle revision continuity.
`default_nettype none
module tt_um_astrap1_tinytape_checkers (
    input wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input wire [7:0] uio_in,
    output wire [7:0] uio_out, uio_oe,
    input wire ena, clk, rst_n
);
    wire hsync, vsync, video_active;
    wire [9:0] pix_x, pix_y;
    reg [8:0] frame_counter;
    always @(posedge clk) begin
        if (!rst_n) frame_counter <= 0;
        else if (pix_x == 10'd799 && pix_y == 10'd524)
            frame_counter <= frame_counter + 9'd1;
    end
    wire [5:0] rgb;
    alien_scene scene (.x(pix_x), .y(pix_y), .frame(frame_counter),
                       .active(video_active), .rgb(rgb));
    wire [1:0] red = rgb[5:4], green = rgb[3:2], blue = rgb[1:0];
    // Register colour and sync together: the complete VGA stream is delayed
    // by one pixel clock. This gives the renderer a full cycle to settle and
    // prevents intermediate combinational values from reaching the VGA DAC.
    reg [7:0] video_out;
    always @(posedge clk) begin
        if (!rst_n) video_out <= 8'h88;
        else video_out <= {hsync, blue[0], green[0], red[0],
                           vsync, blue[1], green[1], red[1]};
    end
    assign uo_out = video_out;
    assign uio_out = 8'b0;
    assign uio_oe = 8'b0;
    wire _unused_ok = &{ui_in, uio_in, ena, 1'b0};
    hvsync_generator hvsync_gen (
        .clk(clk), .reset(!rst_n), .hsync(hsync), .vsync(vsync),
        .display_on(video_active), .hpos(pix_x), .vpos(pix_y)
    );
endmodule
