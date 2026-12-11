// SPDX-License-Identifier: Apache-2.0
// Original 8x8 sprites, scaled by four. A 512-frame automatic arcade loop.
`default_nettype none
module alien_scene (
    input wire clk, rst_n,
    input wire [9:0] x_in, y_in,
    input wire [8:0] frame_in,
    input wire active_in,
    output reg [5:0] rgb
);
    function [7:0] alien_row;
        input [1:0] kind;
        input pose;
        input [2:0] line;
        begin
            alien_row = 0;
            case (kind)
                0: case (line)
                    0: alien_row=8'b00011000;
                    1: alien_row=8'b00111100;
                    2: alien_row=8'b01111110;
                    3: alien_row=8'b11011011;
                    4: alien_row=8'b11111111;
                    5: alien_row=8'b00100100;
                    6: alien_row=pose?8'b00100100:8'b01011010;
                    7: alien_row=pose?8'b01000010:8'b10000001;
                endcase
                1: case (line)
                    0: alien_row=8'b01000010;
                    1: alien_row=8'b00100100;
                    2: alien_row=8'b01111110;
                    3: alien_row=8'b10111101;
                    4: alien_row=8'b11111111;
                    5: alien_row=8'b01100110;
                    6: alien_row=pose?8'b10000001:8'b01011010;
                    7: alien_row=pose?8'b01000010:8'b00100100;
                endcase
                2: case (line)
                    0: alien_row=8'b00111100;
                    1: alien_row=8'b01111110;
                    2: alien_row=8'b11100111;
                    3: alien_row=8'b10111101;
                    4: alien_row=8'b11111111;
                    5: alien_row=8'b01011010;
                    6: alien_row=pose?8'b01000010:8'b10000001;
                    7: alien_row=pose?8'b00100100:8'b01000010;
                endcase
                default: alien_row=0;
            endcase
        end
    endfunction
    function [7:0] ship_row;
        input [2:0] line;
        begin
            case (line)
                0,1: ship_row=8'b00011000;
                2,3: ship_row=8'b00111100;
                4: ship_row=8'b01111110;
                5,6: ship_row=8'b11111111;
                7: ship_row=8'b11011011;
            endcase
        end
    endfunction
    function [7:0] signature_row;
        input digit;
        input [2:0] line;
        begin
            if (digit) case (line)
                0: signature_row=8'b00011000;
                1: signature_row=8'b00111000;
                7: signature_row=8'b01111110;
                default: signature_row=8'b00011000;
            endcase
            else case (line)
                0: signature_row=8'b00111000;
                1: signature_row=8'b01101100;
                4: signature_row=8'b11111110;
                default: signature_row=8'b11000110;
            endcase
        end
    endfunction
    function [7:0] explosion_row;
        input pose;
        input [2:0] line;
        begin
            if (pose) case (line)
                0,7: explosion_row=8'b00011000;
                1,6: explosion_row=8'b01000010;
                2,5: explosion_row=8'b10100101;
                default: explosion_row=0;
            endcase
            else case (line)
                0,7: explosion_row=8'b10000001;
                1,6: explosion_row=8'b01000010;
                2,5: explosion_row=8'b00100100;
                3,4: explosion_row=8'b00011000;
            endcase
        end
    endfunction
    // Stage 1: calculate frame geometry in parallel with delaying the pixel.
    // Stage 2 (below): relative coordinates, sprite lookup and colour priority.
    // The top-level register then drives colour and matching delayed syncs.
    wire [6:0] march = frame_in[8:2];
    wire [5:0] march_x = march[6] ? ~march[5:0] : march[5:0];
    wire [9:0] formation_x_c = 10'd64 + {4'b0,march_x};
    wire [9:0] formation_y_c = 10'd56 + {5'b0,frame_in[8:7],3'b0};
    wire [5:0] shot_c = frame_in[5:0];
    wire [2:0] target_column_c = {1'b0,(frame_in[8]?~frame_in[7:6]:frame_in[7:6])}+3'd1;
    wire [2:0] next_shot = frame_in[8:6]+3'd1;
    wire [2:0] next_column = {1'b0,(next_shot[2]?~next_shot[1:0]:next_shot[1:0])}+3'd1;
    wire [9:0] target_x_c = formation_x_c+{1'b0,target_column_c,6'b0}+10'd16;
    wire [9:0] glide = {4'b0,shot_c[3:0],2'b0};
    wire [9:0] ship_x_c = shot_c<48 ? target_x_c :
        next_column>target_column_c ? target_x_c+glide :
        next_column<target_column_c ? target_x_c-glide : target_x_c;
    wire [9:0] shot_distance = {3'b0,shot_c[4:0],2'b0}+{4'b0,shot_c[4:0],1'b0};
    wire [9:0] laser_y_c = formation_y_c+10'd312-shot_distance;
    reg [9:0] x,y,formation_x,formation_y,target_x,ship_x,laser_y;
    reg [8:0] frame;
    reg active;
    always @(posedge clk) begin
        if (!rst_n) begin
            x<=0; y<=0; frame<=0; active<=0;
            formation_x<=0; formation_y<=0; target_x<=0; ship_x<=0; laser_y<=0;
        end else begin
            x<=x_in; y<=y_in; frame<=frame_in; active<=active_in;
            formation_x<=formation_x_c; formation_y<=formation_y_c;
            target_x<=target_x_c; ship_x<=ship_x_c; laser_y<=laser_y_c;
        end
    end
    wire [9:0] fx = x-formation_x, fy = y-formation_y;
    wire in_cell = fx<448 && fy<192 && !fx[5] && !fy[5];
    wire [2:0] column = fx[8:6];
    wire [1:0] row = fy[7:6];
    wire [7:0] alien_bits = alien_row(row,frame[4],fy[4:2]);
    wire [5:0] shot = frame[5:0];
    wire [2:0] target_column = {1'b0,(frame[8]?~frame[7:6]:frame[7:6])}+3'd1;
    wire target_cell = row==2 && column==target_column;
    wire alien_on = in_cell && alien_bits[~fx[4:2]] && !(target_cell && shot>=29);
    wire [7:0] burst_bits = explosion_row(frame[1],fy[4:2]);
    wire burst_on = in_cell && target_cell && shot>=29 && shot<45 && burst_bits[~fx[4:2]];
    wire [9:0] ship_top = formation_y+10'd320;
    wire [9:0] sx=x-(ship_x-10'd16), sy=y-ship_top;
    wire [7:0] ship_bits = ship_row(sy[4:2]);
    wire ship_on = sx<32 && sy<32 && ship_bits[~sx[4:2]];
    wire cockpit = sx>=12 && sx<20 && sy>=8 && sy<20;
    wire engine_on = x>=ship_x-10'd4 && x<ship_x+10'd4 && sy>=32 && sy<(frame[1]?40:36);
    wire laser_on = shot<29 && x>=target_x-10'd1 && x<=target_x+10'd1 && y>=laser_y && y<laser_y+10'd10;
    wire [8:0] star_y = y[8:0]+{2'b0,frame[8:2]};
    wire [4:0] cx=x[8:4], cy=star_y[8:4];
    wire [4:0] hash=cx^{cy[3:0],1'b0}^{cx[1:0],3'b0}^{1'b0,cy[4:1]};
    wire star_on=hash[2:0]==3 && x[3:0]=={1'b0,hash[4:2]} && star_y[3:0]==(hash[3:0]^cx[3:0]);
    wire [9:0] lx=x-10'd32, ly=y-10'd24;
    wire [7:0] logo_bits=signature_row(lx[4],ly[3:1]);
    wire logo_on=lx<32 && ly<16 && logo_bits[~lx[3:1]];
    wire ground_on=y==450 && x>=48 && x<592;
    always @* begin
        rgb=0;
        if (active) begin
            if (logo_on) rgb=6'b11_11_11;
            else if (burst_on) rgb=frame[1]?6'b11_01_00:6'b11_11_00;
            else if (alien_on) case (row)
                0: rgb=6'b11_01_11;
                1: rgb=6'b00_11_11;
                default: rgb=6'b01_11_00;
            endcase
            else if (ship_on) rgb=cockpit?6'b11_11_11:6'b00_11_11;
            else if (laser_on) rgb=6'b11_11_11;
            else if (engine_on) rgb=6'b11_01_00;
            else if (ground_on) rgb=6'b00_10_01;
            else if (star_on) rgb=(hash[4]^frame[5])?6'b01_01_01:6'b00_00_01;
        end
    end
endmodule
