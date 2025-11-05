/*
Copyright by Henry Ko and Nicola Nicolici
Department of Electrical and Computer Engineering
McMaster University
Ontario, Canada
*/

`timescale 1ns/100ps
`ifndef DISABLE_DEFAULT_NET
`default_nettype none
`endif

`include "define_state.h"

module M1_Module (
	input logic Clock_50,
	input logic Resetn,
	
	input logic [15:0] SRAM_read_data,
	
	output logic [17:0] M1_SRAM_address,
	output logic [15:0] M1_SRAM_write_data,
	output logic M1_we_n,
	
	input logic M1_start,
	output logic M1_done
);

// state type
M1_module_state_type state;

// Segment summary (base address and number of locations):
// Y segment    — location 0 to 13823
// U segment    — location 13824 to 20735
// V segment    — location 20736 to 27647
// RGB segment  — location 220672 to 262143
logic [31:0] Y, U, V, RGB;

// shift registers
logic [9:0] U_reg;
logic [9:0] V_reg;

// row counter
logic [9:0] row;

// buffers to store
logic [15:0] Y_buf, U_buf, V_buf;

// R'G'B' output values, [15:8] is for even pixel, [7:0] is for odd pixel
logic [15:0] R_buff, G_buff, B_buff;

// read flag controls when to read from SRAM, toggles every cycle
// first_row_flag indicates if we are writing first CC from lead in
// row_end_flag indicates if we are at the end of a row, stop reading after this
logic read_flag, first_row_flag, row_end_flag;

// all the variables needed for our 4 multipliers
logic [31:0] OP1_M1, OP2_M1, OP1_M2, OP2_M2, OP1_M3, OP2_M3, OP1_M4, OP2_M4;
logic [31:0] M1_result, M2_result, M3_result, M4_result;
logic [63:0] long_result_M1, long_result_M2, long_result_M3, long_result_M4;

assign long_result_M1 = OP1_M1 * OP2_M1;
assign M1_result = long_result_M1[31:0];

assign long_result_M2 = OP1_M2 * OP2_M2;
assign M2_result = long_result_M2[31:0];

assign long_result_M3 = OP1_M3 * OP2_M3;
assign M3_result = long_result_M3[31:0];

assign long_result_M4 = OP1_M4 * OP2_M4;
assign M4_result = long_result_M4[31:0];

always @ (posedge CLOCK_50 or negedge resetn) begin
	if (~resetn) begin
		
		state <= S_IDLE;
		Y <= 32'd0;
		U <= 32'd13824;
		V <= 32'd20736;
		RGB <= 32'd220672;

	end else begin

		case (state)

			S_IDLE: begin
				// if (~M1_start) state <= S_IN_1;
				// 	else state <= S_IDLE;
				if (row > 8'd0 && row < 8'd192) begin
					if (row == 0) begin
						M1_SRAM_address <= 18'd0;
						Y <= 32'd0;
						U <= 32'd13824;
						V <= 32'd20736;
					end
				end else begin
					
				end
			end

			S_IN_0: begin
				M1_SRAM_address <= U;
				U <= U + 32'd1;
				
				state <= S_IN_1;
			end

			S_IN_1: begin
				M1_SRAM_address <= U;
				U <= U + 32'd1;
				
				state <= S_IN_2;
			end

			S_IN_2: begin
				M1_SRAM_address <= U;
				U <= U + 32'd1;

				state <= S_IN_3;
			end

			S_IN_3: begin
				M1_SRAM_address <= V;
				V <= V + 32'd1;	

				state <= S_IN_4;
			end

			S_IN_4: begin
				M1_SRAM_address <= V;
				V <= V + 32'd1;

				//fill 4-0 with u0 
				U_reg[4] <= SRAM_read_data[15:8];
				U_reg[3] <= SRAM_read_data[15:8];
				U_reg[2] <= SRAM_read_data[15:8];
				U_reg[1] <= SRAM_read_data[15:8];
				U_reg[0] <= SRAM_read_data[15:8];
				//fill 5 with u1
				U_reg[5] <= SRAM_read_data[7:0];
				
				state <= S_IN_5;
			end

			S_IN_5: begin
				M1_SRAM_address <= V;
				V <= V + 32'd1;

				//fill 6 with u2, 7 with u3
				U_reg[6] <= SRAM_read_data[15:8];
				U_reg[7] <= SRAM_read_data[7:0];
				
				state <= S_IN_6;
			end

			S_IN_6: begin
				
				//fill 8 with u4, 9 with u5
				U_reg[8] <= SRAM_read_data[15:8];
				U_reg[9] <= SRAM_read_data[7:0];

				state <= S_IN_7;
			end

			S_IN_7: begin
				//fill 4-0 with V0 
				V_reg[4] <= SRAM_read_data[15:8];
				V_reg[3] <= SRAM_read_data[15:8];
				V_reg[2] <= SRAM_read_data[15:8];
				V_reg[1] <= SRAM_read_data[15:8];
				V_reg[0] <= SRAM_read_data[15:8];
				//fill 5 with V1
				V_reg[5] <= SRAM_read_data[7:0];
				
				state <= S_IN_8;
			end

			S_IN_8: begin
				//fill 6 with V2, 7 with V3
				V_reg[6] <= SRAM_read_data[15:8];
				V_reg[7] <= SRAM_read_data[7:0];

				state <= S_IN_9;
			end

			S_IN_9: begin
				//fill 8 with V4, 9 with V5
				V_reg[8] <= SRAM_read_data[15:8];
				V_reg[9] <= SRAM_read_data[7:0];
				
				state <= S_COM_1;
			end
			//start common cycle
			S_COM_0: begin
				
				state <= S_COM_1;
			end

			S_COM_1: begin
				
				state <= S_COM_2;
			end

			S_COM_2: begin
				
				state <= S_COM_3;
			end

			S_COM_3: begin
				
				state <= S_COM_4;
			end

			S_COM_4: begin
				
				state <= S_COM_5;
			end

			S_COM_5: begin
				
				state <= S_COM_6;
			end

			S_COM_6: begin
				
				state <= S_COM_7;
			end

			S_COM_7: begin
				
				state <= S_COM_8;
			end

			S_COM_8: begin
				
				if (row ________) begin //row something
					state <= S_OUT_0;
				end else begin 
					state <= S_COM_1;
				end
			end

			S_OUT_1: begin

			end

			default: state <= S_IDLE;
		endcase

	end
end
