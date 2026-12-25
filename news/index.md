# Changelog

## ct (development version)

### Bug fixes

- [`ct_spatial_coverage()`](https://stangandaho.github.io/ct/reference/ct_spatial_coverage.md):
  the surface no longer stops at the outermost detection sites. The new
  `margin` argument extends the grid by three bandwidths by default, so
  coverage areas are larger than in earlier versions.
- [`ct_independence()`](https://stangandaho.github.io/ct/reference/ct_independence.md):
  with `species_column` or `site_column`, independence is now assessed
  within each group. Previously the time of the last kept record carried
  over from one group to the next, so the first record of a group could
  be dropped ([\#1](https://github.com/stangandaho/ct/issues/1)).
- [`ct_overlap_estimates()`](https://stangandaho.github.io/ct/reference/ct_overlap_estimates.md):
  the `kmax` and `adjust` arguments are now passed to
  [`overlap::overlapEst()`](https://rdrr.io/pkg/overlap/man/overlapEst.html);
  they were ignored before and the defaults were always used
  ([\#1](https://github.com/stangandaho/ct/issues/1)).
- [`ct_install_exiftool()`](https://stangandaho.github.io/ct/reference/ct_install_exiftool.md):
  works again after ExifTool moved its download files to SourceForge
  (error 404). Running it again now fully replaces an older version, and
  slow connections have more time to finish the download.

## ct 0.5.0

CRAN release: 2026-10-21

### New functions

- [`ct_fit_encounter_response()`](https://stangandaho.github.io/ct/reference/ct_fit_encounter_response.md):
  tests whether a response species is detected more or less often at a
  camera in the hours after a trigger species passes. Comes with
  [`print()`](https://rdrr.io/r/base/print.html) and
  [`summary()`](https://rspatial.github.io/terra/reference/summary.html)
  methods.
- [`ct_plot_calendar()`](https://stangandaho.github.io/ct/reference/ct_plot_calendar.md):
  calendar heatmap of daily detections.
- [`ct_fit_distribution()`](https://stangandaho.github.io/ct/reference/ct_fit_distribution.md):
  fits a Poisson, negative binomial or binomial distribution to counts
  and reports AIC and BIC.

### New datasets

- `lama`: detections and deployments from 23 cameras in the Lama
  Classified Forest, Benin, with distances and angles.
- `penessoulou`: image records from the Penessoulou Classified Forest,
  Benin. Replaces the two CSV files previously in `inst/`.

### Improvements

- [`ct_fit_ds()`](https://stangandaho.github.io/ct/reference/ct_fit_ds.md):
  much faster bootstrap for binned distance data
  (`fast_bootstrap = TRUE`, the default).
- [`ct_correct_datetime()`](https://stangandaho.github.io/ct/reference/ct_correct_datetime.md):
  new `time_zone` argument, and optional end times to correct clock
  drift linearly.
- [`ct_overlap_matrix()`](https://stangandaho.github.io/ct/reference/ct_overlap_matrix.md):
  bootstrap confidence intervals (`n_boot`, `conf`, `ci_method`,
  `cores`).
- [`ct_describe_df()`](https://stangandaho.github.io/ct/reference/ct_describe_df.md):
  new `by_group` argument.
- [`ct_plot_overlap()`](https://stangandaho.github.io/ct/reference/ct_plot_overlap.md):
  new `species_names` and `legend_title` arguments; rug ticks are now
  coloured by species (`rug_color` to override).
- [`ct_plot_camtrap_activity()`](https://stangandaho.github.io/ct/reference/ct_plot_camtrap_activity.md):
  new `legend_title` argument.
- [`ct_check_location()`](https://stangandaho.github.io/ct/reference/ct_check_location.md):
  columns can be given unquoted.

### Installation

- sf and terra move to Suggests.
  [`ct_spatial_coverage()`](https://stangandaho.github.io/ct/reference/ct_spatial_coverage.md),
  [`ct_survey_design()`](https://stangandaho.github.io/ct/reference/ct_survey_design.md),
  [`ct_solartime()`](https://stangandaho.github.io/ct/reference/ct_solartime.md)
  and
  [`ct_check_location()`](https://stangandaho.github.io/ct/reference/ct_check_location.md)
  ask for them when called.
- Minimum Rcpp version lowered from 1.0.14 to 1.0.8.

## ct 0.4.0

CRAN release: 2026-07-16

### 2026-06-20

- [`ct_temporal_shift()`](https://stangandaho.github.io/ct/reference/ct_temporal_shift.md)
  now also returns `Displacement (in hour)`: the signed shift of the
  activity window along the day, measured at its midpoint (positive =
  later, negative = earlier). This captures a pure time shift, which
  `Shift size` (a change in window *duration*) reports as ~0.
- [`ct_temporal_shift()`](https://stangandaho.github.io/ct/reference/ct_temporal_shift.md)
  gains `period_names` and `legend_title` arguments to set the legend
  labels (e.g. `c("Dry", "Rainy")`) and legend title directly, instead
  of the fixed “First period”/“Second period”/“Period”.
- Fixed a major performance bug in
  [`ct_fit_ds()`](https://stangandaho.github.io/ct/reference/ct_fit_ds.md)
  bootstrapping.
  [`Distance::bootdht()`](https://rdrr.io/pkg/Distance/man/bootdht.html)
  re-resolves a model’s symbolic call arguments with
  `parent.frame(n = 3)`, which misfires because
  [`ct_fit_ds()`](https://stangandaho.github.io/ct/reference/ct_fit_ds.md)
  calls it from one stack frame deeper: arguments such as `cutpoints`
  failed to resolve, so each bootstrap replicate silently dropped the
  distance binning and fell back to the far slower exact-distance
  likelihood (observed ~19x slowdown, e.g. ~25 min vs ~1.3 min for one
  replicate). The model’s stored call is now frozen to literal values
  before bootstrapping, so the bootstrap refits on the intended binned
  data.
- [`ct_fit_ds()`](https://stangandaho.github.io/ct/reference/ct_fit_ds.md)
  gains a `seed` argument.
- [`ct_fit_ds()`](https://stangandaho.github.io/ct/reference/ct_fit_ds.md)
  now shows a progress bar with an ETA during bootstrapping when the
  `progress` package is installed and `n_cores == 1`. When
  `n_cores > 1`, it reports up front that live progress is unavailable
  (a `Distance` limitation), so a long parallel run is not mistaken for
  a freeze.
- [`ct_fit_rest()`](https://stangandaho.github.io/ct/reference/ct_fit_rest.md)
  Fit the Random Encounter and Staying Time (REST / RAD-REST) model
- [`ct_fit_tte()`](https://stangandaho.github.io/ct/reference/ct_fit_tte.md),
  [`ct_fit_ste()`](https://stangandaho.github.io/ct/reference/ct_fit_ste.md),
  and
  [`ct_fit_ise()`](https://stangandaho.github.io/ct/reference/ct_fit_ise.md)
  for Time To Event (TTE), Space To EVent (STE), and Instantaneous
  Sampling Estimator (ISE) respectively for density/abundance
  estimation.

## ct 0.3.0

### 2025-08-09

- Added Distance Sampling functions:
  - [`ct_fit_ds()`](https://stangandaho.github.io/ct/reference/ct_fit_ds.md)
    for fitting detection functions and estimating density/abundance.
  - [`ct_availability()`](https://stangandaho.github.io/ct/reference/ct_availability.md)
    for temporal availability corrections.
  - [`ct_QAIC()`](https://stangandaho.github.io/ct/reference/ct_QAIC.md),
    [`ct_chi2_select()`](https://stangandaho.github.io/ct/reference/ct_chi2_select.md),
    and
    [`ct_select_model()`](https://stangandaho.github.io/ct/reference/ct_select_model.md)
    for automated two-stage model selection.
- Added Camera Trap Data Package (Camtrap DP) integration:
  - [`ct_dp_read()`](https://stangandaho.github.io/ct/reference/ct_dp_read.md)
    to load Camtrap DP datasets from local files or URLs.
  - [`ct_dp_table()`](https://stangandaho.github.io/ct/reference/ct_dp_table.md)
    to access specific tables (`observations`, `deployments`, `media`,
    `events`, `taxa`).
  - [`ct_dp_example()`](https://stangandaho.github.io/ct/reference/ct_dp_example.md)
    to load example dataset.
  - [`ct_dp_version()`](https://stangandaho.github.io/ct/reference/ct_dp_version.md)
    to retrieve dataset standard version.
  - [`ct_dp_filter()`](https://stangandaho.github.io/ct/reference/ct_dp_filter.md)
    to subset tables using `dplyr`-style filtering.

## ct 0.2.0

### 2025-07-29

Improved
[`ct_stack_df()`](https://stangandaho.github.io/ct/reference/ct_stack_df.md) -
C++ implementation for stacking a list of data frames.

### 2025-07-10

Added new functions to support trap rate and REM-based density
estimation workflows:
[`ct_traprate_estimate()`](https://stangandaho.github.io/ct/reference/ct_traprate_estimate.md)
estimates trap rates from detection data;
[`ct_fit_activity()`](https://stangandaho.github.io/ct/reference/ct_fit_activity.md)
models diel activity patterns;
[`ct_fit_speedmodel()`](https://stangandaho.github.io/ct/reference/ct_fit_speedmodel.md)
fits animal movement speed models;
[`ct_fit_detmodel()`](https://stangandaho.github.io/ct/reference/ct_fit_detmodel.md)
estimates detection probability functions;
[`ct_fit_rem()`](https://stangandaho.github.io/ct/reference/ct_fit_rem.md)
applies the Random Encounter Model (REM) to estimate animal density;
[`ct_get_effort()`](https://stangandaho.github.io/ct/reference/ct_get_effort.md)
calculates sampling effort metrics such as camera-days; and
[`ct_traprate_data()`](https://stangandaho.github.io/ct/reference/ct_traprate_data.md)
prepares detection and effort data for further analysis.

### 2025-06-26

- [`ct_correct_datetime()`](https://stangandaho.github.io/ct/reference/ct_correct_datetime.md)
  to correct datetime stamps in camera trap datasets using a
  deployment-specific correction table. Supports multiple datetime
  formats, offset directions.

### 2025-06-25

- [`ct_plot_camtrap_activity()`](https://stangandaho.github.io/ct/reference/ct_plot_camtrap_activity.md)
  function to visualize camera trap deployment activity with optional
  gap indicators.
- [`ct_summarise_camtrap_activity()`](https://stangandaho.github.io/ct/reference/ct_summarise_camtrap_activity.md)
  function to compute summary statistics for camera trap deployment
  activity, including active durations, gaps, and activity rates, etc.

### 2025-06-24

- Improved handling of non-numeric variables in
  [`ct_describe_df()`](https://stangandaho.github.io/ct/reference/ct_describe_df.md).
- Added support for detecting sampling breaks using
  [`ct_find_break()`](https://stangandaho.github.io/ct/reference/ct_find_break.md).
- Added function to compute confidence intervals
  ([`ct_ci()`](https://stangandaho.github.io/ct/reference/ct_ci.md) and
  `ct_lognorm_ci()`)
- Fixed NSE-related warnings

### First Release Highlights

- Initial release of **maimer**
- Provides **tidyverse-friendly** functions for data cleaning,
  transformation, and visualization.
- Includes support for **alpha & beta diversity**, **species activity
  overlap**, and **temporal analysis**.
- Integrates with **ggplot2** for customizable visualizations.
- Features an interactive **Shiny app** for image metadata handling
