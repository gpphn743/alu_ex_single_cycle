`timescale 1ns/1ps

module tb_alu;

    reg  [31:0] a;
    reg  [31:0] b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire zero;

    alu uut (
        .a(a),
        .b(b),
        .alu_ctrl(alu_ctrl),
        .result(result),
        .zero(zero)
    );

    localparam ALU_ADD  = 4'b0000;
    localparam ALU_SUB  = 4'b0001;
    localparam ALU_AND  = 4'b0010;
    localparam ALU_OR   = 4'b0011;
    localparam ALU_XOR  = 4'b0100;
    localparam ALU_SLL  = 4'b0101;
    localparam ALU_SRL  = 4'b0110;
    localparam ALU_SRA  = 4'b0111;
    localparam ALU_SLT  = 4'b1000;
    localparam ALU_SLTU = 4'b1001;

    task check;
        input [31:0] expected;
        input [255:0] test_name;
        begin
            #1;
            if (result !== expected) begin
                $display("FAIL: %s | a=%h b=%h ctrl=%b | result=%h expected=%h",
                         test_name, a, b, alu_ctrl, result, expected);
            end else begin
                $display("PASS: %s | result=%h zero=%b",
                         test_name, result, zero);
            end
        end
    endtask

    initial begin
        $display("Start ALU test");

        a = 32'd0; b = 32'd0; alu_ctrl = ALU_ADD;  check(32'd0, "ADD 0+0");
        a = 32'd1; b = 32'd1; alu_ctrl = ALU_ADD;  check(32'd2, "ADD 1+1");
        a = 32'd5; b = 32'd3; alu_ctrl = ALU_SUB;  check(32'd2, "SUB 5-3");
        a = 32'd3; b = 32'd5; alu_ctrl = ALU_SUB;  check(32'hfffffffe, "SUB 3-5");

        a = 32'hf0f0f0f0; b = 32'h0ff00ff0; alu_ctrl = ALU_AND; check(32'h00f000f0, "AND");
        a = 32'hf0f0f0f0; b = 32'h0ff00ff0; alu_ctrl = ALU_OR;  check(32'hfff0fff0, "OR");
        a = 32'hf0f0f0f0; b = 32'h0ff00ff0; alu_ctrl = ALU_XOR; check(32'hff00ff00, "XOR");

        a = 32'h00000001; b = 32'd4; alu_ctrl = ALU_SLL; check(32'h00000010, "SLL 1<<4");
        a = 32'h80000000; b = 32'd1; alu_ctrl = ALU_SRL; check(32'h40000000, "SRL");
        a = 32'h80000000; b = 32'd1; alu_ctrl = ALU_SRA; check(32'hc0000000, "SRA");

        a = 32'hffffffff; b = 32'd1; alu_ctrl = ALU_SLT;  check(32'd1, "SLT signed -1 < 1");
        a = 32'd1;        b = 32'd2; alu_ctrl = ALU_SLTU; check(32'd1, "SLTU 1 < 2");
        a = 32'd5;        b = 32'd2; alu_ctrl = ALU_SLTU; check(32'd0, "SLTU 5 < 2");

        a = 32'd10; b = 32'd10; alu_ctrl = ALU_SUB;
        #1;
        if (zero !== 1'b1)
            $display("FAIL: zero flag on equal subtraction");
        else
            $display("PASS: zero flag on equal subtraction");

        $display("ALU test finished");
        $stop;
    end

endmodule