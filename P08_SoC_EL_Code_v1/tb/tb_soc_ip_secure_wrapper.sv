`timescale 1ns/1ps

module tb_soc_ip_secure_wrapper;
    localparam logic [1:0] PRIV_USER = 2'b00;
    localparam logic [1:0] PRIV_SUP  = 2'b01;
    localparam logic [1:0] PRIV_MACH = 2'b10;
    localparam logic [1:0] PRIV_RSVD = 2'b11;

    logic clk = 1'b0;
    logic rst_n = 1'b0;
    logic psel = 1'b0;
    logic penable = 1'b0;
    logic pwrite = 1'b0;
    logic [7:0] paddr = '0;
    logic [31:0] pwdata = '0;
    logic [1:0] ppriv = PRIV_USER;
    logic [3:0] pmaster = '0;
    logic [31:0] prdata;
    logic pready, pslverr, violation_pulse;
    logic [31:0] violation_count;
    logic [7:0] last_violation_addr;
    logic [3:0] last_violation_master;

    int checks = 0;
    int expected_violations = 0;

    always #5 clk = ~clk;

    soc_ip_secure_wrapper dut (.*);

    task automatic transact(
        input logic [1:0] privilege,
        input logic [3:0] master,
        input logic       is_write,
        input logic [7:0] address,
        input logic [31:0] write_data,
        input logic       expect_error,
        input logic [31:0] expected_read,
        input logic       check_read
    );
        begin
            @(negedge clk);
            psel = 1'b1;
            penable = 1'b1;
            ppriv = privilege;
            pmaster = master;
            pwrite = is_write;
            paddr = address;
            pwdata = write_data;
            #1;

            if (pready !== 1'b1 || pslverr !== expect_error) begin
                $error("Bus response mismatch addr=%h priv=%b err=%b expected=%b",
                       address, privilege, pslverr, expect_error);
                $fatal(1);
            end
            if (check_read && prdata !== expected_read) begin
                $error("Read mismatch addr=%h got=%h expected=%h",
                       address, prdata, expected_read);
                $fatal(1);
            end

            @(posedge clk);
            #1;
            if (expect_error) begin
                expected_violations++;
                if (violation_count !== expected_violations ||
                    last_violation_addr !== address ||
                    last_violation_master !== master) begin
                    $error("Violation record mismatch for addr=%h", address);
                    $fatal(1);
                end
            end else if (violation_count !== expected_violations) begin
                $error("Allowed transfer changed violation_count");
                $fatal(1);
            end
            checks++;

            @(negedge clk);
            psel = 1'b0;
            penable = 1'b0;
        end
    endtask

    initial begin
        repeat (2) @(negedge clk);
        rst_n = 1'b1;

        // Public identification and status reads.
        transact(PRIV_USER, 4'h1, 1'b0, 8'h00, 0, 1'b0, 32'h534F_4301, 1'b1);
        transact(PRIV_USER, 4'h1, 1'b0, 8'h04, 0, 1'b0, 32'h0000_0000, 1'b1);

        // Supervisor may configure the control register.
        transact(PRIV_SUP, 4'h2, 1'b1, 8'h08, 32'hA5A5_0001, 1'b0, 0, 1'b0);
        transact(PRIV_USER, 4'h1, 1'b0, 8'h08, 0, 1'b1, 0, 1'b0);
        transact(PRIV_SUP, 4'h2, 1'b0, 8'h08, 0, 1'b0, 32'hA5A5_0001, 1'b1);

        // Secret register is machine-only. Denials must not alter its value.
        transact(PRIV_SUP, 4'h2, 1'b1, 8'h0C, 32'hDEAD_BEEF, 1'b1, 0, 1'b0);
        transact(PRIV_MACH, 4'h3, 1'b0, 8'h0C, 0, 1'b0, 32'h0000_0000, 1'b1);
        transact(PRIV_MACH, 4'h3, 1'b1, 8'h0C, 32'h1234_CAFE, 1'b0, 0, 1'b0);
        transact(PRIV_MACH, 4'h3, 1'b0, 8'h0C, 0, 1'b0, 32'h1234_CAFE, 1'b1);

        // Negative cases: writes to read-only ID, reserved privilege,
        // unmapped address, and user write to privileged control.
        transact(PRIV_USER, 4'h4, 1'b1, 8'h00, 32'hFFFF_FFFF, 1'b1, 0, 1'b0);
        transact(PRIV_RSVD, 4'h5, 1'b0, 8'h00, 0, 1'b1, 0, 1'b0);
        transact(PRIV_MACH, 4'h6, 1'b0, 8'hF0, 0, 1'b1, 0, 1'b0);
        transact(PRIV_USER, 4'h7, 1'b1, 8'h08, 32'hFFFF_FFFF, 1'b1, 0, 1'b0);

        $display("PASS: %0d transactions, %0d denied accesses", checks,
                 expected_violations);
        $finish;
    end
endmodule
