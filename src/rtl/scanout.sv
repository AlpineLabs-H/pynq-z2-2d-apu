module scanout #(
    parameter int PIX_W        = 8, // Grayscale bits per pixel
    parameter int SCALE_SHIFT  = 1, // 1 = 2x pixel doubling
    parameter bit TEST_PATTERN = 0  // 1 = color bars instead of framebuffer, for bring-up
) (
    // Clock and Reset
    input  logic             pixel_clk,   // Pixel clock
    input  logic             rst_n,       // Active-low reset

    // Video Timing Inputs
    input  logic [9:0]       x,           // Beam X position from video_timing
    input  logic [9:0]       y,           // Beam Y position from video_timing
    input  logic             de,          // Data enable from video_timing
    input  logic             hsync,       // Horizontal sync from video_timing
    input  logic             vsync,       // Vertical sync from video_timing
    input  logic             frame_start, // Start of vertical blanking from video_timing

    // AXI Domain Control & Framebuffer Interface
    input  logic             swap_req,    // Buffer-swap request from the AXI domain
    input  logic [PIX_W-1:0] rd_data0,    // Framebuffer 0 read data
    input  logic [PIX_W-1:0] rd_data1,    // Framebuffer 1 read data
    output logic [16:0]      rd_addr,     // Read address to both framebuffers
    output logic             disp_buf,    // Buffer currently on screen (draw into the other)

    // rgb2dvi Video Outputs
    output logic [23:0]      vid_pData,   // 24-bit RGB pixel data to rgb2dvi
    output logic             vid_pVDE,    // Video data enable to rgb2dvi
    output logic             vid_pHSync,  // Horizontal sync to rgb2dvi
    output logic             vid_pVSync   // Vertical sync to rgb2dvi
);

    // -------------------------------------------------------------------------
    // Internal Signals
    // -------------------------------------------------------------------------
    
    // Framebuffer coordinates & addressing
    logic [8:0]       fb_x;        // Scaled framebuffer X coordinate
    logic [7:0]       fb_y;        // Scaled framebuffer Y coordinate
    logic [16:0]      addr_next;   // Address before its register

    // Pixel data processing
    logic [PIX_W-1:0] gray;        // Selected pixel from the active buffer
    logic [7:0]       g8;          // Pixel expanded to 8 bits

    // Pipeline delay chains (to match BRAM read latency)
    logic             de_d1, de_d2;                                  
    logic             hs_d1, hs_d2;
    logic             vs_d1, vs_d2;

    // CDC Synchronizer for swap_req
    logic             sel_s1, sel_s2;

    // -------------------------------------------------------------------------
    // Continuous assignments
    // -------------------------------------------------------------------------
    assign fb_x = x[9:1]/2;
    assign fb_y = y[8:1]/2;
    assign addr_next = (fb_y << 8) + (fb_y << 6) + fb_x;
    assign gray = disp_buf ? rd_data1 : rd_data0;
    assign g8 =
endmodule
