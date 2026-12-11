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
    // Assert reset directly, release it on clock edges. Dedicated reset pins
    // also avoid reconvergent Q/~Q logic retaining X at gate-level startup.
    (* async_reg = "true" *) reg [1:0] counter_reset_release;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) counter_reset_release <= 0;
        else counter_reset_release <= {counter_reset_release[0],1'b1};
    end
    wire counter_rst_n = counter_reset_release[1];
    reg [8:0] frame_counter;
    always @(posedge clk or negedge counter_rst_n) begin
        if (!counter_rst_n) frame_counter <= 0;
        else if (pix_x == 10'd799 && pix_y == 10'd524)
            frame_counter <= frame_counter + 9'd1;
    end
    wire [5:0] rgb;
    alien_scene scene (.clk(clk), .rst_n(rst_n),
                       .x_in(pix_x), .y_in(pix_y), .frame_in(frame_counter),
                       .active_in(video_active), .rgb(rgb));
    wire [1:0] red = rgb[5:4], green = rgb[3:2], blue = rgb[1:0];
    // Register colour and sync together: the complete VGA stream is delayed
    // by two pixel clocks. Two renderer stages each have a full cycle to settle,
    // preventing intermediate combinational values from reaching the VGA DAC.
    reg hsync_d, vsync_d;
    always @(posedge clk) begin
        if (!rst_n) begin hsync_d<=1; vsync_d<=1; end
        else begin hsync_d<=hsync; vsync_d<=vsync; end
    end
    reg [7:0] video_out;
    always @(posedge clk) begin
        if (!rst_n) video_out <= 8'h88;
        else video_out <= {hsync_d, blue[0], green[0], red[0],
                           vsync_d, blue[1], green[1], red[1]};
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
