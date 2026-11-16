skip_if_not_installed("sf")
skip_if_not_installed("terra")

test_that("ct_spatial_coverage returns a raster, bandwidth and stats", {
  skip_if_not_installed("terra")
  skip_if_not_installed("sf")

  data(penessoulou)
  cam <- penessoulou %>%
    dplyr::filter(project == "First") %>%
    dplyr::filter(species == "Erythrocebus patas", number > 0)


  spc <- ct_spatial_coverage(
    data = cam,
    site_column = camera,
    longitude = longitude,
    latitude = latitude,
    crs = "EPSG:32631",
    resolution = 100,
    isopleth = 0.95,
    n_boot = 10
  )

  expect_named(spc, c("Coverage raster", "Bandwidth", "Coverage stats"))
  expect_s4_class(spc[["Coverage raster"]], "SpatRaster")
  expect_s3_class(spc[["Coverage stats"]], "data.frame")
  expect_true("sigma" %in% names(spc[["Bandwidth"]]))
})

test_that("ct_spatial_coverage extends past the outermost sites by default", {
  sites <- dplyr::distinct(duikers$DaytimeDistances, Sample.Label, utm.e, utm.n)
  fit <- function(...) {
    ct_spatial_coverage(
      data = sites, site_column = Sample.Label,
      longitude = utm.e, latitude = utm.n, crs = "EPSG:32629",
      resolution = 200, n_boot = 0, ...
    )
  }

  with_margin <- fit()
  without <- fit(margin = 0)

  cells <- terra::as.data.frame(with_margin[["Coverage raster"]], xy = TRUE)
  expect_lt(min(cells$x), min(sites$utm.e))
  expect_gt(max(cells$x), max(sites$utm.e))
  expect_lt(min(cells$y), min(sites$utm.n))
  expect_gt(max(cells$y), max(sites$utm.n))

  # The surface ends inside the grid, not at its edge
  grid <- as.vector(terra::ext(with_margin[["Coverage raster"]]))
  expect_gt(min(cells$x), grid[["xmin"]] + 200)
  expect_lt(max(cells$x), grid[["xmax"]] - 200)

  # No margin keeps the grid on the outermost sites
  bare <- terra::ext(without[["Coverage raster"]])
  expect_equal(bare$xmin[[1]], min(sites$utm.e), tolerance = 1e-6)
  expect_equal(bare$ymin[[1]], min(sites$utm.n), tolerance = 1e-6)
  expect_gt(with_margin[["Coverage stats"]][["Spatial coverage"]],
            without[["Coverage stats"]][["Spatial coverage"]])
})

test_that("ct_spatial_coverage rejects an invalid margin", {
  sites <- dplyr::distinct(duikers$DaytimeDistances, Sample.Label, utm.e, utm.n)
  expect_error(
    ct_spatial_coverage(
      data = sites, site_column = Sample.Label,
      longitude = utm.e, latitude = utm.n, crs = "EPSG:32629",
      resolution = 200, n_boot = 0, margin = -1
    ),
    "margin"
  )
})
