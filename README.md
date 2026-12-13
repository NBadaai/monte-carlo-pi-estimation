# Estimating π with Monte Carlo Simulation

How close can 1,000 random points get you to π? In the example below, 789 points landed inside a quarter-circle. Multiplying that fraction by four gives **3.156**, about **0.46%** above π.

This R Shiny app lets you change the sample size, repeat a simulation and compare three ways to estimate π.

![The dartboard simulation with seed 42 places 789 of 1,000 points inside the quarter-circle and estimates pi as 3.156.](monte-carlo.png)

## Run the app

Download the repository and open R or RStudio in the folder containing [monte-carlo-pi-estimation.R](monte-carlo-pi-estimation.R).

Install the packages once in the R console.

```r
install.packages(c("shiny", "ggplot2", "scales"))
```

Launch the app from the same folder.

```r
shiny::runApp("monte-carlo-pi-estimation.R")
```

The script header uses the example name `app.R`. The command above uses the filename in this repository.

## Compare the methods

| Method | What the simulation measures |
| --- | --- |
| Dartboard | The fraction of points in a unit square that land inside a quarter-circle of radius one. |
| Monte Carlo integration | The average of `4 / (1 + x^2)` over uniformly sampled values of `x` between 0 and 1. |
| Buffon’s needle | How often a randomly dropped needle crosses a parallel line, given the needle length and line spacing. |

## Try it

1. Open **Method 1: Dartboard**. Use **1,000** points and a fixed seed of **42**, then click **Run Simulation** to reproduce the screenshot.
2. Select **Convergence Plot** to see the running estimate as points accumulate.
3. Turn off the fixed seed and repeat the simulation several times. Then increase the sample size to **10,000** and compare the spread of the estimates.

A larger sample usually reduces variation across runs. An individual run can still land farther from π.
