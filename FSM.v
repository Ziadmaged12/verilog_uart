module FSM (
    input Data_Valid ,
    input PAR_EN ,
    input ser_done ,
    input CLK , RST,
    output reg [1:0] mux_sel,
    output reg ser_en ,
    output reg busy
);

localparam 
IDLE = 3'b000 ,
STR = 3'b001 ,
DATA = 3'b010 ,
P = 3'b011 ,
STP = 3'b100;

reg [2:0] current_state , next_state ;

always @(posedge CLK or negedge RST) begin
    if(!RST)begin
        current_state <= IDLE;
    end else begin
        current_state <= next_state;
    end
end

always @(*) begin
    next_state = current_state ;
    mux_sel = 2'b01 ;
    busy = 0 ;
    ser_en = 0 ;
    
    case (current_state)
        IDLE : begin
            busy = 0 ;
            mux_sel = 2'b01 ;
            ser_en = 0 ;
            if(Data_Valid) begin
                next_state = STR ;
            end else begin
                next_state = IDLE ;
            end
        end
        STR : begin
            busy = 1 ;
            mux_sel = 2'b00 ;
            ser_en = 1 ;
            next_state = DATA ;
        end
        DATA : begin
            busy = 1 ;
            ser_en = 1 ;
            mux_sel = 2'b10 ;
            if(ser_done)begin
                if(PAR_EN)begin
                    next_state = P ;
                end else begin
                    next_state = STP ;
                end
            end else begin
                next_state = DATA ;
            end
        end
        P : begin
            busy = 1 ;
            ser_en = 0 ;
            mux_sel = 2'b11 ;
            next_state = STP ;
        end
        STP : begin
            busy = 1 ;
            ser_en = 0 ;
            mux_sel = 2'b01 ;
            next_state = IDLE ;
        end
        default: begin
            next_state = IDLE ;
        end
    endcase
end
    
endmodule