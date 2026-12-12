# ===================================================================
# STAT3336 Project – Estimating Pi using Three Monte Carlo Methods
#
# Method 1 : Dartboard / Quarter-Circle
#   π ≈ 4 × (points inside quarter-circle) / (total points)
#
# Method 2 : Monte Carlo Integration
#   π = ∫₀¹ 4/(1+x²) dx  ≈ (1/N) Σ 4/(1+xᵢ²)
#
# Method 3 : Buffon's Needle
#   Drop a needle of length L onto lines distance t apart.
#   π ≈ (2·L·N) / (t·C)   where C = number of crossings
#
# Tools : shiny, ggplot2, scales
# Run   : shiny::runApp("app.R")
# ===================================================================

library(shiny)
library(ggplot2)

# ===================================================================
# UI
# ===================================================================
ui <- fluidPage(

  # ---- CSS --------------------------------------------------------
  tags$head(tags$style(HTML("
    body { background-color: #f8f9fa; font-family: Arial, sans-serif; }
    .well { background-color: #eaf4fb; border: 1px solid #aed6f1; }
    .stat-box {
      background: #1a5276; color: white; border-radius: 8px;
      padding: 12px 16px; margin-bottom: 10px; text-align: center;
    }
    .stat-box .val  { font-size: 22px; font-weight: bold; }
    .stat-box .lbl  { font-size: 12px; opacity: 0.85; }
    .stat-box.green { background: #1e8449; }
    .stat-box.red   { background: #922b21; }
    .stat-box.purple{ background: #6c3483; }
    .method-note {
      background:#fef9e7; border-left:4px solid #f39c12;
      padding:10px 14px; border-radius:4px; font-size:13px;
      margin-bottom:12px; color:#555;
    }
    h4 { margin-top:0; }
  "))),

  # ---- Title ------------------------------------------------------
  titlePanel(
    div(
      h2("Estimating π with Monte Carlo Simulation",
         style = "color:#1a5276;"),
      p("STAT3336 | Three Methods: Dartboard · Integration · Buffon's Needle",
        style = "color:#7f8c8d; margin-top:-8px; font-size:13px;")
    )
  ),

  # ---- Top-level method tabs ----------------------------------------
  tabsetPanel(
    id = "method_tabs",

    # ==================================================================
    # TAB 1 – DARTBOARD 
    # ==================================================================
    tabPanel("Method 1: Dartboard",

      sidebarLayout(
        sidebarPanel(
          width = 3,

          div(class = "method-note",
              "π ≈ 4 × (inside / total)",
              br(), "Random points in the unit square; count how many
              fall inside the quarter-circle of radius 1."),

          h4("Settings", style = "color:#1a5276;"),
          hr(),

          numericInput("n_points", "Number of Random Points (n):",
                       value = 1000, min = 10, max = 99999, step = 1),

          checkboxInput("use_seed", "Use fixed seed (reproducible)?", value = TRUE),
          conditionalPanel(
            condition = "input.use_seed == true",
            numericInput("seed_val", "Seed value:", value = 42, min = 1, step = 1)
          ),

          br(),
          actionButton("simulate", "Run Simulation",
                       icon = icon("play"), class = "btn-primary",
                       style = "width:100%; font-size:15px;"),
          hr(),
          h4("Results", style = "color:#1a5276;"),
          uiOutput("stat_pi"),
          div(class = "stat-box green",
              div("3.14159265…", class = "val"),
              div("True value of π", class = "lbl")),
          uiOutput("stat_error"),
          uiOutput("stat_inside"),
          br(),
          p("π ≈ 4 × (inside / total)",
            style = "font-size:12px; color:#555; text-align:center;")
        ),

        mainPanel(
          width = 9,
          tabsetPanel(
            tabPanel("Points & Circle",
                     br(), plotOutput("circle_plot", height = "520px")),
            tabPanel("Convergence Plot",
                     br(), plotOutput("convergence_plot", height = "520px"))
          )
        )
      )
    ), # end Tab 1

    # ==================================================================
    # TAB 2 – MONTE CARLO INTEGRATION  
    # π = ∫₀¹ 4/(1+x²) dx  ≈  mean( 4/(1+xᵢ²) )
    # ==================================================================
    tabPanel("Method 2: MC Integration",

      sidebarLayout(
        sidebarPanel(
          width = 3,

          div(class = "method-note",
              "π = ∫₀¹ 4/(1+x²) dx", br(),
              "Draw x ~ Uniform(0,1), evaluate f(x) = 4/(1+x²),
               take the sample mean."),

          h4("Settings", style = "color:#1a5276;"),
          hr(),

          numericInput("mc_n", "Number of Samples (N):",
                       value = 1000, min = 10, max = 99999, step = 1),

          checkboxInput("mc_seed_on", "Use fixed seed?", value = TRUE),
          conditionalPanel(
            condition = "input.mc_seed_on == true",
            numericInput("mc_seed", "Seed value:", value = 123, min = 1, step = 1)
          ),

          br(),
          actionButton("mc_run", "Run Integration",
                       icon = icon("calculator"), class = "btn-primary",
                       style = "width:100%; font-size:15px;"),
          hr(),
          h4("Results", style = "color:#1a5276;"),
          uiOutput("mc_stat_pi"),
          div(class = "stat-box green",
              div("3.14159265…", class = "val"),
              div("True value of π", class = "lbl")),
          uiOutput("mc_stat_error"),
          br(),
          p("π ≈ (1/N) Σ 4/(1+xᵢ²)",
            style = "font-size:12px; color:#555; text-align:center;")
        ),

        mainPanel(
          width = 9,
          tabsetPanel(
            tabPanel("Integrand Samples",
                     br(), plotOutput("mc_integrand_plot", height = "500px")),
            tabPanel("Convergence",
                     br(), plotOutput("mc_convergence_plot", height = "500px"))
          )
        )
      )
    ), # end Tab 2

    # ==================================================================
    # TAB 3 – BUFFON'S NEEDLE  
    # Drop needle length L onto parallel lines distance t apart.
    # π ≈ (2·L·N) / (t·C)   where C = number of crossings
    # ==================================================================
    tabPanel("Method 3: Buffon's Needle",

      sidebarLayout(
        sidebarPanel(
          width = 3,

          div(class = "method-note",
              "Needle length L, line spacing t (need L ≤ t).", br(),
              "π ≈ (2·L·N) / (t·C)",   br(),
              "N = total drops,  C = crossings."),

          h4("Settings", style = "color:#1a5276;"),
          hr(),

          numericInput("buf_n", "Number of Needle Drops (N):",
                       value = 1000, min = 10, max = 99999, step = 1),

          sliderInput("buf_L", "Needle Length (L):",
                      min = 0.1, max = 1.0, value = 0.8, step = 0.05),

          sliderInput("buf_t", "Line Spacing (t):",
                      min = 0.5, max = 2.0, value = 1.0, step = 0.05),

          checkboxInput("buf_seed_on", "Use fixed seed?", value = TRUE),
          conditionalPanel(
            condition = "input.buf_seed_on == true",
            numericInput("buf_seed", "Seed value:", value = 7, min = 1, step = 1)
          ),

          br(),
          # Warning when L > t (formula changes – we keep it simple)
          uiOutput("buf_warning"),

          actionButton("buf_run", "Drop Needles",
                       icon = icon("arrows-alt-v"), class = "btn-primary",
                       style = "width:100%; font-size:15px;"),
          hr(),
          h4("Results", style = "color:#1a5276;"),
          uiOutput("buf_stat_pi"),
          div(class = "stat-box green",
              div("3.14159265…", class = "val"),
              div("True value of π", class = "lbl")),
          uiOutput("buf_stat_error"),
          uiOutput("buf_stat_cross"),
          br(),
          p("π ≈ (2·L·N) / (t·C)",
            style = "font-size:12px; color:#555; text-align:center;")
        ),

        mainPanel(
          width = 9,
          tabsetPanel(
            tabPanel("Needle Diagram",
                     br(), plotOutput("buf_needle_plot", height = "500px")),
            tabPanel("Convergence",
                     br(), plotOutput("buf_convergence_plot", height = "500px"))
          )
        )
      )
    ) # end Tab 3

  ) # end tabsetPanel (method_tabs)
)   # end fluidPage


# ===================================================================
# SERVER
# ===================================================================
server <- function(input, output, session) {

  # =================================================================
  # METHOD 1 – DARTBOARD  
  # =================================================================
  sim_data <- eventReactive(input$simulate, {

    n <- input$n_points
    if (input$use_seed) set.seed(input$seed_val)

    x <- runif(n)
    y <- runif(n)
    inside <- (x^2 + y^2) <= 1

    running_pi <- 4 * cumsum(inside) / seq_len(n)
    pi_est     <- running_pi[n]
    abs_error  <- abs(pi_est - pi)
    rel_error  <- abs_error / pi * 100

    list(n = n, x = x, y = y, inside = inside,
         running_pi = running_pi, pi_est = pi_est,
         abs_error = abs_error, rel_error = rel_error,
         n_inside = sum(inside), n_outside = sum(!inside))
  })

  output$stat_pi <- renderUI({
    dat <- sim_data()
    div(class = "stat-box",
        div(round(dat$pi_est, 6), class = "val"),
        div("Estimated π (Dartboard)", class = "lbl"))
  })

  output$stat_error <- renderUI({
    dat <- sim_data()
    cls <- if (dat$abs_error < 0.01) "green" else "red"
    div(class = paste("stat-box", cls),
        div(paste0(round(dat$abs_error, 6),
                   "  (", round(dat$rel_error, 4), "%)"), class = "val"),
        div("Absolute Error | Relative Error", class = "lbl"))
  })

  output$stat_inside <- renderUI({
    dat <- sim_data()
    div(class = "stat-box",
        div(paste0(dat$n_inside, " / ", dat$n), class = "val"),
        div("Points inside quarter-circle", class = "lbl"))
  })

  output$circle_plot <- renderPlot({
    dat <- sim_data()
    df  <- data.frame(x = dat$x, y = dat$y,
                      Status = ifelse(dat$inside, "Inside circle", "Outside circle"))
    theta     <- seq(0, pi / 2, length.out = 300)
    circle_df <- data.frame(x = cos(theta), y = sin(theta))
    pt_size   <- ifelse(dat$n > 5000, 0.35, 0.85)

    ggplot(df, aes(x = x, y = y, colour = Status)) +
      geom_point(alpha = 0.45, size = pt_size) +
      geom_path(data = circle_df, aes(x = x, y = y),
                colour = "#1a1a2e", linewidth = 1.2, inherit.aes = FALSE) +
      annotate("text", x = 0.5, y = 0.06,
               label = paste0("π ≈ ", round(dat$pi_est, 5),
                              "   (n = ", format(dat$n, big.mark = ","), ")"),
               size = 5, colour = "#1a5276", fontface = "bold") +
      scale_colour_manual(
        values = c("Inside circle"  = "#2980b9",
                   "Outside circle" = "#e74c3c")) +
      coord_fixed(xlim = c(0,1), ylim = c(0,1)) +
      labs(title    = "Monte Carlo π — Dartboard Method",
           subtitle = paste0(format(dat$n_inside, big.mark = ","),
                             " inside  |  ",
                             format(dat$n_outside, big.mark = ","),
                             " outside  |  Ratio = ",
                             round(dat$n_inside / dat$n, 5)),
           x = "X", y = "Y", colour = NULL) +
      theme_minimal(base_size = 14) +
      theme(legend.position  = "bottom",
            plot.title       = element_text(face = "bold", colour = "#1a5276"),
            plot.subtitle    = element_text(colour = "#555555"),
            panel.grid.minor = element_blank())
  })

  output$convergence_plot <- renderPlot({
    dat <- sim_data()
    n   <- dat$n
    idx <- if (n > 2000) sort(unique(c(seq(1, n, length.out = 2000), n)))
           else seq_len(n)
    conv_df <- data.frame(Points = idx, Pi_Estimate = dat$running_pi[idx])

    ggplot(conv_df, aes(x = Points, y = Pi_Estimate)) +
      annotate("rect", xmin = 1, xmax = n,
               ymin = pi - 0.05, ymax = pi + 0.05,
               fill = "#aed6f1", alpha = 0.4) +
      geom_line(colour = "#2980b9", linewidth = 0.9) +
      geom_hline(yintercept = pi, linetype = "dashed",
                 colour = "#1a1a2e", linewidth = 0.9) +
      annotate("text", x = n * 0.97, y = pi + 0.085,
               label = paste0("True π = ", round(pi, 5)),
               hjust = 1, size = 4.5, colour = "#1a1a2e", fontface = "bold") +
      annotate("text", x = n * 0.97, y = dat$running_pi[n] - 0.085,
               label = paste0("Estimate = ", round(dat$pi_est, 5)),
               hjust = 1, size = 4, colour = "#2980b9") +
      scale_x_continuous(labels = scales::comma) +
      ylim(pi - 0.55, pi + 0.55) +
      labs(title    = "Convergence — Dartboard Method",
           subtitle = "Shaded band = ±0.05 tolerance  |  Dashed = true π",
           x = "Number of Points", y = "π Estimate") +
      theme_minimal(base_size = 14) +
      theme(plot.title       = element_text(face = "bold", colour = "#1a5276"),
            plot.subtitle    = element_text(colour = "#555555"),
            panel.grid.minor = element_blank())
  })


  # =================================================================
  # METHOD 2 – MONTE CARLO INTEGRATION  
  # π = ∫₀¹ 4/(1+x²) dx
  # Estimator: π̂ = (1/N) Σᵢ f(xᵢ),  where f(x) = 4/(1+x²)
  # By the Law of Large Numbers, this converges to E[f(X)] = π.
  # =================================================================
  mc_data <- eventReactive(input$mc_run, {

    N <- input$mc_n
    if (input$mc_seed_on) set.seed(input$mc_seed)

    # ---- core algorithm ----
    # Step 1: Draw N uniform samples from [0, 1]
    x <- runif(N)

    # Step 2: Evaluate the integrand f(x) = 4/(1+x²) at each sample
    fx <- 4 / (1 + x^2)

    # Step 3: Running mean  →  running estimate of π
    running_pi <- cumsum(fx) / seq_len(N)

    pi_est    <- running_pi[N]        # final estimate
    abs_error <- abs(pi_est - pi)
    rel_error <- abs_error / pi * 100

    list(N = N, x = x, fx = fx,
         running_pi = running_pi,
         pi_est = pi_est,
         abs_error = abs_error, rel_error = rel_error)
  })

  # -- Sidebar boxes --
  output$mc_stat_pi <- renderUI({
    dat <- mc_data()
    div(class = "stat-box purple",
        div(round(dat$pi_est, 6), class = "val"),
        div("Estimated π (MC Integration)", class = "lbl"))
  })

  output$mc_stat_error <- renderUI({
    dat <- mc_data()
    cls <- if (dat$abs_error < 0.01) "green" else "red"
    div(class = paste("stat-box", cls),
        div(paste0(round(dat$abs_error, 6),
                   "  (", round(dat$rel_error, 4), "%)"), class = "val"),
        div("Absolute Error | Relative Error", class = "lbl"))
  })

  # -- Plot A: scatter of x vs f(x) with true curve overlay --
  output$mc_integrand_plot <- renderPlot({
    dat <- mc_data()
    N   <- dat$N

    # Show at most 3000 points to keep plot readable
    show_n <- min(N, 3000)
    idx    <- sample(N, show_n)

    sample_df <- data.frame(x = dat$x[idx], fx = dat$fx[idx])

    # True integrand curve
    xseq    <- seq(0, 1, length.out = 400)
    curve_df <- data.frame(x = xseq, fx = 4 / (1 + xseq^2))

    ggplot(sample_df, aes(x = x, y = fx)) +
      geom_point(colour = "#6c3483", alpha = 0.35,
                 size = ifelse(N > 5000, 0.4, 0.9)) +
      geom_line(data = curve_df, aes(x = x, y = fx),
                colour = "#1a1a2e", linewidth = 1.3, inherit.aes = FALSE) +
      # Shade the area under the curve (= π)
      geom_ribbon(data = curve_df, aes(x = x, ymin = 0, ymax = fx),
                  fill = "#a9cce3", alpha = 0.25, inherit.aes = FALSE) +
      geom_hline(yintercept = mean(dat$fx), linetype = "dashed",
                 colour = "#6c3483", linewidth = 1) +
      annotate("text", x = 0.55, y = mean(dat$fx) + 0.08,
               label = paste0("Sample mean f̄ = ", round(dat$pi_est, 5),
                              "  ≈ π"),
               size = 4.5, colour = "#6c3483", fontface = "bold") +
      labs(title    = "MC Integration — Samples of f(x) = 4/(1+x²)",
           subtitle = paste0("N = ", format(N, big.mark = ","),
                             "  |  Area under curve = ∫₀¹ f(x)dx = π"),
           x = "x  ~  Uniform(0, 1)",
           y = "f(x) = 4 / (1 + x²)") +
      theme_minimal(base_size = 14) +
      theme(plot.title       = element_text(face = "bold", colour = "#6c3483"),
            plot.subtitle    = element_text(colour = "#555"),
            panel.grid.minor = element_blank())
  })

  # -- Plot B: convergence of the running mean to π --
  output$mc_convergence_plot <- renderPlot({
    dat <- mc_data()
    N   <- dat$N

    idx <- if (N > 2000) sort(unique(c(seq(1, N, length.out = 2000), N)))
           else seq_len(N)

    conv_df <- data.frame(Sample = idx, Pi_Est = dat$running_pi[idx])

    ggplot(conv_df, aes(x = Sample, y = Pi_Est)) +
      annotate("rect", xmin = 1, xmax = N,
               ymin = pi - 0.05, ymax = pi + 0.05,
               fill = "#d7bde2", alpha = 0.45) +
      geom_line(colour = "#6c3483", linewidth = 0.9) +
      geom_hline(yintercept = pi, linetype = "dashed",
                 colour = "#1a1a2e", linewidth = 0.9) +
      annotate("text", x = N * 0.97, y = pi + 0.085,
               label = paste0("True π = ", round(pi, 5)),
               hjust = 1, size = 4.5, colour = "#1a1a2e", fontface = "bold") +
      annotate("text", x = N * 0.97, y = dat$running_pi[N] - 0.09,
               label = paste0("Estimate = ", round(dat$pi_est, 5)),
               hjust = 1, size = 4, colour = "#6c3483") +
      scale_x_continuous(labels = scales::comma) +
      ylim(pi - 0.55, pi + 0.55) +
      labs(title    = "Convergence — Monte Carlo Integration",
           subtitle = "Running mean of f(xᵢ) converging to π",
           x = "Number of Samples (N)", y = "π Estimate") +
      theme_minimal(base_size = 14) +
      theme(plot.title       = element_text(face = "bold", colour = "#6c3483"),
            plot.subtitle    = element_text(colour = "#555"),
            panel.grid.minor = element_blank())
  })


  # =================================================================
  # METHOD 3 – BUFFON'S NEEDLE  
  #
  # Geometry:
  #   - Parallel lines are horizontal, spaced t apart.
  #   - Needle centre y ~ Uniform(0, t/2)  (by symmetry use half-period).
  #   - Needle angle θ ~ Uniform(0, π).
  #   - A needle CROSSES a line when  y ≤ (L/2)·sin(θ).
  #
  # For the SHORT needle case (L ≤ t):
  #   P(crossing) = (2L) / (πt)
  #   → π ≈ (2·L·N) / (t·C)
  # =================================================================
  buf_data <- eventReactive(input$buf_run, {

    N <- input$buf_n
    L <- input$buf_L
    t <- input$buf_t
    if (input$buf_seed_on) set.seed(input$buf_seed)

    # ---- core algorithm ----
    # Step 1: Random centre positions (distance to nearest line below)
    #         y ~ Uniform(0, t/2) exploits the periodicity of the lines
    y <- runif(N, 0, t / 2)

    # Step 2: Random needle angles θ ~ Uniform(0, π)
    theta <- runif(N, 0, pi)

    # Step 3: A needle crosses when its half-projection onto the y-axis
    #         exceeds the gap to the nearest line
    #         crossing iff  y ≤ (L/2)·|sin(θ)|
    crosses <- y <= (L / 2) * abs(sin(theta))

    # Step 4: Running estimate of π after each drop
    #         π̂(k) = (2·L·k) / (t·C_k)   where C_k = crossings so far
    C_running  <- cumsum(crosses)           # running crossing count
    k_seq      <- seq_len(N)

    # Avoid division by zero at the very start (before first crossing)
    running_pi <- ifelse(C_running == 0, NA_real_,
                         (2 * L * k_seq) / (t * C_running))

    C_total   <- sum(crosses)
    pi_est    <- if (C_total > 0) (2 * L * N) / (t * C_total) else NA_real_
    abs_error <- if (!is.na(pi_est)) abs(pi_est - pi) else NA_real_
    rel_error <- if (!is.na(pi_est)) abs_error / pi * 100 else NA_real_

    list(N = N, L = L, t = t,
         y = y, theta = theta, crosses = crosses,
         running_pi = running_pi,
         pi_est = pi_est,
         abs_error = abs_error, rel_error = rel_error,
         C_total = C_total)
  })

  # -- Warning if L > t (formula only exact for short needle) --
  output$buf_warning <- renderUI({
    if (input$buf_L > input$buf_t) {
      div(style = "background:#fdecea; border-left:4px solid #e74c3c;
                   padding:8px 12px; border-radius:4px;
                   font-size:12px; color:#922b21; margin-bottom:10px;",
          icon("exclamation-triangle"),
          " L > t: the short-needle formula is not exact.
            Results may be inaccurate. Set L ≤ t for valid estimation.")
    }
  })

  # -- Sidebar boxes --
  output$buf_stat_pi <- renderUI({
    dat <- buf_data()
    val <- if (!is.na(dat$pi_est)) round(dat$pi_est, 6) else "N/A (no crossings)"
    div(class = "stat-box",
        div(val, class = "val"),
        div("Estimated π (Buffon's Needle)", class = "lbl"))
  })

  output$buf_stat_error <- renderUI({
    dat <- buf_data()
    if (is.na(dat$abs_error)) return(NULL)
    cls <- if (dat$abs_error < 0.05) "green" else "red"
    div(class = paste("stat-box", cls),
        div(paste0(round(dat$abs_error, 6),
                   "  (", round(dat$rel_error, 4), "%)"), class = "val"),
        div("Absolute Error | Relative Error", class = "lbl"))
  })

  output$buf_stat_cross <- renderUI({
    dat <- buf_data()
    div(class = "stat-box",
        div(paste0(dat$C_total, " / ", dat$N), class = "val"),
        div("Crossings / Total Drops", class = "lbl"))
  })

  # -- Plot A: visual of needles on the floor (show first 150 only) --
  output$buf_needle_plot <- renderPlot({
    dat    <- buf_data()
    L      <- dat$L
    t      <- dat$t
    # Show at most 150 needles so the plot stays legible
    show_n <- min(dat$N, 150)

    # Needle centres: spread them out along x for display purposes
    x_ctr  <- runif(show_n, 0, show_n * t * 0.06)
    # Map y back: each centre is at distance dat$y from nearest line below
    # Place randomly in any cell along y
    cell   <- sample(0:5, show_n, replace = TRUE)
    y_ctr  <- cell * t + dat$y[seq_len(show_n)]

    theta  <- dat$theta[seq_len(show_n)]
    dx     <- (L / 2) * cos(theta)
    dy     <- (L / 2) * sin(theta)

    cross  <- dat$crosses[seq_len(show_n)]

    # Build a data frame with one row per needle
    needle_df <- data.frame(
      x0     = x_ctr - dx,   y0 = y_ctr - dy,
      x1     = x_ctr + dx,   y1 = y_ctr + dy,
      Status = ifelse(cross, "Crosses a line", "No crossing")
    )

    # Parallel floor lines
    y_max   <- max(needle_df$y1, needle_df$y0) + t
    lines_y <- seq(0, y_max, by = t)

    ggplot() +
      # Floor lines
      geom_hline(yintercept = lines_y, colour = "#aab7b8",
                 linewidth = 0.8, linetype = "solid") +
      # Needles
      geom_segment(data = needle_df,
                   aes(x = x0, xend = x1, y = y0, yend = y1,
                       colour = Status),
                   linewidth = 0.9, alpha = 0.8) +
      scale_colour_manual(
        values = c("Crosses a line" = "#e74c3c",
                   "No crossing"    = "#2980b9")) +
      annotate("text",
               x    = max(needle_df$x1) * 0.5,
               y    = max(lines_y) + t * 0.4,
               label = paste0("π ≈ ", round(dat$pi_est, 5),
                              "   (showing first ",
                              show_n, " of ", format(dat$N, big.mark = ","),
                              " drops)"),
               size = 4.5, colour = "#1a5276", fontface = "bold") +
      labs(title    = "Buffon's Needle Simulation",
           subtitle = paste0("Needle L = ", L,
                             "  |  Line spacing t = ", t,
                             "  |  Crossings = ", dat$C_total),
           x = NULL, y = "Position", colour = NULL) +
      theme_minimal(base_size = 14) +
      theme(axis.text.x      = element_blank(),
            axis.ticks.x     = element_blank(),
            panel.grid       = element_blank(),
            legend.position  = "bottom",
            plot.title       = element_text(face = "bold", colour = "#1a5276"),
            plot.subtitle    = element_text(colour = "#555"))
  })

  # -- Plot B: convergence of Buffon estimate --
  output$buf_convergence_plot <- renderPlot({
    dat <- buf_data()
    N   <- dat$N

    # Build index vector (thinned for large N)
    idx_all <- seq_len(N)
    idx     <- if (N > 2000) sort(unique(c(seq(1, N, length.out = 2000), N)))
               else idx_all

    rpi <- dat$running_pi[idx]
    # Remove NA rows (early drops with no crossings yet)
    keep     <- !is.na(rpi)
    conv_df  <- data.frame(Drops = idx[keep], Pi_Est = rpi[keep])

    if (nrow(conv_df) == 0) {
      return(ggplot() +
               annotate("text", x = 0.5, y = 0.5,
                        label = "No crossings yet – increase N or L.",
                        size = 6, colour = "#e74c3c") +
               theme_void())
    }

    ggplot(conv_df, aes(x = Drops, y = Pi_Est)) +
      annotate("rect", xmin = min(conv_df$Drops), xmax = N,
               ymin = pi - 0.1, ymax = pi + 0.1,
               fill = "#fadbd8", alpha = 0.45) +
      geom_line(colour = "#e74c3c", linewidth = 0.9) +
      geom_hline(yintercept = pi, linetype = "dashed",
                 colour = "#1a1a2e", linewidth = 0.9) +
      annotate("text", x = N * 0.97, y = pi + 0.17,
               label = paste0("True π = ", round(pi, 5)),
               hjust = 1, size = 4.5, colour = "#1a1a2e", fontface = "bold") +
      annotate("text", x = N * 0.97,
               y    = tail(conv_df$Pi_Est, 1) - 0.17,
               label = paste0("Estimate = ", round(dat$pi_est, 5)),
               hjust = 1, size = 4, colour = "#c0392b") +
      scale_x_continuous(labels = scales::comma) +
      ylim(pi - 0.8, pi + 0.8) +
      labs(title    = "Convergence — Buffon's Needle",
           subtitle = paste0("Running π estimate after each drop  |  ",
                             "Shaded band = ±0.1 tolerance"),
           x = "Number of Needle Drops", y = "π Estimate") +
      theme_minimal(base_size = 14) +
      theme(plot.title       = element_text(face = "bold", colour = "#c0392b"),
            plot.subtitle    = element_text(colour = "#555"),
            panel.grid.minor = element_blank())
  })

}   # end server


# ===================================================================
# Launch
# ===================================================================
shinyApp(ui = ui, server = server)
