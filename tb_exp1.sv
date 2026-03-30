module tb_exp1();

    logic clk, reset;
    logic n, s, e, w;
    logic win, die;
    logic [2:0] room_id;
    logic has_sword_dbg, has_archery_dbg;

    exp1 dut (
        .clk(clk),
        .reset(reset),
        .n(n), .s(s), .e(e), .w(w),
        .win(win),
        .die(die),
        .room_id(room_id),
        .has_sword_dbg(has_sword_dbg),
        .has_archery_dbg(has_archery_dbg)
    );

    // State encoding
    localparam CAVE    = 3'd0;
    localparam TUNNEL  = 3'd1;
    localparam RIVER   = 3'd2;
    localparam STASH   = 3'd3;
    localparam DEN     = 3'd4;
    localparam VAULT   = 3'd5;
    localparam GRAVE   = 3'd6;
    localparam ARCHERY = 3'd7;

    // Clock generation
    initial clk = 0;
    always #5 clk = ~clk;

    // Clear all directional inputs
    task clear_inputs;
        begin
            n = 0; s = 0; e = 0; w = 0;
        end
    endtask

    // Apply reset
    task reset_game;
        begin
            reset = 1;
            clear_inputs();
            #15;
            reset = 0;
            #10;
        end
    endtask

    // Movement tasks
    task go_n;
        begin
            @(posedge clk); n = 1;
            @(posedge clk); n = 0;
        end
    endtask

    task go_s;
        begin
            @(posedge clk); s = 1;
            @(posedge clk); s = 0;
        end
    endtask

    task go_e;
        begin
            @(posedge clk); e = 1;
            @(posedge clk); e = 0;
        end
    endtask

    task go_w;
        begin
            @(posedge clk); w = 1;
            @(posedge clk); w = 0;
        end
    endtask

    initial begin
        $display("--- ADVENTURE GAME SECOND VERSION TEST STARTED ---");

        // SCENARIO 1: WIN CASE
        // CAVE -> TUNNEL -> RIVER -> STASH -> RIVER -> ARCHERY -> RIVER -> DEN -> VAULT
        $display("Scenario 1: Winning with sword and archery...");
        reset_game();

        if (room_id !== CAVE)
            $error("S1 ERROR: Expected CAVE after reset.");

        go_e(); // CAVE -> TUNNEL
        #1;
        if (room_id !== TUNNEL)
            $error("S1 ERROR: Expected TUNNEL.");

        go_s(); // TUNNEL -> RIVER
        #1;
        if (room_id !== RIVER)
            $error("S1 ERROR: Expected RIVER.");

        go_w(); // RIVER -> STASH
        #1;
        if (room_id !== STASH)
            $error("S1 ERROR: Expected STASH.");

        @(posedge clk); // acquire sword
        #1;
        if (has_sword_dbg !== 1'b1)
            $error("S1 ERROR: Sword should be acquired.");

        go_e(); // STASH -> RIVER
        #1;
        if (room_id !== RIVER)
            $error("S1 ERROR: Expected RIVER.");

        go_s(); // RIVER -> ARCHERY
        #1;
        if (room_id !== ARCHERY)
            $error("S1 ERROR: Expected ARCHERY.");

        @(posedge clk); // acquire archery skill
        #1;
        if (has_archery_dbg !== 1'b1)
            $error("S1 ERROR: Archery skill should be acquired.");

        go_n(); // ARCHERY -> RIVER
        #1;
        if (room_id !== RIVER)
            $error("S1 ERROR: Expected RIVER.");

        go_e(); // RIVER -> DEN
        #1;
        if (room_id !== DEN)
            $error("S1 ERROR: Expected DEN.");

        @(posedge clk); // DEN -> VAULT
        #1;
        if (room_id !== VAULT || win !== 1'b1 || die !== 1'b0)
            $error("S1 ERROR: Expected VAULT, WIN=1, DIE=0.");

        $display("PASS: Player won with sword and archery skill.");

        // SCENARIO 2: DIE CASE (SWORD ONLY)
        // CAVE -> TUNNEL -> RIVER -> STASH -> RIVER -> DEN -> GRAVE
        $display("Scenario 2: Death with sword only...");
        reset_game();

        go_e(); // CAVE -> TUNNEL
        go_s(); // TUNNEL -> RIVER
        go_w(); // RIVER -> STASH

        @(posedge clk); // acquire sword
        #1;
        if (has_sword_dbg !== 1'b1)
            $error("S2 ERROR: Sword should be acquired.");

        go_e(); // STASH -> RIVER
        go_e(); // RIVER -> DEN

        @(posedge clk); // DEN -> GRAVE
        #1;
        if (room_id !== GRAVE || die !== 1'b1 || win !== 1'b0)
            $error("S2 ERROR: Expected GRAVE, DIE=1, WIN=0.");

        $display("PASS: Player died without archery skill.");

        // SCENARIO 3: DIE CASE (ARCHERY ONLY)
        // CAVE -> TUNNEL -> RIVER -> ARCHERY -> RIVER -> DEN -> GRAVE
        $display("Scenario 3: Death with archery only...");
        reset_game();

        go_e(); // CAVE -> TUNNEL
        go_s(); // TUNNEL -> RIVER
        go_s(); // RIVER -> ARCHERY

        @(posedge clk); // acquire archery skill
        #1;
        if (has_archery_dbg !== 1'b1)
            $error("S3 ERROR: Archery skill should be acquired.");

        go_n(); // ARCHERY -> RIVER
        go_e(); // RIVER -> DEN

        @(posedge clk); // DEN -> GRAVE
        #1;
        if (room_id !== GRAVE || die !== 1'b1 || win !== 1'b0)
            $error("S3 ERROR: Expected GRAVE, DIE=1, WIN=0.");

        $display("PASS: Player died without sword.");

        // SCENARIO 4: DIE CASE (NO ITEM)
        // CAVE -> TUNNEL -> RIVER -> DEN -> GRAVE
        $display("Scenario 4: Death without any item...");
        reset_game();

        if (has_sword_dbg !== 1'b0 || has_archery_dbg !== 1'b0)
            $error("S4 ERROR: Sword and archery should be reset to zero.");

        go_e(); // CAVE -> TUNNEL
        go_s(); // TUNNEL -> RIVER
        go_e(); // RIVER -> DEN

        @(posedge clk); // DEN -> GRAVE
        #1;
        if (room_id !== GRAVE || die !== 1'b1 || win !== 1'b0)
            $error("S4 ERROR: Expected GRAVE, DIE=1, WIN=0.");

        $display("PASS: Player died without any required item.");

        $display("--- ALL TESTS COMPLETED SUCCESSFULLY ---");
        $stop;
    end

endmodule