`timescale 1ns/1ps

module testbench;

// ----------------- sinais -----------------
reg clk_i;
reg rst_i;
reg req_num_i;
reg[1:0]data_i;
reg wr_i;

wire [1:0] mem_valid;
wire [1:0] data_o;
wire req_new_num_o;

// ----------------- DUT -----------------
handshaking_duplicate_detector dut 
                                    (
                                    .clk_i(clk_i),
                                    .rst_i(rst_i),
                                    .req_num_i(req_num_i),
                                    .wr_i(wr_i),
                                    .data_i(data_i),
                                    .data_o(data_o),
                                    .req_new_num_o(req_new_num_o)
                                    );

// ----------------- referência -----------------
localparam APPROVE = 1'b1;
localparam DECLINE = 1'b0;

// ----------------- estímulos -----------------
    initial 
    begin
        $dumpfile("tb2.vcd");
        $dumpvars();
    end

    // clock 100MHz
    initial 
    begin : Clock_generator
        clk_i = 1'b0;
        forever #5 clk_i = ~clk_i;
    end

    task reset;
    begin
        rst_i = 1'b0;
        #10;
        rst_i = 1'b1;
        #10;
    end
    endtask


    task req;
    begin
        req_num_i = 1'b1;
        #10;
        req_num_i = 1'b0;
        #10;
    end
    endtask

	initial 
    begin
        reset();
        wr_i      = 1'b0;
        req_num_i = 1'b0;
        //-------------------------
        req();
        //-------------------------
        data_i = 2'b10;
        wr_i = 1;
        #150;
        wr_i = 0;
        #150;
        //-------------------------
        req();
        //-------------------------
        data_i = 2'b11;
        wr_i = 1;
        #150;
        wr_i = 0;
        #150;
        //-------------------------
        req();
        //-------------------------
        data_i = 2'b10;
        wr_i = 1;
        #150;
        wr_i = 0;
        #150;
        //-------------------------
        #500;
		$finish;
	end


endmodule
