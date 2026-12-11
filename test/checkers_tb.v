`timescale 1ns/1ps
`default_nettype none
module checkers_tb;
    reg clk=0;
    always #20 clk=!clk;
    reg rst_n=0;
    reg [7:0] ui_in=0, uio_in=0;
    wire [7:0] uo_out,uio_out,uio_oe;
    tt_um_astrap1_tinytape_checkers dut (
        .clk(clk),.rst_n(rst_n),.ena(1'b1),.ui_in(ui_in),.uio_in(uio_in),
        .uo_out(uo_out),.uio_out(uio_out),.uio_oe(uio_oe)
    );
    integer x,y,f,hs,vs,image_file;
    reg [5:0] rgb;
    initial begin
        repeat(4) @(negedge clk);
        rst_n=1;
        repeat(2) @(negedge clk); // Colour and sync share a two-clock pipeline.
        image_file=$fopen("build/alien-patrol.ppm","w");
        $fwrite(image_file,"P3\n640 480\n255\n");
        for(f=0;f<5;f=f+1) begin
            hs=0;vs=0;
            for(y=0;y<525;y=y+1) begin
                for(x=0;x<800;x=x+1) begin
                    #1;
                    if(uo_out[7] !== !(x>=656 && x<752)) $fatal(1,"HSync");
                    if(uo_out[3] !== !(y>=490 && y<492)) $fatal(1,"VSync");
                    if(dut.frame_counter !== f+((x>=798 && y==524)?1:0))
                        $fatal(1,"Frame counter");
                    if(uio_out !== 0 || uio_oe !== 0) $fatal(1,"Unused IO");
                    rgb={uo_out[0],uo_out[4],uo_out[1],uo_out[5],uo_out[2],uo_out[6]};
                    if((x>=640 || y>=480) && rgb !== 0) $fatal(1,"Blanking");
                    if(!uo_out[7]) hs=hs+1;
                    if(!uo_out[3]) vs=vs+1;
                    if(f==0 && x<640 && y<480)
                        $fwrite(image_file,"%0d %0d %0d\n",rgb[5:4]*85,rgb[3:2]*85,rgb[1:0]*85);
                    // Arbitrary unused inputs must not affect outputs or counter.
                    ui_in=x[7:0]^y[7:0]; uio_in=~ui_in;
                    @(negedge clk);
                end
            end
            if(hs!=50400 || vs!=1600) $fatal(1,"Sync pulse totals");
        end
        $fclose(image_file);
        rst_n=0;
        repeat(4) @(negedge clk);
        #1;
        if(dut.frame_counter !== 0 || dut.pix_x !== 0 || dut.pix_y !== 0)
            $fatal(1,"Reset must restart the complete animation");
        // Exercise the 9-bit counter's natural loop boundary without 512 frames.
        rst_n=1;
        repeat(3) @(negedge clk); // Allow the dedicated counter reset to release.
        dut.frame_counter=511;
        dut.hvsync_gen.hpos=799;
        dut.hvsync_gen.vpos=524;
        @(negedge clk); #1;
        if(dut.frame_counter !== 0 || dut.pix_x !== 0 || dut.pix_y !== 0)
            $fatal(1,"Animation loop wrap");
        $display("PASS: 2,100,000 pin-level VGA cycles, frame updates, reset and 512-frame wrap");
        $finish;
    end
endmodule
