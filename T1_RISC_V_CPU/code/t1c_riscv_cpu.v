// Top module: matches the block diagram you showed
module t1c_riscv_cpu (
    input         clk,
    input         reset,
    input         Ext_MemWrite,
    input  [31:0] Ext_WriteData,
    input  [31:0] Ext_DataAdr,
    output        MemWrite,     // output pin
    output [31:0] WriteData,     // output pin
    output [31:0] DataAdr,       // output pin
    output [31:0] PC,            // output pin
    output [31:0] Result,        // output pin
    output [31:0] ReadData       // output pin
);

    // Internal wires
    wire [31:0] Instr;
    wire [31:0] DataAdr_rv32, WriteData_rv32;
    wire        MemWrite_rv32;

    // Instantiate riscv_cpu
    riscv_cpu rvcpu (
        .clk(clk),
        .reset(reset),
        .Instr(Instr),
        .PC(PC),
        .MemWrite(MemWrite_rv32),
        .Mem_WrAddr(DataAdr_rv32),
        .Mem_WrData(WriteData_rv32),
        .ReadData(ReadData),
        .Result(Result)
    );

    // Instruction memory
    instr_mem instrmem (
        .instr_addr(PC),
        .instr(Instr)
    );

    // Data memory
    data_mem datamem (
        .clk(clk),
        .wr_en(MemWrite),
        .wr_addr(DataAdr),
        .wr_data(WriteData),
        .rd_data_mem(ReadData)
    );

    // Muxes / selectors to choose between external vs CPU signals

    // MemWrite mux: if Ext_MemWrite & reset then override, else from CPU
    assign MemWrite = (Ext_MemWrite && reset) ? 1'b1 : MemWrite_rv32;

    // WriteData mux
    assign WriteData = (Ext_MemWrite && reset) ? Ext_WriteData : WriteData_rv32;

    // Data address selector
    assign DataAdr = reset ? Ext_DataAdr : DataAdr_rv32;

endmodule
