`timescale 1ns / 1ps



module i2c_master(
input rst,
input [7:0]data_in,
input clk,
input [6:0]slave_address,
input rw,
input start,
inout SDA,
output reg SCL,
output reg done,
output reg busy);
    
    
localparam IDLE = 3'd00;
localparam START = 3'd01;
localparam SEND_ADDRESS = 3'd02;
localparam SEND_DATA = 3'd03;
localparam WAIT_ADDR_ACK = 3'd04;
localparam WAIT_DATA_ACK = 3'd05;
localparam STOP = 3'd06;

    
reg [8:0] clk_count;
reg [2:0] state;
reg [7:0]shift_reg;
reg [3:0] bit_count;
reg sda_drive_low;
assign SDA = sda_drive_low ?  1'b0 : 1'bz;
reg scl_phase;




always @(posedge clk)begin


if(rst)begin
state <= IDLE;
bit_count <= 0;
clk_count <= 0;
busy<=0;
done<=0;
SCL<=1;
sda_drive_low<=0;
scl_phase<=0;
end else begin
case(state)

IDLE: begin
busy<=0;
SCL<=1;
done<=0;
bit_count<=0;
clk_count<=0;

if(start)begin
state <= START;
end
end

START: begin
busy<=1;
sda_drive_low<=1;
done<=0;
SCL<=1;
bit_count<=0;
scl_phase<=0;

if(clk_count==124) begin
    clk_count <= 0;
    shift_reg<={slave_address,rw};
    state <= SEND_ADDRESS;
    SCL<=0;
    sda_drive_low <= ~slave_address[6];
end else begin 
    sda_drive_low<=1;
    SCL<=1;
    clk_count <= clk_count + 1;
end

end

SEND_ADDRESS: begin

if(clk_count==124)begin
    clk_count <= 0;
    scl_phase <= ~scl_phase;
    
    if(scl_phase==0)begin
        SCL <= 1;
    end else begin
        SCL <= 0;
       if (bit_count == 7) begin
                state <= WAIT_ADDR_ACK;
                sda_drive_low <= 0; 
                bit_count <= 0;
            end else begin
                
                sda_drive_low <= ~shift_reg[7]; 
                shift_reg <= shift_reg << 1;
                bit_count <= bit_count + 1;
            end
    end



end else begin
clk_count <= clk_count + 1;
end

end

WAIT_ADDR_ACK: begin

    if(clk_count==124)begin
        clk_count <= 0;
        scl_phase <= ~scl_phase;

        if(scl_phase==0)begin
            SCL<=1;
        end else begin
        SCL <= 0;
        if(SDA==1)begin
        state <= STOP;
        sda_drive_low<=1;
        end else begin
        state <= SEND_DATA;
        clk_count <= 0;
        shift_reg <= data_in;
        sda_drive_low <= ~data_in[7];
        end
        end

    end else begin
    clk_count <= clk_count + 1;
    end
end


SEND_DATA: begin


    if(clk_count==124)begin 
    
        clk_count <= 0;
        scl_phase <= ~scl_phase;
        if(scl_phase==0)begin
            SCL<=1;
        end else begin
            SCL<=0;
        if(bit_count==7)begin
            state <= WAIT_DATA_ACK;
            sda_drive_low <= 0;
            bit_count <= 0;
        end else begin
    
            shift_reg <= shift_reg << 1;
            sda_drive_low <= ~shift_reg[7];
            bit_count <= bit_count + 1;
    
        end
    
        end
    
    end else begin
        clk_count <= clk_count+1;
    end

end

WAIT_DATA_ACK: begin

if(clk_count==124)begin

    clk_count<=0;
    scl_phase<=~scl_phase;
    
    if(scl_phase==0)begin
        SCL<=1;
    end else begin 
        SCL<=0;
        state <= STOP; //could do more for SDA 0 if slave acknowledges it!
        sda_drive_low<=1;
    end

end else begin
clk_count <= clk_count + 1;
end

end


STOP: begin

    if(clk_count==124)begin
        clk_count <= 0;
        scl_phase <= ~scl_phase;
        
        if(scl_phase == 0)begin
            SCL<=1;
        end else begin
            SCL<=1;
            state <= IDLE;
            busy <= 0;
            done <= 1;
            sda_drive_low<=0;
            end
    end else begin
    clk_count <= clk_count + 1;
    end

end

endcase
    
 
end 

end
    
    
endmodule
