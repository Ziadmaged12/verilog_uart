`timescale 1ns / 1ns
module UART_TX_tb ();
    
    reg [7:0] P_DATA_tb ;
    reg Data_Valid_tb ;
    reg PAR_TYP_tb ;
    reg PAR_EN_tb ;
    reg CLK_tb , RST_tb ;
    
    wire busy_tb ;
    wire TX_OUT_tb ;

    reg expected_par_tb ;
    integer i_tb ;

    parameter CLK_cycle = 5 ;

    UART_TX DUT (
        .P_DATA(P_DATA_tb) ,
        .DATA_VALID(Data_Valid_tb) ,
        .PAR_EN(PAR_EN_tb) ,
        .PAR_TYP(PAR_TYP_tb) ,
        .CLK(CLK_tb) ,
        .RST(RST_tb) ,
        .TX_OUT(TX_OUT_tb) ,
        .Busy(busy_tb)
    );

    initial begin
        CLK_tb = 0 ;
        forever #(CLK_cycle/2.0) CLK_tb = ~CLK_tb ;
    end

    task check_task_tb; 

    input par_en_tb , data_valid_tb , par_typ_tb;
    input [7:0] data_tb;
    
    begin
        
        if (par_en_tb == 1'b1) begin
            if (par_typ_tb == 1'b1)
                expected_par_tb = ~^data_tb; 
            else
                expected_par_tb = ^data_tb;  
        end

        @(posedge CLK_tb)
        PAR_EN_tb = par_en_tb ;
        PAR_TYP_tb = par_typ_tb;
        Data_Valid_tb = data_valid_tb ;
        P_DATA_tb = data_tb ;

        @(posedge CLK_tb)
        Data_Valid_tb = 1'b0;

        wait (busy_tb == 1'b1);
        @(negedge CLK_tb);

        if (TX_OUT_tb !== 1'b0) begin
            $display("[FAIL] Test Start Bit! Expected: 0, Actual: %b", TX_OUT_tb) ;
        end else begin
            $display("[PASS] expected start bit: 0 , Actual: %b", TX_OUT_tb ) ;
        end

        for (i_tb = 0; i_tb < 8; i_tb = i_tb + 1) begin
            @(negedge CLK_tb) ;
            if (TX_OUT_tb !== P_DATA_tb[i_tb]) begin
                $display("[FAIL] Test Data Bit %0d! Expected: %b, Actual: %b", i_tb, P_DATA_tb[i_tb], TX_OUT_tb) ;
            end else begin
                $display("[PASS] Test Data Bit %0d! Expected: %b, Actual: %b", i_tb, P_DATA_tb[i_tb], TX_OUT_tb) ;
            end
        end 

        if (par_en_tb == 1'b1) begin
            @(negedge CLK_tb) ;
            if (TX_OUT_tb !== expected_par_tb) begin
                $display("[FAIL] Test Parity Bit! Expected: %b, Actual: %b", expected_par_tb, TX_OUT_tb) ;
            end else begin
                $display("[PASS] Test Parity Bit! Expected: %b, Actual: %b", expected_par_tb, TX_OUT_tb) ;
            end
        end

        @(negedge CLK_tb) ;
        if (TX_OUT_tb !== 1'b1) begin
            $display("[FAIL] Test Stop Bit! Expected: 1, Actual: %b", TX_OUT_tb) ;
        end else begin
            $display("[PASS] Frame Transmitted Successfully -> DATA: %h", P_DATA_tb) ;
        end
        
        wait (busy_tb == 1'b0) ;
        
    end
    
    endtask

    initial begin
        RST_tb = 1 ;
        Data_Valid_tb = 0 ;
        PAR_EN_tb = 0 ;
        PAR_TYP_tb = 0 ;
        P_DATA_tb = 8'b00000000 ;

        #CLK_cycle RST_tb = 0 ;
        #CLK_cycle RST_tb = 1 ;
        #(2*(CLK_cycle));

        $display("=========== TEST CASE 1: Parity Disabled ===========");
        check_task_tb(1'b0, 1'b1, 1'b0, 8'b10101010);
        #(2*CLK_cycle);

        $display("=========== TEST CASE 2: Even Parity ===========");
        check_task_tb(1'b1, 1'b1, 1'b0, 8'b11001100);
        #(2*CLK_cycle);

        $display("=========== TEST CASE 3: Odd Parity ===========");
        check_task_tb(1'b1, 1'b1, 1'b1, 8'b11110000);
        #(2*CLK_cycle);

        $display("=========== TEST CASE 4: Edge Case All Zeros (Even Parity) ===========");
        check_task_tb(1'b1, 1'b1, 1'b0, 8'b00000000);
        #(2*CLK_cycle);

        $display("=========== TEST CASE 5: Edge Case All Ones (Odd Parity) ===========");
        check_task_tb(1'b1, 1'b1, 1'b1, 8'b11111111);
        #(2*CLK_cycle);

        $display("=========== TEST CASE 6: Back-to-Back Frames ===========");
        check_task_tb(1'b1, 1'b1, 1'b0, 8'b01010101);
        check_task_tb(1'b0, 1'b1, 1'b0, 8'b11100011);
        #(5*CLK_cycle);

        $display("=========== All Tests Completed ===========");
        $stop;
        
    end

endmodule