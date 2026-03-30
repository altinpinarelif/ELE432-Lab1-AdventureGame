// ROOM FSM
module room_fsm (
    input  logic clk, reset,
    input  logic n, s, e, w,
    input  logic has_sword,
    input  logic has_archery,
    output logic win, die,
    output logic in_stash,
    output logic in_archery,
    output logic [2:0] room_id
);

    typedef enum logic [2:0] {
        CAVE    = 3'd0,
        TUNNEL  = 3'd1,
        RIVER   = 3'd2,
        STASH   = 3'd3,
        DEN     = 3'd4,
        VAULT   = 3'd5,
        GRAVE   = 3'd6,
        ARCHERY = 3'd7
    } state_t;

    state_t state, next_state;

    // State register
    always_ff @(posedge clk or posedge reset) begin
        if (reset)
            state <= CAVE;
        else
            state <= next_state;
    end

    // Next-state logic
    always_comb begin
        next_state = state;

        case (state)
            CAVE: begin
                if (e) next_state = TUNNEL;
            end

            TUNNEL: begin
                if (w)      next_state = CAVE;
                else if (s) next_state = RIVER;
            end

            RIVER: begin
                if (n)      next_state = TUNNEL;
                else if (w) next_state = STASH;
                else if (e) next_state = DEN;
                else if (s) next_state = ARCHERY;
            end

            STASH: begin
                if (e) next_state = RIVER;
            end

            ARCHERY: begin
                if (n) next_state = RIVER;
            end

            DEN: begin
                if (has_sword && has_archery)
                    next_state = VAULT;
                else
                    next_state = GRAVE;
            end

            VAULT: begin
                next_state = VAULT;
            end

            GRAVE: begin
                next_state = GRAVE;
            end

            default: next_state = CAVE;
        endcase
    end

    // Outputs
    assign win        = (state == VAULT);
    assign die        = (state == GRAVE);
    assign in_stash   = (state == STASH);
    assign in_archery = (state == ARCHERY);
    assign room_id    = state;

endmodule


// SWORD FSM
module sword_fsm (
    input  logic clk, reset,
    input  logic in_stash,
    output logic has_sword
);

    typedef enum logic {
        NO_SWORD   = 1'b0,
        WITH_SWORD = 1'b1
    } sword_t;

    sword_t state, next_state;

    // State register
    always_ff @(posedge clk or posedge reset) begin
        if (reset)
            state <= NO_SWORD;
        else
            state <= next_state;
    end

    // Next-state logic
    always_comb begin
        next_state = state;

        case (state)
            NO_SWORD: begin
                if (in_stash) next_state = WITH_SWORD;
            end

            WITH_SWORD: begin
                next_state = WITH_SWORD;
            end

            default: next_state = NO_SWORD;
        endcase
    end

    assign has_sword = (state == WITH_SWORD);

endmodule


// ARCHERY FSM
module archery_fsm (
    input  logic clk, reset,
    input  logic in_archery,
    output logic has_archery
);

    typedef enum logic {
        NO_ARCHERY   = 1'b0,
        WITH_ARCHERY = 1'b1
    } archery_t;

    archery_t state, next_state;

    // State register
    always_ff @(posedge clk or posedge reset) begin
        if (reset)
            state <= NO_ARCHERY;
        else
            state <= next_state;
    end

    // Next-state logic
    always_comb begin
        next_state = state;

        case (state)
            NO_ARCHERY: begin
                if (in_archery) next_state = WITH_ARCHERY;
            end

            WITH_ARCHERY: begin
                next_state = WITH_ARCHERY;
            end

            default: next_state = NO_ARCHERY;
        endcase
    end

    assign has_archery = (state == WITH_ARCHERY);

endmodule


// TOP MODULE
module exp1 (
    input  logic clk, reset,
    input  logic n, s, e, w,
    output logic win, die,
    output logic [2:0] room_id,
    output logic has_sword_dbg,
    output logic has_archery_dbg
);

    logic in_stash, in_archery;
    logic has_sword, has_archery;

    room_fsm room_inst (
        .clk(clk),
        .reset(reset),
        .n(n), .s(s), .e(e), .w(w),
        .has_sword(has_sword),
        .has_archery(has_archery),
        .win(win),
        .die(die),
        .in_stash(in_stash),
        .in_archery(in_archery),
        .room_id(room_id)
    );

    sword_fsm sword_inst (
        .clk(clk),
        .reset(reset),
        .in_stash(in_stash),
        .has_sword(has_sword)
    );

    archery_fsm archery_inst (
        .clk(clk),
        .reset(reset),
        .in_archery(in_archery),
        .has_archery(has_archery)
    );

    assign has_sword_dbg   = has_sword;
    assign has_archery_dbg = has_archery;

endmodule

