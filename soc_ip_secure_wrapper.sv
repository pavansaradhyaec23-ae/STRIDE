`timescale 1ns/1ps

// Portable APB-style security wrapper around a small example third-party IP.
// Privilege encoding: 00=user, 01=supervisor, 10=machine, 11=reserved.
// This model is for pre-silicon verification; it is not a claim of silicon
// implementation or a production security certification.
module soc_ip_secure_wrapper (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        psel,
    input  logic        penable,
    input  logic        pwrite,
    input  logic [7:0]  paddr,
    input  logic [31:0] pwdata,
    input  logic [1:0]  ppriv,
    input  logic [3:0]  pmaster,
    output logic [31:0] prdata,
    output logic        pready,
    output logic        pslverr,
    output logic        violation_pulse,
    output logic [31:0] violation_count,
    output logic [7:0]  last_violation_addr,
    output logic [3:0]  last_violation_master
);
    logic access_phase;
    logic policy_allow;
    logic ip_sel;
    logic [31:0] ip_rdata;
    logic ip_ready;
    logic ip_error;

    assign access_phase = psel && penable;

    access_control_checker u_access_control_checker (
        .access_phase, .write_access(pwrite), .addr(paddr), .privilege(ppriv),
        .allow(policy_allow)
    );

    // Denied or unmapped requests never reach the wrapped IP.
    assign ip_sel  = access_phase && policy_allow;
    assign pready  = access_phase ? (policy_allow ? ip_ready : 1'b1) : 1'b0;
    assign pslverr = access_phase && (!policy_allow || ip_error);
    assign prdata  = (access_phase && policy_allow) ? ip_rdata : 32'b0;

`ifndef NO_SVA
    // Core pre-silicon security properties for the wrapper boundary.
    property denied_access_isolated;
        @(posedge clk) disable iff (!rst_n)
        (access_phase && !policy_allow) |-> (!ip_sel && pslverr && pready);
    endproperty
    assert property (denied_access_isolated)
        else $error("Denied bus request was not isolated");

    property allowed_access_forwarded;
        @(posedge clk) disable iff (!rst_n)
        (access_phase && policy_allow) |-> ip_sel;
    endproperty
    assert property (allowed_access_forwarded)
        else $error("Allowed bus request was not forwarded");
`endif

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            violation_pulse       <= 1'b0;
            violation_count       <= 32'b0;
            last_violation_addr   <= 8'b0;
            last_violation_master <= 4'b0;
        end else begin
            violation_pulse <= access_phase && !policy_allow;
            if (access_phase && !policy_allow) begin
                violation_count       <= violation_count + 1'b1;
                last_violation_addr   <= paddr;
                last_violation_master <= pmaster;
            end
        end
    end

    third_party_example_ip u_third_party_ip (
        .clk, .rst_n,
        .sel(ip_sel), .write(pwrite), .addr(paddr), .wdata(pwdata),
        .rdata(ip_rdata), .ready(ip_ready), .error(ip_error)
    );
endmodule

// Custom hardware policy block. Default-deny behavior is intentional.
module access_control_checker (
    input  logic       access_phase,
    input  logic       write_access,
    input  logic [7:0] addr,
    input  logic [1:0] privilege,
    output logic       allow
);
    // Privilege encoding: 00=user, 01=supervisor, 10=machine, 11=reserved.
    // 0x00 ID and 0x04 STATUS are read-only for all valid privilege levels.
    // 0x08 CONTROL is supervisor/machine read-write.
    // 0x0C SECRET is machine-only read-write.
    always_comb begin
        allow = 1'b0;
        if (access_phase && privilege != 2'b11) begin
            case (addr)
                8'h00, 8'h04: allow = !write_access;
                8'h08:        allow = (privilege >= 2'b01);
                8'h0C:        allow = (privilege == 2'b10);
                default:      allow = 1'b0;
            endcase
        end
    end
endmodule

// Example black-box-style peripheral used to exercise the wrapper.
// In a real project, replace this module with the licensed/vendor IP model.
module third_party_example_ip (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        sel,
    input  logic        write,
    input  logic [7:0]  addr,
    input  logic [31:0] wdata,
    output logic [31:0] rdata,
    output logic        ready,
    output logic        error
);
    logic [31:0] control_reg;
    logic [31:0] secret_reg;

    assign ready = 1'b1;
    assign error = 1'b0;

    always_comb begin
        rdata = 32'b0;
        if (sel && !write) begin
            case (addr)
                8'h00: rdata = 32'h534F_4301; // "SOC", model version 1
                8'h04: rdata = {31'b0, control_reg[0]};
                8'h08: rdata = control_reg;
                8'h0C: rdata = secret_reg;
                default: rdata = 32'b0;
            endcase
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            control_reg <= 32'b0;
            secret_reg  <= 32'b0;
        end else if (sel && write) begin
            case (addr)
                8'h08: control_reg <= wdata;
                8'h0C: secret_reg  <= wdata;
                default: ;
            endcase
        end
    end
endmodule
