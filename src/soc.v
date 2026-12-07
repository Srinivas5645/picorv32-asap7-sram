// PicoRV32 with 2 KB of on-chip SRAM (two 256x32 macros).
// Addresses 0x000-0x7FF use the SRAM. Everything else goes to the pins.
// The macros have no byte writes, so byte and half-word stores
// read the word, change the right bytes, and write it back.
module soc (
  input         clk, resetn,
  output        trap,
  output        ext_valid, ext_instr,
  input         ext_ready,
  output [31:0] ext_addr, ext_wdata,
  output [3:0]  ext_wstrb,
  input  [31:0] ext_rdata
);
  wire        mem_valid, mem_instr;
  wire [31:0] mem_addr, mem_wdata;
  wire [3:0]  mem_wstrb;

  localparam IDLE = 3'd0, READ = 3'd1, CAPTURE = 3'd2, WRITE = 3'd3, DONE = 3'd4;
  reg  [2:0]  state;
  reg  [8:0]  addr_q;              // bit 8 picks the macro
  reg  [31:0] data_q;              // write data, then read data
  reg  [3:0]  wstrb_q;
  wire [31:0] rd0, rd1;
  wire [31:0] rd     = addr_q[8] ? rd1 : rd0;
  wire        on_chip = (mem_addr[31:11] == 0);
  wire        access = (state == READ) || (state == WRITE);
  wire        we     = (state == WRITE);

  assign ext_valid = mem_valid && !on_chip;
  assign ext_instr = mem_instr;
  assign ext_addr  = mem_addr;
  assign ext_wdata = mem_wdata;
  assign ext_wstrb = mem_wstrb;

  integer i;
  always @(posedge clk) begin
    if (!resetn) state <= IDLE;
    else case (state)
      IDLE: if (mem_valid && on_chip) begin
        addr_q  <= mem_addr[10:2];
        data_q  <= mem_wdata;
        wstrb_q <= mem_wstrb;
        state   <= (mem_wstrb == 4'b1111) ? WRITE : READ;
      end
      READ: state <= CAPTURE;
      CAPTURE: begin
        for (i = 0; i < 4; i = i + 1)
          if (!wstrb_q[i]) data_q[8*i +: 8] <= rd[8*i +: 8];
        state <= (wstrb_q == 0) ? DONE : WRITE;
      end
      WRITE:   state <= DONE;
      default: state <= IDLE;
    endcase
  end

  fakeram7_256x32 sram0 (.clk(clk), .ce_in(access && !addr_q[8]), .we_in(we),
    .addr_in(addr_q[7:0]), .wd_in(data_q), .rd_out(rd0));
  fakeram7_256x32 sram1 (.clk(clk), .ce_in(access && addr_q[8]), .we_in(we),
    .addr_in(addr_q[7:0]), .wd_in(data_q), .rd_out(rd1));

  // Boot from external memory, because SRAM is empty at power-up
  picorv32 #(.PROGADDR_RESET(32'h0010_0000)) cpu (
    .clk(clk), .resetn(resetn), .trap(trap),
    .mem_valid(mem_valid), .mem_instr(mem_instr),
    .mem_ready(on_chip ? state == DONE : ext_ready),
    .mem_addr(mem_addr), .mem_wdata(mem_wdata), .mem_wstrb(mem_wstrb),
    .mem_rdata(on_chip ? data_q : ext_rdata),
    .pcpi_wr(1'b0), .pcpi_rd(32'b0), .pcpi_wait(1'b0), .pcpi_ready(1'b0),
    .irq(32'b0)
  );
endmodule
