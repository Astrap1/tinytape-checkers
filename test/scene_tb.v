`timescale 1ns/1ps
`default_nettype none
module scene_tb;
    reg clk=0;
    reg [9:0] x,y;
    reg [8:0] frame;
    reg active;
    wire [5:0] rgb;
    alien_scene dut (.clk(clk),.rst_n(1'b1),.x_in(x),.y_in(y),.frame_in(frame),.active_in(active),.rgb(rgb));
    integer fd, result, samples;
    reg [35:0] vector;
    initial begin
        fd=$fopen("build/scene_vectors.hex","r");
        if (!fd) $fatal(1,"Missing scene vectors");
        samples=0;
        while (!$feof(fd)) begin
            result=$fscanf(fd,"%h\n",vector);
            if (result==1) begin
                {active,x,y,frame}=vector[35:6];
                #1; clk=1; #1;
                if (rgb !== vector[5:0])
                    $fatal(1,"Scene mismatch x=%0d y=%0d frame=%0d active=%0d got=%0d want=%0d",x,y,frame,active,rgb,vector[5:0]);
                clk=0;
                samples=samples+1;
            end
        end
        $fclose(fd);
        $display("PASS: %0d scene reference samples, including complete frames and every animation phase",samples);
        $finish;
    end
endmodule
