module Serializer (
    input wire [7:0] P_DATA,
    input wire ser_en,
    input wire CLK, 
    input wire RST,
    output reg ser_done, 
    output reg ser_data
);

reg [3:0] counter;
reg [7:0] data_reg; 
always @(posedge CLK or negedge RST) begin
    if (!RST) begin
        ser_done <= 1'b0;
        ser_data <= 1'b0;
        counter  <= 4'b0000;
        data_reg <= 8'b00000000; 
    end
    else if (ser_en) begin
        if (counter < 4'd8) begin
            ser_data <= data_reg[counter]; 
            counter  <= counter + 1'b1;
            
            if (counter == 4'd7) begin
                ser_done <= 1'b1;
            end else begin
                ser_done <= 1'b0;
            end
        end
        else begin
            ser_done <= 1'b1;
        end
    end
    else begin
        data_reg <= P_DATA; 
        
        ser_done <= 1'b0;
        ser_data <= 1'b0;
        counter  <= 4'b0000;
    end
end

endmodule