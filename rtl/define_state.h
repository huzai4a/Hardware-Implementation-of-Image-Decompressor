`ifndef DEFINE_STATE

// for top state - we have more states than needed
typedef enum logic [1:0] {
	S_IDLE,
	S_UART_RX
} top_state_type;

typedef enum logic [4:0] {
	S_IDLE,
	S_IN_0,
	S_IN_1,
	S_IN_2,
	S_IN_3,
	S_IN_4,
	S_IN_5,
	S_IN_6,
	S_IN_7,
	S_IN_8,
	S_IN_9,
	S_COM_0,
	S_COM_1,
	S_COM_2,
	S_COM_3,
	S_COM_4,
	S_COM_5,
	S_COM_6,
	S_COM_7,
	S_COM_8,
	S_OUT_0,
} M1_module_state_type;

typedef enum logic [1:0] {
	S_RXC_IDLE,
	S_RXC_SYNC,
	S_RXC_ASSEMBLE_DATA,
	S_RXC_STOP_BIT
} RX_Controller_state_type;

typedef enum logic [2:0] {
	S_US_IDLE,
	S_US_STRIP_FILE_HEADER_1,
	S_US_STRIP_FILE_HEADER_2,
	S_US_START_FIRST_BYTE_RECEIVE,
	S_US_WRITE_FIRST_BYTE,
	S_US_START_SECOND_BYTE_RECEIVE,
	S_US_WRITE_SECOND_BYTE
} UART_SRAM_state_type;

typedef enum logic [3:0] {
	S_VS_WAIT_NEW_PIXEL_ROW,
	S_VS_NEW_PIXEL_ROW_DELAY_1,
	S_VS_NEW_PIXEL_ROW_DELAY_2,
	S_VS_NEW_PIXEL_ROW_DELAY_3,
	S_VS_NEW_PIXEL_ROW_DELAY_4,
	S_VS_NEW_PIXEL_ROW_DELAY_5,
	S_VS_FETCH_PIXEL_DATA_0,
	S_VS_FETCH_PIXEL_DATA_1,
	S_VS_FETCH_PIXEL_DATA_2,
	S_VS_FETCH_PIXEL_DATA_3
} VGA_SRAM_state_type;

parameter 
   VIEW_AREA_LEFT = 224,
   VIEW_AREA_RIGHT = 416,
   VIEW_AREA_TOP = 168,
   VIEW_AREA_BOTTOM = 312;

`define DEFINE_STATE 1
`endif
