`timescale 1ns / 1ps

module tb_i2c_master();

    
    reg clk;
    reg rst;
    reg [7:0] data_in;
    reg [6:0] slave_address;
    reg rw;
    reg start;
    
    wire SCL;
    wire done;
    wire busy;
    
    
    wire SDA;
    reg slave_pull_down;
    
   
    assign SDA = slave_pull_down ? 1'b0 : 1'bz;
    
   
    pullup(SDA); 

    
    i2c_master uut (
        .clk(clk),
        .rst(rst),
        .data_in(data_in),
        .slave_address(slave_address),
        .rw(rw),
        .start(start),
        .SDA(SDA),
        .SCL(SCL),
        .done(done),
        .busy(busy)
    );

    
    always #5 clk = ~clk;

    
    integer scl_count = 0;
    
    
    always @(posedge SCL) begin
        scl_count <= scl_count + 1;
    end
    
    
    always @(negedge SCL) begin

if (scl_count == 8 || scl_count == 17) begin
            slave_pull_down <= 1; 
        end else begin
            slave_pull_down <= 0; 
        end
    end

   
    initial begin
       
        clk = 0;
        rst = 1;
        start = 0;
        slave_pull_down = 0; 
        slave_address = 7'h5A; 
        rw = 1'b0;             
        data_in = 8'hC3;       
        
       
        #100;
        rst = 0;
        #100;
        
        
        start = 1;
        #10;
        start = 0;
        wait(done == 1);
        #20000; 
        $stop; 
    end

endmodule