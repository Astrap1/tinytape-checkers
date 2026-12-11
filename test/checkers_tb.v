`timescale 1ns/1ps
`default_nettype none
module checkers_tb;
    reg clk = 0;
    always #20 clk = !clk;
    reg rst_n = 0;
    reg [7:0] ui_in = 0;
    wire [7:0] uo_out, uio_out, uio_oe;
    tt_um_astrap1_tinytape_checkers dut (
        .clk(clk), .rst_n(rst_n), .ena(1'b1), .ui_in(ui_in),
        .uio_in(8'b0), .uo_out(uo_out), .uio_out(uio_out), .uio_oe(uio_oe)
    );
    integer x, y, frames;
    integer visible_count, hsync_count, vsync_count, image_file;
    reg [5:0] expected_rgb, observed_rgb;
    integer moved_x, moved_y;
    task run_frame;
        input [7:0] frame_controls;
        input integer expected_phase;
        input integer save_image;
        begin
            visible_count=0; hsync_count=0; vsync_count=0;
            if (save_image) begin
                image_file=$fopen("build/checkerboard.ppm", "w");
                $fwrite(image_file,"P3\n640 480\n255\n");
            end
            for (y=0;y<525;y=y+1) begin
                for (x=0;x<800;x=x+1) begin
                    #1;
                    if (uo_out[7] !== !(x>=656 && x<752))
                        $fatal(1,"HSync mismatch x=%0d y=%0d",x,y);
                    if (uo_out[3] !== !(y>=490 && y<492))
                        $fatal(1,"VSync mismatch x=%0d y=%0d",x,y);
                    if (!uo_out[7]) hsync_count=hsync_count+1;
                    if (!uo_out[3]) vsync_count=vsync_count+1;
                    observed_rgb={uo_out[0],uo_out[4],uo_out[1],uo_out[5],uo_out[2],uo_out[6]};
                    expected_rgb=0;
                    if (x<640 && y<480) begin
                        visible_count=visible_count+1;
                        moved_x=x+expected_phase*2;
                        moved_y=y+expected_phase;
                        expected_rgb=~frame_controls[5:0];
                        if (!(((moved_x/64)%2)^((moved_y/64)%2)))
                            expected_rgb=expected_rgb ^ 6'b10_10_10;
                        if (save_image)
                            $fwrite(image_file,"%0d %0d %0d\n",observed_rgb[5:4]*85,observed_rgb[3:2]*85,observed_rgb[1:0]*85);
                    end
                    if (observed_rgb !== expected_rgb)
                        $fatal(1,"RGB mismatch x=%0d y=%0d expected=%h actual=%h",x,y,expected_rgb,observed_rgb);
                    if (uio_out !== 0 || uio_oe !== 0) $fatal(1,"Unused IO must be zero");
                    @(posedge clk); #1;
                    @(negedge clk);
                end
            end
            if (save_image) $fclose(image_file);
            if (visible_count!=307200 || hsync_count!=50400 || vsync_count!=1600)
                $fatal(1,"Incorrect VGA frame totals");
            frames=frames+1;
        end
    endtask
    initial begin
        frames=0;
        repeat(4) @(posedge clk);
        @(negedge clk); rst_n=1;
        run_frame(8'h00,0,0);
        run_frame(8'h00,1,0);
        ui_in=8'h55;
        run_frame(8'h00,2,0);
        run_frame(8'h55,2,1);
        run_frame(8'h55,2,0);
        ui_in=8'h95;
        run_frame(8'h55,2,0);
        run_frame(8'h95,1,0);
        run_frame(8'h95,0,0);
        run_frame(8'h95,127,0);
        repeat(123) @(negedge clk);
        rst_n=0;
        repeat(3) @(negedge clk);
        ui_in=0; rst_n=1;
        run_frame(8'h00,0,0);
        $display("PASS: %0d complete frames; timing, blanking, all pixels, colour, pause, reverse, wrap and reset",frames);
        $finish;
    end
    initial begin #200000000; $fatal(1,"Simulation watchdog expired"); end
endmodule
