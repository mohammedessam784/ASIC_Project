`timescale 1ns / 1ps
module TB;

  //-----------------------------------------------------------------------
  //--------------------TB signals ----------------------------------------
  //-----------------------------------------------------------------------

  // DUT ports
  logic
      clk,
      rst_n,
      // TX Ports
      Tx_start,
      Tx_busy,
      // RX Ports
      Rx_valid,
      Rx_error;
  logic [10:0] Rx_data, Tx_data;
  logic [14:0] Rx_link_in, Tx_link_out;
  // testbench signals
  int total_error_count = 0, total_test_count = 0;
  int phase_error_count = 0, phase_test_count = 0;
  int proto_error_count = 0;

  parameter clk_period = 10;
  string vector_dir = "../tb/vectors"; //auto-detected in initial block for both sim/ and GLS/
  typedef enum bit [1:0] {
    TX_TEST,
    RX_TEST,
    TOP_TEST
  } test_phase_t;
  test_phase_t test_phase;

  logic [14:0] error_mask = 'h0000;
  logic inject_error = 1'b0, loopback_en = 1'b0;
  logic [14:0] rx_direct_in = 15'h0000;
  // allow error injection in the RX path by XOR-ing the Tx_link_out with an error mask when inject_error is high.

  assign Rx_link_in = loopback_en ? (inject_error ? (Tx_link_out ^ error_mask) : Tx_link_out)
                                : rx_direct_in;

  // Reference model vector arrays (ascending unpacked bounds for $readmemh)
  // With [2047:0], line 0 (0000) lands at index 2047 and line 2047 (7FFF) lands at index 0—reversing the entire table.
  logic [14:0] tx_golden_vectors [0:2047];
  logic [14:0] error_mask_vectors[ 0:119];

  // variables for top_scenarios.hex 
  logic [10:0] payload;
  logic [14:0] hdr_err, pld_err;
  logic exp_hdr_err, exp_pld_err;
  logic [10:0] exp_rx_data;
  int scen_fd, scan_cnt;

  //-----------------------------------------------------------------------
  //------------------------stimuli driving---------------------------------
  //-----------------------------------------------------------------------

  initial begin
    logic [10:0] burst_data[0:3];
    int v_fd;
    burst_data   = '{11'h5A3, 11'h7EB, 11'h000, 11'h7FF};

    // Keep RX quiet and load reference vectors
    test_phase   = TX_TEST;
    loopback_en  = 1'b0;
    inject_error = 1'b0;
    error_mask   = 15'h0000;
    rx_direct_in = 15'h0000;

    // Auto-detect vectors path (works from both sim/ and GLS/ on any machine)
    v_fd = $fopen("../tb/vectors/tx_golden.hex", "r");
    if (v_fd != 0) begin
      $fclose(v_fd);
      vector_dir = "../tb/vectors";
    end else begin
      v_fd = $fopen("../asic_rtl_and_tb/tb/vectors/tx_golden.hex", "r");
      if (v_fd != 0) begin
        $fclose(v_fd);
        vector_dir = "../asic_rtl_and_tb/tb/vectors";
      end
    end

    load_and_check_vectors(vector_dir);

    // -------------------------------------------------------------------
    // Phase 1, test 1: Reset + idle
    // -------------------------------------------------------------------
    apply_reset();
    for (int i = 0; i < 3; i++) begin
      #(clk_period * 0.4);
      check_tx_output(15'h0000, 1'b0, $sformatf("TX_IDLE_CYC_%0d", i));
      if (i < 2) @(negedge clk);
    end

    // -------------------------------------------------------------------
    // Phase 1, test 2: Single clean packet cycle alignment (11'h5A3)
    // -------------------------------------------------------------------
    //drive Tx_start and Tx_data on the falling edge of clk, then check the DUT outputs after a 40% delay into the next clock cycle to ensure proper timing alignment. 
    $display("");
    $display("==================================================================");
    $display("[%0t] [TX_TEST] STARTING PHASE 1 (VERBOSE CASE LOG)", $time);
    $display("==================================================================");
    $display("[%0t] [TX_TEST] -- Case: NORMAL CLEAN PACKET TRANSMISSION (TX side, payload=5a3) --",
             $time);
    $display("[%0t] [TX_TEST]   Expected HDR=7ebe (11'h7eb), Expected PLD=%04h (11'h5a3)", $time,
             tx_golden_vectors[11'h5A3]);
    // drive the data
    @(negedge clk);
    Tx_start = 1'b1;
    Tx_data  = 11'h5A3;
    #(clk_period * 0.4);
    check_tx_output(15'h0000, 1'b0, "SINGLE_PKT_TRIG");
    $display(
        "[%0t] [TX_TEST]   [TRIG] Tx_start=%b Tx_data=%03h -> Tx_busy=%b (exp 0) Tx_link_out=%04h (exp 0000) [%s]",
        $time, Tx_start, Tx_data, Tx_busy, Tx_link_out,
        format_verdict(Tx_busy === 1'b0 && Tx_link_out === 15'h0000));
    //check header 
    @(negedge clk);
    Tx_start = 1'b0;
    Tx_data  = 11'h000;
    #(clk_period * 0.4);
    check_tx_output(tx_golden_vectors[11'h7EB], 1'b1, "SINGLE_PKT_HDR");
    $display(
        "[%0t] [TX_TEST]   [HDR ] Tx_start=%b Tx_data=%03h -> Tx_busy=%b (exp 1) Tx_link_out=%04h (exp %04h) [%s]",
        $time, Tx_start, Tx_data, Tx_busy, Tx_link_out, tx_golden_vectors[11'h7EB],
        format_verdict(Tx_busy === 1'b1 && Tx_link_out === tx_golden_vectors[11'h7EB]));
    //check payload
    @(negedge clk);
    #(clk_period * 0.4);
    check_tx_output(tx_golden_vectors[11'h5A3], 1'b1, "SINGLE_PKT_PAYLOAD");
    $display(
        "[%0t] [TX_TEST]   [PLD ] Tx_start=%b Tx_data=%03h -> Tx_busy=%b (exp 1) Tx_link_out=%04h (exp %04h) [%s]",
        $time, Tx_start, Tx_data, Tx_busy, Tx_link_out, tx_golden_vectors[11'h5A3],
        format_verdict(Tx_busy === 1'b1 && Tx_link_out === tx_golden_vectors[11'h5A3]));
    //check return back to idle
    @(negedge clk);
    #(clk_period * 0.4);
    check_tx_output(15'h0000, 1'b0, "SINGLE_PKT_RETURN_IDLE");
    $display(
        "[%0t] [TX_TEST]   [IDLE] Tx_start=%b Tx_data=%03h -> Tx_busy=%b (exp 0) Tx_link_out=%04h (exp 0000) [%s]",
        $time, Tx_start, Tx_data, Tx_busy, Tx_link_out,
        format_verdict(Tx_busy === 1'b0 && Tx_link_out === 15'h0000));

    // -------------------------------------------------------------------
    // Phase 1, test 3: Input latching & spurious Tx_start during TX_HDR
    // -------------------------------------------------------------------
    @(negedge clk);
    Tx_start = 1'b1;
    Tx_data  = 11'h5A3;
    #(clk_period * 0.4);
    check_tx_output(15'h0000, 1'b0, "LATCH_TRIG");

    //Tx_data and pulse Tx_start during TX_HDR  must be ignored
    @(negedge clk);
    Tx_start = 1'b1;
    Tx_data  = 11'h7FF;
    #(clk_period * 0.4);
    check_tx_output(tx_golden_vectors[11'h7EB], 1'b1, "LATCH_HDR_NOISE");

    // Drop Tx_start and keep Tx_data again — payload must stay 11'h5A3
    @(negedge clk);
    Tx_start = 1'b0;
    Tx_data  = 11'h123;
    #(clk_period * 0.4);
    check_tx_output(tx_golden_vectors[11'h5A3], 1'b1, "LATCH_PAYLOAD_KEPT");

    @(negedge clk);
    Tx_data = 11'h000;
    #(clk_period * 0.4);
    check_tx_output(15'h0000, 1'b0, "LATCH_RETURN_IDLE");

    // -------------------------------------------------------------------
    // Phase 1, test 4: Back-to-back zero-gap burst (Tx_start pulsed per pkt)
    // -------------------------------------------------------------------
    @(negedge clk);
    Tx_start = 1'b1;
    Tx_data  = burst_data[0];
    #(clk_period * 0.4);
    check_tx_output(15'h0000, 1'b0, "BURST_TRIG");

    for (int i = 0; i < 4; i++) begin
      // TX_HDR: keep Tx_start low here to confirm only TX_PAYLOAD samples it
      @(negedge clk);
      Tx_start = 1'b0;
      Tx_data  = 11'h000;
      #(clk_period * 0.4);
      check_tx_output(tx_golden_vectors[11'h7EB], 1'b1, $sformatf("BURST_HDR_%0d", i));

      // TX_PAYLOAD: queue next packet on the same cycle for zero-gap chaining
      @(negedge clk);
      if (i < 3) begin
        Tx_start = 1'b1;
        Tx_data  = burst_data[i+1];
      end else begin
        Tx_start = 1'b0;
        Tx_data  = 11'h000;
      end
      #(clk_period * 0.4);
      check_tx_output(tx_golden_vectors[burst_data[i]], 1'b1, $sformatf(
                      "BURST_PLD_%0d_%03h", i, burst_data[i]));
    end

    @(negedge clk);
    #(clk_period * 0.4);
    check_tx_output(15'h0000, 1'b0, "BURST_RETURN_IDLE");

    // -------------------------------------------------------------------
    // Phase 1, test 5: Exhaustive 2,048-payload sweep (Tx_start held high)
    // -------------------------------------------------------------------
    // @(negedge clk);
    // Tx_start = 1'b1;
    // Tx_data  = 11'h000;
    // #(clk_period * 0.4);
    // check_tx_output(15'h0000, 1'b0, "SWEEP_TRIG");

    // for (int d = 0; d < 2048; d++) begin
    //   // TX_HDR
    //   @(negedge clk);
    //   #(clk_period * 0.4);
    //   check_tx_output(tx_golden_vectors[11'h7EB], 1'b1, $sformatf("SWEEP_HDR_%03h", d));

    //   // TX_PAYLOAD: stage next payload while current tx_data_reg drives the link
    //   @(negedge clk);
    //   if (d < 2047) begin
    //     Tx_start = 1'b1;
    //     Tx_data  = 11'(d + 1);
    //   end else begin
    //     Tx_start = 1'b0;
    //     Tx_data  = 11'h000;
    //   end
    //   #(clk_period * 0.4);
    //   check_tx_output(tx_golden_vectors[d], 1'b1, $sformatf("SWEEP_PLD_%03h", d));
    // end

    // @(negedge clk);
    // #(clk_period * 0.4);
    // check_tx_output(15'h0000, 1'b0, "SWEEP_RETURN_IDLE");

    // -------------------------------------------------------------------
    // Close Phase 1
    // -------------------------------------------------------------------
    end_phase();

    // -------------------------------------------------------------------
    // Phase 2: RX Isolation (RX_TEST)
    // -------------------------------------------------------------------
    begin : phase2_rx
      logic  [14:0] hdr_err_masks[0:5];
      string        hdr_err_names[0:5];
      logic  [14:0] pld_err_masks[0:5];
      string        pld_err_names[0:5];
      logic  [10:0] pld_test_list[0:1];
      logic  [14:0] drop_word;
      string        drop_label;
      int           num_rand_rx;

      //targeted error masks on header
      hdr_err_masks = '{15'h0001, 15'h0002, 15'h0100, 15'h0003, 15'h0011, 15'h4100};
      hdr_err_names = '{"1b_P0", "1b_P1", "1b_D4", "2b_P0_P1", "2b_P0_D0", "2b_D4_D10"};
      //targeted error masks on payload
      pld_err_masks = '{15'h0001, 15'h0008, 15'h0200, 15'h4000, 15'h0003, 15'h6000};
      pld_err_names = '{"1b_P0", "1b_P3", "1b_D5", "1b_D10", "2b_P0_P1", "2b_D9_D10"};

      pld_test_list = '{11'h000, 11'h7EB};
      num_rand_rx   = 15;

      // Isolate RX0 (keep TX0 idle)
      test_phase    = RX_TEST;
      loopback_en   = 1'b0;
      inject_error  = 1'b0;
      error_mask    = 15'h0000;
      Tx_start      = 1'b0;
      Tx_data       = 11'h000;
      rx_direct_in  = 15'h0000;

      $display("");
      $display("==================================================================");
      $display("[%0t] [RX_TEST] STARTING PHASE 2: RX ISOLATION", $time);
      $display("==================================================================");

      // -----------------------------------------------------------------
      // Item 1: Reset behavior (zero input while rst_n = 0) + idle
      // -----------------------------------------------------------------
      $display("[%0t] [RX_TEST] -- Item 1: Reset & idle behavior --", $time);

      apply_reset(.cycles(2), .rx_in_val(15'h0000), .lb_en_val(1'b0), .release_rst(1'b0));
      #(clk_period * 0.4);
      check_rx_output(1'b0, 1'b0, 11'h000, "RST_ZERO_IN");
      $display("[%0t] [RX_TEST]   rst_n=0, in=0000 -> valid=%b err=%b data=%03h", $time, Rx_valid,
               Rx_error, Rx_data);

      apply_reset();
      for (int i = 0; i < 3; i++) begin
        #(clk_period * 0.4);
        check_rx_output(1'b0, 1'b0, 11'h000, $sformatf("RX_IDLE_CYC_%0d", i));
        if (i < 2) @(negedge clk);
      end
      $display("[%0t] [RX_TEST]   Clean reset released; 3 idle cycles checked.", $time);

      // -----------------------------------------------------------------
      // Item 2: Silent-ignore valid non-header word in RX_WAIT_HDR
      // -----------------------------------------------------------------
      $display("[%0t] [RX_TEST] -- Item 2: Silent-ignore non-header in RX_WAIT_HDR --", $time);

      for (int i = 0; i < 2; i++) begin
        @(negedge clk);
        rx_direct_in = tx_golden_vectors[11'h5A3];
        #(clk_period * 0.4);
        check_rx_output(1'b0, 1'b0, 11'h000, $sformatf("SILENT_IGNORE_%0d", i));
        $display("[%0t] [RX_TEST]   cyc=%0d in=%04h (valid non-hdr) -> valid=%b err=%b data=%03h",
                 $time, i, rx_direct_in, Rx_valid, Rx_error, Rx_data);
      end

      // Recovery clean packet right after silent-ignore
      @(negedge clk);
      rx_direct_in = 15'h7EBE;
      #(clk_period * 0.4);
      check_rx_output(1'b1, 1'b0, 11'h000, "IGNORE_REC_HDR");

      @(negedge clk);
      rx_direct_in = tx_golden_vectors[11'h5A3];
      #(clk_period * 0.4);
      check_rx_output(1'b1, 1'b0, 11'h5A3, "IGNORE_REC_PLD");
      $display("[%0t] [RX_TEST]   Recovery packet after ignore -> valid=%b err=%b data=%03h",
               $time, Rx_valid, Rx_error, Rx_data);

      @(negedge clk);
      rx_direct_in = 15'h0000;
      #(clk_period * 0.4);
      check_rx_output(1'b0, 1'b0, 11'h000, "IGNORE_REC_IDLE");

      // -----------------------------------------------------------------
      // Item 3: Single clean packet (5A3) & all-zero payload (000)
      // -----------------------------------------------------------------
      $display("[%0t] [RX_TEST] -- Item 3: Case: NORMAL CLEAN PACKET TRANSMISSION (5A3 & 000) --",
               $time);

      $display("[%0t] [RX_TEST]   Subtest: Clean packet, payload=5a3 (encoded=%04h), err=none",
               $time, tx_golden_vectors[11'h5A3]);
      @(negedge clk);
      rx_direct_in = 15'h7EBE;
      #(clk_period * 0.4);
      check_rx_output(1'b1, 1'b0, 11'h000, "CLEAN_5A3_HDR");
      $display(
          "[%0t] [RX_TEST]     [HDR ] in=%04h (clean hdr) -> valid=%b (exp 1) err=%b (exp 0) data=%03h (exp 000) [%s]",
          $time, rx_direct_in, Rx_valid, Rx_error, Rx_data,
          format_verdict(Rx_valid === 1'b1 && Rx_error === 1'b0 && Rx_data === 11'h000));

      @(negedge clk);
      rx_direct_in = tx_golden_vectors[11'h5A3];
      #(clk_period * 0.4);
      check_rx_output(1'b1, 1'b0, 11'h5A3, "CLEAN_5A3_PLD");
      $display(
          "[%0t] [RX_TEST]     [PLD ] in=%04h (clean pld) -> valid=%b (exp 1) err=%b (exp 0) data=%03h (exp 5a3) [%s]",
          $time, rx_direct_in, Rx_valid, Rx_error, Rx_data,
          format_verdict(Rx_valid === 1'b1 && Rx_error === 1'b0 && Rx_data === 11'h5A3));

      @(negedge clk);
      rx_direct_in = 15'h0000;
      #(clk_period * 0.4);
      check_rx_output(1'b0, 1'b0, 11'h000, "CLEAN_5A3_IDLE_CLR");
      $display(
          "[%0t] [RX_TEST]     [IDLE] in=%04h (cleared)   -> valid=%b (exp 0) err=%b (exp 0) data=%03h (exp 000) [%s]",
          $time, rx_direct_in, Rx_valid, Rx_error, Rx_data,
          format_verdict(Rx_valid === 1'b0 && Rx_error === 1'b0 && Rx_data === 11'h000));

      // All-zero payload (must not be confused with IDLE)
      $display(
          "[%0t] [RX_TEST]   Subtest: Clean packet, all-zero payload=000 (encoded=%04h), err=none",
          $time, tx_golden_vectors[11'h000]);
      @(negedge clk);
      rx_direct_in = 15'h7EBE;
      #(clk_period * 0.4);
      check_rx_output(1'b1, 1'b0, 11'h000, "CLEAN_000_HDR");
      $display(
          "[%0t] [RX_TEST]     [HDR ] in=%04h (clean hdr) -> valid=%b (exp 1) err=%b (exp 0) data=%03h (exp 000) [%s]",
          $time, rx_direct_in, Rx_valid, Rx_error, Rx_data,
          format_verdict(Rx_valid === 1'b1 && Rx_error === 1'b0 && Rx_data === 11'h000));

      @(negedge clk);
      rx_direct_in = tx_golden_vectors[11'h000];
      #(clk_period * 0.4);
      check_rx_output(1'b1, 1'b0, 11'h000, "CLEAN_000_PLD");
      $display(
          "[%0t] [RX_TEST]     [PLD ] in=%04h (zero pld)  -> valid=%b (exp 1) err=%b (exp 0) data=%03h (exp 000) [%s]",
          $time, rx_direct_in, Rx_valid, Rx_error, Rx_data,
          format_verdict(Rx_valid === 1'b1 && Rx_error === 1'b0 && Rx_data === 11'h000));

      @(negedge clk);
      rx_direct_in = 15'h0000;
      #(clk_period * 0.4);
      check_rx_output(1'b0, 1'b0, 11'h000, "CLEAN_000_IDLE");
      $display(
          "[%0t] [RX_TEST]     [IDLE] in=%04h (cleared)   -> valid=%b (exp 0) err=%b (exp 0) data=%03h (exp 000) [%s]",
          $time, rx_direct_in, Rx_valid, Rx_error, Rx_data,
          format_verdict(Rx_valid === 1'b0 && Rx_error === 1'b0 && Rx_data === 11'h000));

      // -----------------------------------------------------------------
      // Item 4: Payload equals header (7EB) & zero-gap chaining
      // -----------------------------------------------------------------
      $display(
          "[%0t] [RX_TEST] -- Item 4: Case: PAYLOAD == HEADER (7EB) WITHOUT FALSE TRIGGERING --",
          $time);

      $display("[%0t] [RX_TEST]   Subtest: Single packet with payload == header (7eb / 7ebe)",
               $time);
      @(negedge clk);
      rx_direct_in = 15'h7EBE;
      #(clk_period * 0.4);
      check_rx_output(1'b1, 1'b0, 11'h000, "HDR_AS_PLD_HDR");
      $display(
          "[%0t] [RX_TEST]     [HDR ] in=%04h (real hdr)   -> valid=%b (exp 1) err=%b (exp 0) data=%03h (exp 000) [%s]",
          $time, rx_direct_in, Rx_valid, Rx_error, Rx_data,
          format_verdict(Rx_valid === 1'b1 && Rx_error === 1'b0 && Rx_data === 11'h000));

      @(negedge clk);
      rx_direct_in = 15'h7EBE;
      #(clk_period * 0.4);
      check_rx_output(1'b1, 1'b0, 11'h7EB, "HDR_AS_PLD_PLD");
      $display(
          "[%0t] [RX_TEST]     [PLD ] in=%04h (== header)  -> valid=%b (exp 1) err=%b (exp 0) data=%03h (exp 7eb) [no false hdr] [%s]",
          $time, rx_direct_in, Rx_valid, Rx_error, Rx_data,
          format_verdict(Rx_valid === 1'b1 && Rx_error === 1'b0 && Rx_data === 11'h7EB));

      @(negedge clk);
      rx_direct_in = 15'h0000;
      #(clk_period * 0.4);
      check_rx_output(1'b0, 1'b0, 11'h000, "HDR_AS_PLD_IDLE");
      $display(
          "[%0t] [RX_TEST]     [IDLE] in=%04h (RX_WAIT_HDR)-> valid=%b (exp 0) err=%b (exp 0) data=%03h (exp 000) [%s]",
          $time, rx_direct_in, Rx_valid, Rx_error, Rx_data,
          format_verdict(Rx_valid === 1'b0 && Rx_error === 1'b0 && Rx_data === 11'h000));

      // Back-to-back: 7EB followed immediately by 31C
      $display(
          "[%0t] [RX_TEST]   Subtest: Zero-gap back-to-back [pkt1: pld=7eb == hdr] -> [pkt2: pld=31c]",
          $time);
      @(negedge clk);
      rx_direct_in = 15'h7EBE;
      #(clk_period * 0.4);
      check_rx_output(1'b1, 1'b0, 11'h000, "B2B_PKT1_HDR");
      $display(
          "[%0t] [RX_TEST]     [P1_HDR] in=%04h (pkt1 hdr)    -> valid=%b (exp 1) err=%b (exp 0) data=%03h (exp 000) [%s]",
          $time, rx_direct_in, Rx_valid, Rx_error, Rx_data,
          format_verdict(Rx_valid === 1'b1 && Rx_error === 1'b0 && Rx_data === 11'h000));

      @(negedge clk);
      rx_direct_in = 15'h7EBE;
      #(clk_period * 0.4);
      check_rx_output(1'b1, 1'b0, 11'h7EB, "B2B_PKT1_PLD");
      $display(
          "[%0t] [RX_TEST]     [P1_PLD] in=%04h (== hdr 7eb)  -> valid=%b (exp 1) err=%b (exp 0) data=%03h (exp 7eb) [no false hdr] [%s]",
          $time, rx_direct_in, Rx_valid, Rx_error, Rx_data,
          format_verdict(Rx_valid === 1'b1 && Rx_error === 1'b0 && Rx_data === 11'h7EB));

      @(negedge clk);
      rx_direct_in = 15'h7EBE;
      #(clk_period * 0.4);
      check_rx_output(1'b1, 1'b0, 11'h000, "B2B_PKT2_HDR");
      $display(
          "[%0t] [RX_TEST]     [P2_HDR] in=%04h (pkt2 hdr)    -> valid=%b (exp 1) err=%b (exp 0) data=%03h (exp 000) [framing intact] [%s]",
          $time, rx_direct_in, Rx_valid, Rx_error, Rx_data,
          format_verdict(Rx_valid === 1'b1 && Rx_error === 1'b0 && Rx_data === 11'h000));

      @(negedge clk);
      rx_direct_in = tx_golden_vectors[11'h31C];
      #(clk_period * 0.4);
      check_rx_output(1'b1, 1'b0, 11'h31C, "B2B_PKT2_PLD");
      $display(
          "[%0t] [RX_TEST]     [P2_PLD] in=%04h (pkt2 pld 31c)-> valid=%b (exp 1) err=%b (exp 0) data=%03h (exp 31c) [%s]",
          $time, rx_direct_in, Rx_valid, Rx_error, Rx_data,
          format_verdict(Rx_valid === 1'b1 && Rx_error === 1'b0 && Rx_data === 11'h31C));

      @(negedge clk);
      rx_direct_in = 15'h0000;
      #(clk_period * 0.4);
      check_rx_output(1'b0, 1'b0, 11'h000, "B2B_IDLE");
      $display(
          "[%0t] [RX_TEST]     [IDLE  ] in=%04h (cleared)     -> valid=%b (exp 0) err=%b (exp 0) data=%03h (exp 000) [%s]",
          $time, rx_direct_in, Rx_valid, Rx_error, Rx_data,
          format_verdict(Rx_valid === 1'b0 && Rx_error === 1'b0 && Rx_data === 11'h000));

      // -----------------------------------------------------------------
      // Item 5: Directed 1-bit & 2-bit header errors + RX_DROP_PAYLOAD
      // -----------------------------------------------------------------
      $display(
          "[%0t] [RX_TEST] -- Item 5: Cases: 1-BIT & 2-BIT HEADER ERRORS (6 masks) + Drop Payload --",
          $time);

      for (int i = 0; i < 6; i++) begin
        string hdr_case_tag;
        hdr_case_tag = ($countones(hdr_err_masks[i]) == 1) ? "1-BIT ERROR IN HEADER" :
                       ($countones(hdr_err_masks[i]) == 2) ? "2-BIT ERROR IN HEADER" :
                                                             "MULTI-BIT ERROR IN HEADER";
        case (i % 3)
          0: begin
            drop_word  = tx_golden_vectors[11'h5A3];
            drop_label = "CLEAN_5A3";
          end
          1: begin
            drop_word  = tx_golden_vectors[11'h5A3] ^ 15'h0001;
            drop_label = "CORR_5A3";
          end
          default: begin
            drop_word  = 15'h7EBE;
            drop_label = "HDR_7EBE";
          end
        endcase

        $display(
            "[%0t] [RX_TEST]   HDR_ERR[%0d] %s | label=%s | mask=%04h | flipped=%s | clean=7ebe -> corrupt=%04h",
            $time, i, hdr_case_tag, hdr_err_names[i], hdr_err_masks[i],
            format_err_bits(hdr_err_masks[i]), 15'h7EBE ^ hdr_err_masks[i]);

        @(negedge clk);
        rx_direct_in = 15'h7EBE ^ hdr_err_masks[i];
        #(clk_period * 0.4);
        check_rx_output(1'b0, 1'b1, 11'h000, $sformatf("HDR_ERR_%s", hdr_err_names[i]));
        $display(
            "[%0t] [RX_TEST]     [HDR ] in=%04h -> valid=%b (exp 0) err=%b (exp 1) data=%03h (exp 000) [error flagged, next=DROP] [%s]",
            $time, rx_direct_in, Rx_valid, Rx_error, Rx_data,
            format_verdict(Rx_valid === 1'b0 && Rx_error === 1'b1 && Rx_data === 11'h000));

        @(negedge clk);
        rx_direct_in = drop_word;
        #(clk_period * 0.4);
        check_rx_output(1'b0, 1'b0, 11'h000, $sformatf("DROP_%s_%s", hdr_err_names[i], drop_label));
        $display(
            "[%0t] [RX_TEST]     [DROP] in=%04h (%-9s) -> valid=%b (exp 0) err=%b (exp 0) data=%03h (exp 000) [swallowed] [%s]",
            $time, drop_word, drop_label, Rx_valid, Rx_error, Rx_data,
            format_verdict(Rx_valid === 1'b0 && Rx_error === 1'b0 && Rx_data === 11'h000));
      end

      // Recovery packet after dropped header+7EBE
      @(negedge clk);
      rx_direct_in = 15'h7EBE;
      #(clk_period * 0.4);
      check_rx_output(1'b1, 1'b0, 11'h000, "HDR_ERR_REC_HDR");

      @(negedge clk);
      rx_direct_in = tx_golden_vectors[11'h2B5];
      #(clk_period * 0.4);
      check_rx_output(1'b1, 1'b0, 11'h2B5, "HDR_ERR_REC_PLD");
      $display(
          "[%0t] [RX_TEST]   Recovery [2B5] after header-error drops -> valid=%b (exp 1) err=%b (exp 0) data=%03h (exp 2b5) [%s]",
          $time, Rx_valid, Rx_error, Rx_data,
          format_verdict(Rx_valid === 1'b1 && Rx_error === 1'b0 && Rx_data === 11'h2B5));

      @(negedge clk);
      rx_direct_in = 15'h0000;
      #(clk_period * 0.4);
      check_rx_output(1'b0, 1'b0, 11'h000, "HDR_ERR_REC_IDLE");

      // -----------------------------------------------------------------
      // Item 6: Directed 1-bit & 2-bit payload errors (6 masks x 2 ploads)
      // -----------------------------------------------------------------
      $display(
          "[%0t] [RX_TEST] -- Item 6: Cases: 1-BIT & 2-BIT PAYLOAD ERRORS (6 masks x 2 payloads) --",
          $time);

      for (int p = 0; p < 2; p++) begin
        for (int i = 0; i < 6; i++) begin
          string pld_case_tag;
          pld_case_tag = ($countones(pld_err_masks[i]) == 1) ? "1-BIT ERROR IN PAYLOAD" :
                         ($countones(pld_err_masks[i]) == 2) ? "2-BIT ERROR IN PAYLOAD" :
                                                               "MULTI-BIT ERROR IN PAYLOAD";
          $display(
              "[%0t] [RX_TEST]   PLD_ERR %s | pld=%03h (clean=%04h) | label=%s | mask=%04h | flipped=%s | corrupt=%04h",
              $time, pld_case_tag, pld_test_list[p], tx_golden_vectors[pld_test_list[p]],
              pld_err_names[i], pld_err_masks[i], format_err_bits(pld_err_masks[i]),
              tx_golden_vectors[pld_test_list[p]] ^ pld_err_masks[i]);

          @(negedge clk);
          rx_direct_in = 15'h7EBE;
          #(clk_period * 0.4);
          check_rx_output(1'b1, 1'b0, 11'h000, $sformatf(
                          "PLD_ERR_HDR_%03h_%s", pld_test_list[p], pld_err_names[i]));
          $display(
              "[%0t] [RX_TEST]     [HDR ] in=%04h (clean hdr) -> valid=%b (exp 1) err=%b (exp 0) data=%03h (exp 000) [%s]",
              $time, rx_direct_in, Rx_valid, Rx_error, Rx_data,
              format_verdict(Rx_valid === 1'b1 && Rx_error === 1'b0 && Rx_data === 11'h000));

          @(negedge clk);
          rx_direct_in = tx_golden_vectors[pld_test_list[p]] ^ pld_err_masks[i];
          #(clk_period * 0.4);
          check_rx_output(1'b0, 1'b1, 11'h000, $sformatf(
                          "PLD_ERR_%03h_%s", pld_test_list[p], pld_err_names[i]));
          $display(
              "[%0t] [RX_TEST]     [PLD ] in=%04h (corrupted) -> valid=%b (exp 0) err=%b (exp 1) data=%03h (exp 000) [%s]",
              $time, rx_direct_in, Rx_valid, Rx_error, Rx_data,
              format_verdict(Rx_valid === 1'b0 && Rx_error === 1'b1 && Rx_data === 11'h000));
        end
      end

      @(negedge clk);
      rx_direct_in = 15'h0000;
      #(clk_period * 0.4);
      check_rx_output(1'b0, 1'b0, 11'h000, "PLD_ERR_END_IDLE");

      // -----------------------------------------------------------------
      // Item 7: Randomized RX sequence (draws masks from all 120 entries)
      // -----------------------------------------------------------------
      $display("[%0t] [RX_TEST] -- Item 7: Randomized RX Sequence (%0d packets) --", $time,
               num_rand_rx);

      for (int i = 0; i < num_rand_rx; i++) begin
        logic [10:0] rand_pld, non_hdr;
        logic [14:0] h_mask, p_mask;
        int err_mode, idle_gap;
        string mode_str;
        logic exp_p_v, exp_p_e;
        logic [10:0] exp_p_d;

        rand_pld = 11'($urandom_range(0, 2047));
        err_mode = $urandom_range(0, 3);
        idle_gap = $urandom_range(0, 2);

        case (err_mode)
          0: begin
            h_mask   = 15'h0000;
            p_mask   = 15'h0000;
            mode_str = "CLEAN   ";
          end
          1: begin
            h_mask   = error_mask_vectors[$urandom_range(0, 119)];
            p_mask   = 15'h0000;
            mode_str = "HDR_ERR ";
          end
          2: begin
            h_mask   = 15'h0000;
            p_mask   = error_mask_vectors[$urandom_range(0, 119)];
            mode_str = "PLD_ERR ";
          end
          default: begin
            h_mask   = error_mask_vectors[$urandom_range(0, 119)];
            p_mask   = error_mask_vectors[$urandom_range(0, 119)];
            mode_str = "BOTH_ERR";
          end
        endcase

        // Word 0 (Header)
        @(negedge clk);
        rx_direct_in = 15'h7EBE ^ h_mask;
        #(clk_period * 0.4);
        if (h_mask == 15'h0000)
          check_rx_output(1'b1, 1'b0, 11'h000, $sformatf("RAND_RX_HDR_%0d", i));
        else check_rx_output(1'b0, 1'b1, 11'h000, $sformatf("RAND_RX_HDR_%0d", i));

        // Word 1 (Payload or Dropped Payload)
        if (h_mask != 15'h0000) begin
          exp_p_v = 1'b0;
          exp_p_e = 1'b0;
          exp_p_d = 11'h000;
        end else if (p_mask != 15'h0000) begin
          exp_p_v = 1'b0;
          exp_p_e = 1'b1;
          exp_p_d = 11'h000;
        end else begin
          exp_p_v = 1'b1;
          exp_p_e = 1'b0;
          exp_p_d = rand_pld;
        end

        @(negedge clk);
        rx_direct_in = tx_golden_vectors[rand_pld] ^ p_mask;
        #(clk_period * 0.4);
        check_rx_output(exp_p_v, exp_p_e, exp_p_d, $sformatf("RAND_RX_PLD_%0d", i));

        $display(
            "[%0t] [RX_TEST]   RAND[%02d] %s pld=%03h h_mask=%04h p_mask=%04h gap=%0d -> w1(v=%b e=%b d=%03h)",
            $time, i, mode_str, rand_pld, h_mask, p_mask, idle_gap, Rx_valid, Rx_error, Rx_data);

        // Optional idle gap (50% chance of inserting a valid non-header word)
        for (int g = 0; g < idle_gap; g++) begin
          @(negedge clk);
          if ($urandom_range(0, 1) == 1) begin
            non_hdr = 11'($urandom_range(0, 2047));
            if (non_hdr == 11'h7EB) non_hdr = 11'h5A3;
            rx_direct_in = tx_golden_vectors[non_hdr];
          end else begin
            rx_direct_in = 15'h0000;
          end
          #(clk_period * 0.4);
          check_rx_output(1'b0, 1'b0, 11'h000, $sformatf("RAND_RX_GAP_%0d_%0d", i, g));
        end
      end

      @(negedge clk);
      rx_direct_in = 15'h0000;
      #(clk_period * 0.4);
    end

    end_phase();

    // -------------------------------------------------------------------
    // Phase 3: Top-Level Loopback (TOP_TEST)
    // -------------------------------------------------------------------
    begin : phase3_top
      // Local buffers populated once from top_scenarios.hex (reused in Pass 2)
      logic  [10:0] scen_payload    [$];
      logic  [14:0] scen_hdr_err    [$];
      logic  [14:0] scen_pld_err    [$];
      logic         scen_exp_hdr_err[$];
      logic         scen_exp_pld_err[$];
      logic  [10:0] scen_exp_rx_data[$];
      int           num_scen;
      string        scen_path;

      logic exp_w0_v, exp_w0_e;
      logic exp_w1_v, exp_w1_e;
      logic [10:0] exp_w1_d;
      logic got_w0_v, got_w0_e;
      string        outcome_str;

      //automation insertion
      int           dump_fd;
      logic  [14:0] got_w0_tx;

      // Enable TX -> XOR injector -> RX loopback
      test_phase   = TOP_TEST;
      loopback_en  = 1'b1;
      inject_error = 1'b0;
      error_mask   = 15'h0000;
      rx_direct_in = 15'h0000;

      $display("");
      $display("==================================================================");
      $display("[%0t] [TOP_TEST] STARTING PHASE 3: TOP-LEVEL LOOPBACK", $time);
      $display("==================================================================");

      // -----------------------------------------------------------------
      // Item 1: Load top_scenarios.hex & synchronized loopback reset
      // -----------------------------------------------------------------
      scen_path = $sformatf("%s/top_scenarios.hex", vector_dir);
      scen_fd   = $fopen(scen_path, "r");
      if (scen_fd == 0) $fatal(1, "[TOP_TEST] Failed to open scenario file: %s", scen_path);

      scan_cnt = $fscanf(
          scen_fd,
          "%h %h %h %d %d %h",
          payload,
          hdr_err,
          pld_err,
          exp_hdr_err,
          exp_pld_err,
          exp_rx_data
      );
      while (scan_cnt == 6) begin
        scen_payload.push_back(payload);
        scen_hdr_err.push_back(hdr_err);
        scen_pld_err.push_back(pld_err);
        scen_exp_hdr_err.push_back(exp_hdr_err);
        scen_exp_pld_err.push_back(exp_pld_err);
        scen_exp_rx_data.push_back(exp_rx_data);

        scan_cnt = $fscanf(
            scen_fd,
            "%h %h %h %d %d %h",
            payload,
            hdr_err,
            pld_err,
            exp_hdr_err,
            exp_pld_err,
            exp_rx_data
        );
      end
      $fclose(scen_fd);

      num_scen = scen_payload.size();
      if (num_scen == 0) $fatal(1, "[TOP_TEST] No valid rows parsed from %s", scen_path);
      if (num_scen != 13)
        $display("[%0t] [TOP_TEST] Note: parsed %0d rows (expected 13).", $time, num_scen);
      else
        $display(
            "[%0t] [TOP_TEST] Loaded %0d directed scenarios from %s.", $time, num_scen, scen_path
        );

      $display("[%0t] [TOP_TEST] -- Item 1: Synchronized loopback reset & idle --", $time);
      apply_reset(.cycles(2), .lb_en_val(1'b1));
      for (int i = 0; i < 2; i++) begin
        #(clk_period * 0.4);
        check_tx_output(15'h0000, 1'b0, $sformatf("TOP_IDLE_%0d", i));
        check_rx_output(1'b0, 1'b0, 11'h000, $sformatf("TOP_IDLE_%0d", i));
        if (i < 1) @(negedge clk);
      end

      //automation insertion
      dump_fd = $fopen("rtl_top_dump.hex", "w");  // written inside ASIC_Project/sim/
      if (dump_fd == 0) $fatal(1, "[TOP_TEST] Cannot open rtl_top_dump.hex for writing");

      // -----------------------------------------------------------------
      // Item 2: Pass 1 — top_scenarios.hex with 1-cycle idle gaps
      // -----------------------------------------------------------------
      $display("[%0t] [TOP_TEST] -- Item 2: Pass 1 (%0d scenarios, idle gap between packets) --",
               $time, num_scen);

      for (int i = 0; i < num_scen; i++) begin
        string scen_case_tag, w1_note;
        logic  w0_ok, w1_ok, idle_ok;
        logic  got_w1_v, got_w1_e;
        logic  [10:0] got_w1_d;
        scen_case_tag = classify_top_scenario(scen_payload[i], scen_hdr_err[i], scen_pld_err[i]);

        if (scen_exp_hdr_err[i] === 1'b1) begin
          exp_w0_v    = 1'b0;
          exp_w0_e    = 1'b1;
          exp_w1_v    = 1'b0;
          exp_w1_e    = 1'b0;
          exp_w1_d    = 11'h000;
          outcome_str = "HDR_ERR_DROP";
          w1_note     = " [swallowed after bad hdr]";
        end else if (scen_exp_pld_err[i] === 1'b1) begin
          exp_w0_v    = 1'b1;
          exp_w0_e    = 1'b0;
          exp_w1_v    = 1'b0;
          exp_w1_e    = 1'b1;
          exp_w1_d    = 11'h000;
          outcome_str = "PLD_ERR     ";
          w1_note     = "";
        end else begin
          exp_w0_v    = 1'b1;
          exp_w0_e    = 1'b0;
          exp_w1_v    = 1'b1;
          exp_w1_e    = 1'b0;
          exp_w1_d    = scen_exp_rx_data[i];
          outcome_str = "CLEAN_OK    ";
          w1_note     = (scen_payload[i] === 11'h7EB) ? " [payload==hdr, no false hdr]" : "";
        end

        $display("  ----------------------------------------------------------------");
        $display("[%0t] [TOP_TEST] P1[%02d] CASE: %s", $time, i, scen_case_tag);
        $display("[%0t] [TOP_TEST]   tx_payload=%03h (encoded=%04h) | hdr_encoded=%04h", $time,
                 scen_payload[i], tx_golden_vectors[scen_payload[i]], tx_golden_vectors[11'h7EB]);
        $display("[%0t] [TOP_TEST]   hdr_err_mask=%04h (%s) | pld_err_mask=%04h (%s)", $time,
                 scen_hdr_err[i], format_err_bits(scen_hdr_err[i]), scen_pld_err[i],
                 format_err_bits(scen_pld_err[i]));

        // Trigger cycle (TX_IDLE)
        @(negedge clk);
        Tx_start     = 1'b1;
        Tx_data      = scen_payload[i];
        inject_error = 1'b0;
        error_mask   = 15'h0000;
        #(clk_period * 0.4);
        check_tx_output(15'h0000, 1'b0, $sformatf("P1_S%02d_TRIG", i));
        check_rx_output(1'b0, 1'b0, 11'h000, $sformatf("P1_S%02d_TRIG", i));
        $display(
            "[%0t] [TOP_TEST]     [TRIG] Tx_start=%b Tx_data=%03h | Tx_busy=%b Tx_link=%04h | Rx_in=%04h -> v=%b e=%b d=%03h",
            $time, Tx_start, Tx_data, Tx_busy, Tx_link_out, Rx_link_in, Rx_valid, Rx_error,
            Rx_data);

        // Word 0 (TX_HDR)
        @(negedge clk);
        Tx_start     = 1'b0;
        Tx_data      = 11'h000;
        inject_error = (scen_hdr_err[i] !== 15'h0000);
        error_mask   = scen_hdr_err[i];
        #(clk_period * 0.4);
        check_tx_output(tx_golden_vectors[11'h7EB], 1'b1, $sformatf("P1_S%02d_HDR", i));
        check_rx_output(exp_w0_v, exp_w0_e, 11'h000, $sformatf("P1_S%02d_HDR", i));
        w0_ok = (Tx_link_out === tx_golden_vectors[11'h7EB]) && (Tx_busy === 1'b1) &&
                (Rx_valid === exp_w0_v) && (Rx_error === exp_w0_e) && (Rx_data === 11'h000);
        $display(
            "[%0t] [TOP_TEST]     [W0:HDR] Tx_busy=%b Tx_link=%04h (exp %04h) | Rx_in=%04h (inj=%b mask=%04h) -> v=%b(exp %b) e=%b(exp %b) d=%03h(exp 000) [%s]",
            $time, Tx_busy, Tx_link_out, tx_golden_vectors[11'h7EB], Rx_link_in, inject_error,
            error_mask, Rx_valid, exp_w0_v, Rx_error, exp_w0_e, Rx_data, format_verdict(w0_ok));

        //automation insertion
        got_w0_tx = Tx_link_out;

        got_w0_v  = Rx_valid;
        got_w0_e  = Rx_error;

        // Word 1 (TX_PAYLOAD)
        @(negedge clk);
        inject_error = (scen_pld_err[i] !== 15'h0000);
        error_mask   = scen_pld_err[i];
        #(clk_period * 0.4);
        check_tx_output(tx_golden_vectors[scen_payload[i]], 1'b1, $sformatf("P1_S%02d_PLD", i));
        check_rx_output(exp_w1_v, exp_w1_e, exp_w1_d, $sformatf("P1_S%02d_PLD", i));
        got_w1_v = Rx_valid;
        got_w1_e = Rx_error;
        got_w1_d = Rx_data;
        w1_ok = (Tx_link_out === tx_golden_vectors[scen_payload[i]]) && (Tx_busy === 1'b1) &&
                (Rx_valid === exp_w1_v) && (Rx_error === exp_w1_e) && (Rx_data === exp_w1_d);
        $display(
            "[%0t] [TOP_TEST]     [W1:PLD] Tx_busy=%b Tx_link=%04h (exp %04h) | Rx_in=%04h (inj=%b mask=%04h) -> v=%b(exp %b) e=%b(exp %b) d=%03h(exp %03h) [%s]%s",
            $time, Tx_busy, Tx_link_out, tx_golden_vectors[scen_payload[i]], Rx_link_in,
            inject_error, error_mask, Rx_valid, exp_w1_v, Rx_error, exp_w1_e, Rx_data, exp_w1_d,
            format_verdict(w1_ok), w1_note);

        //automation insertion
        $fwrite(dump_fd, "%03h %04h %04h %04h %04h %0b %0b %0b %0b %03h\n", scen_payload[i],
                scen_hdr_err[i], scen_pld_err[i], got_w0_tx, Tx_link_out, got_w0_v, got_w0_e,
                Rx_valid, Rx_error, Rx_data);

        // Idle gap (must clear mask before sampling TX_IDLE)
        @(negedge clk);
        inject_error = 1'b0;
        error_mask   = 15'h0000;
        #(clk_period * 0.4);
        check_tx_output(15'h0000, 1'b0, $sformatf("P1_S%02d_IDLE", i));
        check_rx_output(1'b0, 1'b0, 11'h000, $sformatf("P1_S%02d_IDLE", i));
        idle_ok = (Tx_busy === 1'b0) && (Tx_link_out === 15'h0000) && (Rx_valid === 1'b0) &&
                  (Rx_error === 1'b0) && (Rx_data === 11'h000);
        $display(
            "[%0t] [TOP_TEST]     [IDLE  ] Tx_busy=%b Tx_link=%04h | Rx_in=%04h -> v=%b e=%b d=%03h [%s]",
            $time, Tx_busy, Tx_link_out, Rx_link_in, Rx_valid, Rx_error, Rx_data,
            format_verdict(idle_ok));
        $display(
            "[%0t] [TOP_TEST]   P1[%02d] %s pld=%03h h_err=%04h p_err=%04h -> w0(v=%b e=%b) w1(v=%b e=%b d=%03h) [%s]",
            $time, i, outcome_str, scen_payload[i], scen_hdr_err[i], scen_pld_err[i], got_w0_v,
            got_w0_e, got_w1_v, got_w1_e, got_w1_d, format_verdict(w0_ok && w1_ok && idle_ok));
      end
      //automation insertion
      $fclose(dump_fd);

      // -----------------------------------------------------------------
      // Item 3: Pass 2 — Back-to-back zero-gap streaming of all scenarios
      // -----------------------------------------------------------------
      $display("[%0t] [TOP_TEST] -- Item 3: Pass 2 (%0d scenarios, zero-gap back-to-back) --",
               $time, num_scen);

      // Trigger scenario 0 from TX_IDLE
      @(negedge clk);
      Tx_start     = 1'b1;
      Tx_data      = scen_payload[0];
      inject_error = 1'b0;
      error_mask   = 15'h0000;
      #(clk_period * 0.4);
      check_tx_output(15'h0000, 1'b0, "P2_S00_TRIG");
      check_rx_output(1'b0, 1'b0, 11'h000, "P2_S00_TRIG");

      for (int i = 0; i < num_scen; i++) begin
        string scen_case_tag, w1_note;
        logic  w0_ok, w1_ok;
        scen_case_tag = classify_top_scenario(scen_payload[i], scen_hdr_err[i], scen_pld_err[i]);

        if (scen_exp_hdr_err[i] === 1'b1) begin
          exp_w0_v    = 1'b0;
          exp_w0_e    = 1'b1;
          exp_w1_v    = 1'b0;
          exp_w1_e    = 1'b0;
          exp_w1_d    = 11'h000;
          outcome_str = "HDR_ERR_DROP";
          w1_note     = " [swallowed after bad hdr]";
        end else if (scen_exp_pld_err[i] === 1'b1) begin
          exp_w0_v    = 1'b1;
          exp_w0_e    = 1'b0;
          exp_w1_v    = 1'b0;
          exp_w1_e    = 1'b1;
          exp_w1_d    = 11'h000;
          outcome_str = "PLD_ERR     ";
          w1_note     = "";
        end else begin
          exp_w0_v    = 1'b1;
          exp_w0_e    = 1'b0;
          exp_w1_v    = 1'b1;
          exp_w1_e    = 1'b0;
          exp_w1_d    = scen_exp_rx_data[i];
          outcome_str = "CLEAN_OK    ";
          w1_note     = (scen_payload[i] === 11'h7EB) ? " [payload==hdr, no false hdr]" : "";
        end

        $display("  ----------------------------------------------------------------");
        $display("[%0t] [TOP_TEST] P2[%02d] (ZERO-GAP B2B) CASE: %s", $time, i, scen_case_tag);
        $display("[%0t] [TOP_TEST]   tx_payload=%03h (encoded=%04h) | h_mask=%04h (%s) | p_mask=%04h (%s)",
                 $time, scen_payload[i], tx_golden_vectors[scen_payload[i]], scen_hdr_err[i],
                 format_err_bits(scen_hdr_err[i]), scen_pld_err[i],
                 format_err_bits(scen_pld_err[i]));

        // Word 0 (TX_HDR): drop Tx_start here (only TX_PAYLOAD latches next pkt)
        @(negedge clk);
        Tx_start     = 1'b0;
        Tx_data      = 11'h000;
        inject_error = (scen_hdr_err[i] !== 15'h0000);
        error_mask   = scen_hdr_err[i];
        #(clk_period * 0.4);
        check_tx_output(tx_golden_vectors[11'h7EB], 1'b1, $sformatf("P2_S%02d_HDR", i));
        check_rx_output(exp_w0_v, exp_w0_e, 11'h000, $sformatf("P2_S%02d_HDR", i));
        got_w0_v = Rx_valid;
        got_w0_e = Rx_error;
        w0_ok = (Tx_link_out === tx_golden_vectors[11'h7EB]) && (Tx_busy === 1'b1) &&
                (Rx_valid === exp_w0_v) && (Rx_error === exp_w0_e) && (Rx_data === 11'h000);
        $display(
            "[%0t] [TOP_TEST]     [W0:HDR] Tx_busy=%b Tx_link=%04h (exp %04h) | Rx_in=%04h (inj=%b mask=%04h) -> v=%b(exp %b) e=%b(exp %b) d=%03h(exp 000) [%s]",
            $time, Tx_busy, Tx_link_out, tx_golden_vectors[11'h7EB], Rx_link_in, inject_error,
            error_mask, Rx_valid, exp_w0_v, Rx_error, exp_w0_e, Rx_data, format_verdict(w0_ok));

        // Word 1 (TX_PAYLOAD): queue next scenario directly for zero-gap chaining
        @(negedge clk);
        if (i < num_scen - 1) begin
          Tx_start = 1'b1;
          Tx_data  = scen_payload[i+1];
        end else begin
          Tx_start = 1'b0;
          Tx_data  = 11'h000;
        end
        inject_error = (scen_pld_err[i] !== 15'h0000);
        error_mask   = scen_pld_err[i];
        #(clk_period * 0.4);
        check_tx_output(tx_golden_vectors[scen_payload[i]], 1'b1, $sformatf("P2_S%02d_PLD", i));
        check_rx_output(exp_w1_v, exp_w1_e, exp_w1_d, $sformatf("P2_S%02d_PLD", i));
        w1_ok = (Tx_link_out === tx_golden_vectors[scen_payload[i]]) && (Tx_busy === 1'b1) &&
                (Rx_valid === exp_w1_v) && (Rx_error === exp_w1_e) && (Rx_data === exp_w1_d);
        $display(
            "[%0t] [TOP_TEST]     [W1:PLD] Tx_busy=%b Tx_link=%04h (exp %04h) | Rx_in=%04h (inj=%b mask=%04h) -> v=%b(exp %b) e=%b(exp %b) d=%03h(exp %03h) [%s]%s",
            $time, Tx_busy, Tx_link_out, tx_golden_vectors[scen_payload[i]], Rx_link_in,
            inject_error, error_mask, Rx_valid, exp_w1_v, Rx_error, exp_w1_e, Rx_data, exp_w1_d,
            format_verdict(w1_ok), w1_note);

        $display(
            "[%0t] [TOP_TEST]   P2[%02d] %s pld=%03h h_err=%04h p_err=%04h -> w0(v=%b e=%b) w1(v=%b e=%b d=%03h) [%s]",
            $time, i, outcome_str, scen_payload[i], scen_hdr_err[i], scen_pld_err[i], got_w0_v,
            got_w0_e, Rx_valid, Rx_error, Rx_data, format_verdict(w0_ok && w1_ok));
      end

      // Trailing idle after Pass 2
      @(negedge clk);
      Tx_start     = 1'b0;
      Tx_data      = 11'h000;
      inject_error = 1'b0;
      error_mask   = 15'h0000;
      #(clk_period * 0.4);
      check_tx_output(15'h0000, 1'b0, "P2_END_IDLE");
      check_rx_output(1'b0, 1'b0, 11'h000, "P2_END_IDLE");

      // -----------------------------------------------------------------
      // Item 4: Both header & payload corrupted + clean recovery (3C5)
      // -----------------------------------------------------------------
      $display("[%0t] [TOP_TEST] -- Item 4: Both-words corrupted + zero-gap recovery (3C5) --",
               $time);

      @(negedge clk);
      Tx_start     = 1'b1;
      Tx_data      = 11'h5A3;
      inject_error = 1'b0;
      error_mask   = 15'h0000;
      #(clk_period * 0.4);
      check_tx_output(15'h0000, 1'b0, "BOTH_ERR_TRIG");
      check_rx_output(1'b0, 1'b0, 11'h000, "BOTH_ERR_TRIG");

      // Word 0: flip P0 (0001) on header
      @(negedge clk);
      Tx_start     = 1'b0;
      Tx_data      = 11'h000;
      inject_error = 1'b1;
      error_mask   = 15'h0001;
      #(clk_period * 0.4);
      check_tx_output(tx_golden_vectors[11'h7EB], 1'b1, "BOTH_ERR_HDR");
      check_rx_output(1'b0, 1'b1, 11'h000, "BOTH_ERR_HDR");

      // Word 1: flip D5 (0200) on payload while queueing clean 3C5
      @(negedge clk);
      Tx_start     = 1'b1;
      Tx_data      = 11'h3C5;
      inject_error = 1'b1;
      error_mask   = 15'h0200;
      #(clk_period * 0.4);
      check_tx_output(tx_golden_vectors[11'h5A3], 1'b1, "BOTH_ERR_PLD_DROP");
      check_rx_output(1'b0, 1'b0, 11'h000, "BOTH_ERR_PLD_DROP");
      $display("[%0t] [TOP_TEST]   BOTH_ERR w1 (p_mask=0200) dropped -> v=%b e=%b d=%03h", $time,
               Rx_valid, Rx_error, Rx_data);

      // Recovery Word 0 (clean)
      @(negedge clk);
      Tx_start     = 1'b0;
      Tx_data      = 11'h000;
      inject_error = 1'b0;
      error_mask   = 15'h0000;
      #(clk_period * 0.4);
      check_tx_output(tx_golden_vectors[11'h7EB], 1'b1, "BOTH_REC_HDR");
      check_rx_output(1'b1, 1'b0, 11'h000, "BOTH_REC_HDR");

      // Recovery Word 1 (clean 3C5)
      @(negedge clk);
      #(clk_period * 0.4);
      check_tx_output(tx_golden_vectors[11'h3C5], 1'b1, "BOTH_REC_PLD");
      check_rx_output(1'b1, 1'b0, 11'h3C5, "BOTH_REC_PLD");
      $display("[%0t] [TOP_TEST]   Recovery [3C5] -> v=%b e=%b d=%03h", $time, Rx_valid, Rx_error,
               Rx_data);

      @(negedge clk);
      #(clk_period * 0.4);
      check_tx_output(15'h0000, 1'b0, "BOTH_REC_IDLE");
      check_rx_output(1'b0, 1'b0, 11'h000, "BOTH_REC_IDLE");

      // -----------------------------------------------------------------
      // Item 5: Mid-packet async reset recovery (3 FSM abort points)
      // -----------------------------------------------------------------
      $display("[%0t] [TOP_TEST] -- Item 5: Mid-packet async reset recovery --", $time);

      // 5a) Abort inside TX_HDR
      @(negedge clk);
      Tx_start = 1'b1;
      Tx_data  = 11'h5A3;
      #(clk_period * 0.4);
      check_tx_output(15'h0000, 1'b0, "RST_TX_HDR_TRIG");
      check_rx_output(1'b0, 1'b0, 11'h000, "RST_TX_HDR_TRIG");

      apply_reset(.cycles(2), .lb_en_val(1'b1));
      for (int i = 0; i < 2; i++) begin
        #(clk_period * 0.4);
        check_tx_output(15'h0000, 1'b0, $sformatf("RST_TX_HDR_IDLE_%0d", i));
        check_rx_output(1'b0, 1'b0, 11'h000, $sformatf("RST_TX_HDR_IDLE_%0d", i));
        if (i < 1) @(negedge clk);
      end
      $display("[%0t] [TOP_TEST]   5a) Reset during TX_HDR recovered cleanly.", $time);

      // 5b) Abort inside TX_PAYLOAD / RX_PAYLOAD
      @(negedge clk);
      Tx_start = 1'b1;
      Tx_data  = 11'h5A3;
      #(clk_period * 0.4);
      check_tx_output(15'h0000, 1'b0, "RST_RX_PLD_TRIG");
      check_rx_output(1'b0, 1'b0, 11'h000, "RST_RX_PLD_TRIG");

      @(negedge clk);
      Tx_start = 1'b0;
      Tx_data  = 11'h000;
      #(clk_period * 0.4);
      check_tx_output(tx_golden_vectors[11'h7EB], 1'b1, "RST_RX_PLD_HDR");
      check_rx_output(1'b1, 1'b0, 11'h000, "RST_RX_PLD_HDR");

      apply_reset(.cycles(2), .lb_en_val(1'b1));
      for (int i = 0; i < 2; i++) begin
        #(clk_period * 0.4);
        check_tx_output(15'h0000, 1'b0, $sformatf("RST_RX_PLD_IDLE_%0d", i));
        check_rx_output(1'b0, 1'b0, 11'h000, $sformatf("RST_RX_PLD_IDLE_%0d", i));
        if (i < 1) @(negedge clk);
      end
      $display("[%0t] [TOP_TEST]   5b) Reset during TX_PAYLOAD/RX_PAYLOAD recovered cleanly.",
               $time);

      // 5c) Abort inside TX_PAYLOAD / RX_DROP_PAYLOAD + clean recovery packet
      @(negedge clk);
      Tx_start = 1'b1;
      Tx_data  = 11'h7FF;
      #(clk_period * 0.4);
      check_tx_output(15'h0000, 1'b0, "RST_RX_DROP_TRIG");
      check_rx_output(1'b0, 1'b0, 11'h000, "RST_RX_DROP_TRIG");

      @(negedge clk);
      Tx_start = 1'b0;
      Tx_data = 11'h000;
      inject_error = 1'b1;
      error_mask = 15'h0002;
      #(clk_period * 0.4);
      check_tx_output(tx_golden_vectors[11'h7EB], 1'b1, "RST_RX_DROP_HDR");
      check_rx_output(1'b0, 1'b1, 11'h000, "RST_RX_DROP_HDR");

      apply_reset(.cycles(2), .lb_en_val(1'b1));
      for (int i = 0; i < 2; i++) begin
        #(clk_period * 0.4);
        check_tx_output(15'h0000, 1'b0, $sformatf("RST_RX_DROP_IDLE_%0d", i));
        check_rx_output(1'b0, 1'b0, 11'h000, $sformatf("RST_RX_DROP_IDLE_%0d", i));
        if (i < 1) @(negedge clk);
      end

      // Post-reset clean recovery packet (3C5)
      @(negedge clk);
      Tx_start = 1'b1;
      Tx_data  = 11'h3C5;
      #(clk_period * 0.4);
      check_tx_output(15'h0000, 1'b0, "RST_REC_TRIG");
      check_rx_output(1'b0, 1'b0, 11'h000, "RST_REC_TRIG");

      @(negedge clk);
      Tx_start = 1'b0;
      Tx_data  = 11'h000;
      #(clk_period * 0.4);
      check_tx_output(tx_golden_vectors[11'h7EB], 1'b1, "RST_REC_HDR");
      check_rx_output(1'b1, 1'b0, 11'h000, "RST_REC_HDR");

      @(negedge clk);
      #(clk_period * 0.4);
      check_tx_output(tx_golden_vectors[11'h3C5], 1'b1, "RST_REC_PLD");
      check_rx_output(1'b1, 1'b0, 11'h3C5, "RST_REC_PLD");
      $display(
          "[%0t] [TOP_TEST]   5c) Reset during TX_PAYLOAD/RX_DROP_PAYLOAD + [3C5] -> v=%b e=%b d=%03h",
          $time, Rx_valid, Rx_error, Rx_data);

      @(negedge clk);
      #(clk_period * 0.4);
      check_tx_output(15'h0000, 1'b0, "RST_REC_IDLE");
      check_rx_output(1'b0, 1'b0, 11'h000, "RST_REC_IDLE");

      // -----------------------------------------------------------------
      // Item 6: Full-duplex independence (loopback_en = 0)
      // -----------------------------------------------------------------
      $display("[%0t] [TOP_TEST] -- Item 6: Full-duplex independence (TX0 != RX0) --", $time);

      // Simultaneous clean traffic: TX0 sends 5A3, RX0 receives 2B5
      @(negedge clk);
      loopback_en  = 1'b0;
      inject_error = 1'b0;
      error_mask   = 15'h0000;
      Tx_start     = 1'b1;
      Tx_data      = 11'h5A3;
      rx_direct_in = 15'h0000;
      #(clk_period * 0.4);
      check_tx_output(15'h0000, 1'b0, "FD_C0_TRIG_5A3");
      check_rx_output(1'b0, 1'b0, 11'h000, "FD_C0_RX_IDLE");

      @(negedge clk);
      Tx_start     = 1'b0;
      Tx_data      = 11'h000;
      rx_direct_in = 15'h7EBE;
      #(clk_period * 0.4);
      check_tx_output(tx_golden_vectors[11'h7EB], 1'b1, "FD_C1_TX_HDR");
      check_rx_output(1'b1, 1'b0, 11'h000, "FD_C1_RX_HDR");

      @(negedge clk);
      rx_direct_in = tx_golden_vectors[11'h2B5];
      #(clk_period * 0.4);
      check_tx_output(tx_golden_vectors[11'h5A3], 1'b1, "FD_C2_TX_5A3");
      check_rx_output(1'b1, 1'b0, 11'h2B5, "FD_C2_RX_2B5");
      $display("[%0t] [TOP_TEST]   FD clean: TX0=%04h (5A3) | RX0=%03h (2B5)", $time, Tx_link_out,
               Rx_data);

      // Staggered traffic: TX0 sends 7FF while RX0 gets bad header + dropped 7EBE + ignore 5A35
      @(negedge clk);
      Tx_start     = 1'b1;
      Tx_data      = 11'h7FF;
      rx_direct_in = 15'h7EBE ^ 15'h0001;
      #(clk_period * 0.4);
      check_tx_output(15'h0000, 1'b0, "FD_C3_TX_TRIG_7FF");
      check_rx_output(1'b0, 1'b1, 11'h000, "FD_C3_RX_BAD_HDR");

      @(negedge clk);
      Tx_start     = 1'b0;
      Tx_data      = 11'h000;
      rx_direct_in = 15'h7EBE;  // RX_DROP_PAYLOAD must swallow even while TX0 drives 7EBE
      #(clk_period * 0.4);
      check_tx_output(tx_golden_vectors[11'h7EB], 1'b1, "FD_C4_TX_HDR");
      check_rx_output(1'b0, 1'b0, 11'h000, "FD_C4_RX_DROP");

      @(negedge clk);
      rx_direct_in = tx_golden_vectors[11'h5A3];  // RX_WAIT_HDR silent-ignore
      #(clk_period * 0.4);
      check_tx_output(tx_golden_vectors[11'h7FF], 1'b1, "FD_C5_TX_7FF");
      check_rx_output(1'b0, 1'b0, 11'h000, "FD_C5_RX_IGNORE");
      $display("[%0t] [TOP_TEST]   FD staggered: TX0=%04h (7FF) | RX0 v=%b e=%b d=%03h (ignored)",
               $time, Tx_link_out, Rx_valid, Rx_error, Rx_data);

      // Return to loopback idle
      @(negedge clk);
      loopback_en  = 1'b1;
      rx_direct_in = 15'h0000;
      #(clk_period * 0.4);
      check_tx_output(15'h0000, 1'b0, "FD_END_IDLE");
      check_rx_output(1'b0, 1'b0, 11'h000, "FD_END_IDLE");
    end

    // Close Phase 3 and print overall PASS/FAIL banner
    end_phase();
    print_summary();
    $finish;
  end

  //-----------------------------------------------------------------------
  //------------------------helper tasks-----------------------------------
  //-----------------------------------------------------------------------
  function automatic string format_verdict(input logic ok);
    return (ok === 1'b1) ? "PASS" : "FAIL";
  endfunction

  function automatic string format_err_bits(input logic [14:0] mask);
    string s;
    int    n;
    n = 0;
    s = "";
    for (int b = 0; b < 15; b++) begin
      if (mask[b]) begin
        string bname;
        if (b < 4) bname = $sformatf("P%0d(bit%0d)", b, b);
        else bname = $sformatf("D%0d(bit%0d)", b - 4, b);
        if (n == 0) s = bname;
        else s = {s, ", ", bname};
        n++;
      end
    end
    if (n == 0) return "none (0 bits flipped)";
    return $sformatf("%0db [%s]", n, s);
  endfunction

  function automatic string classify_top_scenario(input logic [10:0] pld,
                                                    input logic [14:0] h_err,
                                                    input logic [14:0] p_err);
    int h_cnt, p_cnt;
    h_cnt = $countones(h_err);
    p_cnt = $countones(p_err);

    if (h_cnt == 0 && p_cnt == 0) begin
      if (pld == 11'h7EB) return "PAYLOAD == HEADER (7EB) WITHOUT FALSE TRIGGERING";
      else if (pld == 11'h000) return "NORMAL CLEAN PACKET TRANSMISSION (all-zero payload)";
      else if (pld == 11'h7FF) return "NORMAL CLEAN PACKET TRANSMISSION (all-ones payload)";
      else return "NORMAL CLEAN PACKET TRANSMISSION";
    end else if (h_cnt == 1 && p_cnt == 0) begin
      if (pld == 11'h7EB) return "1-BIT ERROR IN HEADER (with payload == header 7EB)";
      else return "1-BIT ERROR IN HEADER";
    end else if (h_cnt == 0 && p_cnt == 1) begin
      return "1-BIT ERROR IN PAYLOAD";
    end else if (h_cnt == 2 && p_cnt == 0) begin
      return "2-BIT ERRORS IN HEADER";
    end else if (h_cnt == 0 && p_cnt == 2) begin
      return "2-BIT ERRORS IN PAYLOAD";
    end else begin
      return $sformatf("COMPOUND ERROR (hdr=%0db, pld=%0db)", h_cnt, p_cnt);
    end
  endfunction

  task automatic apply_reset(input int cycles = 2, input logic tx_start_val = 1'b0,
                             input logic [10:0] tx_data_val = 11'h000,
                             input logic [14:0] rx_in_val = 15'h0000, input logic lb_en_val = 1'b0,
                             input logic release_rst = 1'b1);
    int n_cyc;
    n_cyc = (cycles < 2) ? 2 : cycles;

    @(negedge clk);
    rst_n        = 1'b0;
    Tx_start     = tx_start_val;
    Tx_data      = tx_data_val;
    loopback_en  = lb_en_val;
    inject_error = 1'b0;
    error_mask   = 15'h0000;
    rx_direct_in = rx_in_val;

    repeat (n_cyc) @(negedge clk);

    if (release_rst) rst_n = 1'b1;
  endtask

  // read vectors files
  task automatic load_and_check_vectors(input string dir);
    string tx_path, err_path;
    //append the directory path to the vector file names to get the full path for $readmemh
    tx_path  = $sformatf("%s/tx_golden.hex", dir);
    err_path = $sformatf("%s/err_masks_1b_2b.hex", dir);

    $readmemh(tx_path, tx_golden_vectors);
    $readmemh(err_path, error_mask_vectors);

    //check that the vectors were loaded correctly by checking a few known values in the arrays
    if (tx_golden_vectors[11'h000] !== 15'h0000)
      $fatal(1, "Vector load fail: tx_golden[0x000] = %h (exp 0000)", tx_golden_vectors[11'h000]);
    if (tx_golden_vectors[11'h5A3] !== 15'h5A35)
      $fatal(1, "Vector load fail: tx_golden[0x5A3] = %h (exp 5A35)", tx_golden_vectors[11'h5A3]);
    if (tx_golden_vectors[11'h7EB] !== 15'h7EBE)
      $fatal(1, "Vector load fail: tx_golden[0x7EB] = %h (exp 7EBE)", tx_golden_vectors[11'h7EB]);
    if (tx_golden_vectors[11'h7FF] !== 15'h7FFF)
      $fatal(1, "Vector load fail: tx_golden[0x7FF] = %h (exp 7FFF)", tx_golden_vectors[11'h7FF]);

    if (error_mask_vectors[0] !== 15'h0001)
      $fatal(1, "Vector load fail: err_mask[0] = %h (exp 0001)", error_mask_vectors[0]);
    if (error_mask_vectors[119] !== 15'h6000)
      $fatal(1, "Vector load fail: err_mask[119] = %h (exp 6000)", error_mask_vectors[119]);

    $display("[%0t] Vectors loaded & verified from %s (2048 TX, 120 err masks).", $time, dir);
  endtask

  task automatic check_tx_output(input logic [14:0] expected_tx_link, input logic expected_tx_busy,
                                 input string check_label);
    //increment the error count once of both the Tx_link_out and Tx_busy are incorrect, to avoid double counting errors for the same test vector
    logic mismatch;
    mismatch = 1'b0;

    phase_test_count++;
    total_test_count++;

    if (Tx_link_out !== expected_tx_link) begin
      $display("[%0t] [%s] TX link mismatch for %s: got %04h, expected %04h", $time,
               test_phase.name(), check_label, Tx_link_out, expected_tx_link);
      mismatch = 1'b1;
    end

    if (Tx_busy !== expected_tx_busy) begin
      $display("[%0t] [%s] TX busy mismatch for %s: got %b, expected %b", $time, test_phase.name(),
               check_label, Tx_busy, expected_tx_busy);
      mismatch = 1'b1;
    end

    if (mismatch) begin
      phase_error_count++;
      total_error_count++;
    end
  endtask

  task automatic check_rx_output(input logic expected_rx_valid, input logic expected_rx_error,
                                 input logic [10:0] expected_rx_data, input string check_label);
    logic mismatch;
    mismatch = 1'b0;

    phase_test_count++;
    total_test_count++;

    if (Rx_valid !== expected_rx_valid) begin
      $display("[%0t] [%s] RX valid mismatch for %s: got %b, expected %b", $time,
               test_phase.name(), check_label, Rx_valid, expected_rx_valid);
      mismatch = 1'b1;
    end

    if (Rx_error !== expected_rx_error) begin
      $display("[%0t] [%s] RX error mismatch for %s: got %b, expected %b", $time,
               test_phase.name(), check_label, Rx_error, expected_rx_error);
      mismatch = 1'b1;
    end

    if (Rx_data !== expected_rx_data) begin
      $display("[%0t] [%s] RX data mismatch for %s: got %03h, expected %03h", $time,
               test_phase.name(), check_label, Rx_data, expected_rx_data);
      mismatch = 1'b1;
    end

    if (mismatch) begin
      phase_error_count++;
      total_error_count++;
    end
  endtask

  task automatic end_phase();
    if (phase_test_count == 0)
      $display("[%0t] [%s] WARNING: 0 checks executed in this phase!", $time, test_phase.name());

    $display("------------------------------------------------------------------");
    $display("[%0t] [%s] PHASE SUMMARY: tests=%0d, passed=%0d, failed=%0d (cum. proto_errors=%0d)",
             $time, test_phase.name(), phase_test_count, phase_test_count - phase_error_count,
             phase_error_count, proto_error_count);
    $display("------------------------------------------------------------------");

    phase_test_count  = 0;
    phase_error_count = 0;
  endtask

  task automatic print_summary();
    $display("");
    $display("==================================================================");
    $display("                    FINAL SIMULATION SUMMARY");
    $display("==================================================================");
    $display("  Total checks executed : %0d", total_test_count);
    $display("  Total checks passed   : %0d", total_test_count - total_error_count);
    $display("  Total checks failed   : %0d", total_error_count);
    $display("  Protocol SVA errors   : %0d", proto_error_count);
    $display("------------------------------------------------------------------");
    if ((total_error_count == 0) && (proto_error_count == 0) && (total_test_count > 0))
      $display("  OVERALL STATUS: PASS");
    else $display("  OVERALL STATUS: FAIL");
    $display("==================================================================");
  endtask
  //-----------------------------------------------------------------------
  //--------------------assertions on protocol-----------------------------
  //-----------------------------------------------------------------------


  // property 1: Rx_valid and Rx_error must never assert simultaneously
  property p_no_valid_and_error;
    @(posedge clk) disable iff (rst_n !== 1'b1) !(Rx_valid === 1'b1 && Rx_error === 1'b1);
  endproperty

  a_no_valid_and_error :
  assert property (p_no_valid_and_error)
  else begin
    //Wrapping the printed signals in $sampled(...) ensures the transcript shows the exact values that actually failed, not the next cycle's values.
    $error(
        "[%0t] [%s] PROTO VIOLATION (both flags high): Tx_busy=%b Tx_link_out=%04h Rx_valid=%b Rx_error=%b Rx_data=%03h",
        $time, test_phase.name(), $sampled(Tx_busy), $sampled(Tx_link_out), $sampled(Rx_valid),
        $sampled(Rx_error), $sampled(Rx_data));
    proto_error_count++;
  end

  // property 2: Rx_data must be 11'h000 whenever Rx_valid is low
  property p_zero_data_when_invalid;
    @(posedge clk) disable iff (rst_n !== 1'b1) (Rx_valid === 1'b0) |-> (Rx_data === 11'h000);
  endproperty

  a_zero_data_when_invalid :
  assert property (p_zero_data_when_invalid)
  else begin
    $error(
        "[%0t] [%s] PROTO VIOLATION (Rx_data nonzero while Rx_valid=0): Tx_busy=%b Tx_link_out=%04h Rx_valid=%b Rx_error=%b Rx_data=%03h",
        $time, test_phase.name(), $sampled(Tx_busy), $sampled(Tx_link_out), $sampled(Rx_valid),
        $sampled(Rx_error), $sampled(Rx_data));
    proto_error_count++;
  end

  // property 3: No X or Z on any DUT output after reset release
  property p_no_outputs_unknown;
    @(posedge clk) disable iff (rst_n !== 1'b1) !$isunknown(
        {Tx_busy, Tx_link_out, Rx_data, Rx_valid, Rx_error}
    );
  endproperty

  a_no_outputs_unknown :
  assert property (p_no_outputs_unknown)
  else begin
    $error(
        "[%0t] [%s] PROTO VIOLATION (X/Z on DUT output): Tx_busy=%b Tx_link_out=%04h Rx_valid=%b Rx_error=%b Rx_data=%03h",
        $time, test_phase.name(), $sampled(Tx_busy), $sampled(Tx_link_out), $sampled(Rx_valid),
        $sampled(Rx_error), $sampled(Rx_data));
    proto_error_count++;
  end

  //-----------------------------------------------------------------------
  //--------------------clock definition-----------------------------------
  //-----------------------------------------------------------------------
  always begin
    clk = 1'b0;
    #(clk_period / 2);
    clk = 1'b1;
    #(clk_period / 2);
  end
  //-----------------------------------------------------------------------
  //--------------------DUT instant----------------------------------------
  //-----------------------------------------------------------------------

  Transceiver DUT (
      .clk,
      .rst_n,
      // TX Ports
      .Tx_start,
      .Tx_data,
      .Tx_busy,
      .Tx_link_out,
      // RX Ports
      .Rx_link_in,
      .Rx_data,
      .Rx_valid,
      .Rx_error
  );

endmodule
