module UART_TX (
    input [7:0] P_DATA ,
    input DATA_VALID ,
    input PAR_EN ,
    input PAR_TYP ,
    input CLK , RST,
    output TX_OUT ,
    output Busy
);

wire ser_en ;
wire ser_done ;
wire ser_data ;
wire par_bit ;
wire [1:0] mux_sel ;

Serializer U_Serializer (
    .P_DATA(P_DATA) ,
    .ser_en(ser_en) ,
    .CLK(CLK) ,
    .RST(RST) ,
    .ser_done(ser_done) ,
    .ser_data(ser_data)
);

FSM U_FSM (
    .Data_Valid(DATA_VALID) ,
    .PAR_EN(PAR_EN) ,
    .ser_done(ser_done) ,
    .CLK(CLK) ,
    .RST(RST) ,
    .mux_sel(mux_sel) ,
    .ser_en(ser_en) ,
    .busy(Busy)
);

parity_calc U_parity_calc (
    .P_DATA(P_DATA) ,
    .Data_Valid(DATA_VALID) ,
    .PAR_TYP(PAR_TYP) ,
    .CLK(CLK) ,
    .RST(RST) ,
    .par_bit(par_bit)
);

MUX U_MUX (
    .mux_sel(mux_sel) ,
    .start_bit(1'b0) ,
    .stop_bit(1'b1) ,
    .ser_data(ser_data) ,
    .par_bit(par_bit) ,
    .TX_OUT(TX_OUT)
);

endmodule