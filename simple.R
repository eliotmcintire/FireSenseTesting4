# install Require and SpaDES.project
repos <- c("https://predictiveecology.r-universe.dev", getOption("repos"))
source("https://raw.githubusercontent.com/PredictiveEcology/pemisc/refs/heads/development/R/getOrUpdatePkg.R")
getOrUpdatePkg(c("Require", "SpaDES.project"), c("1.0.1.9003", "0.1.1.9037")) # only install/update if required

# generic absolute path for anybody; but individual can change
projectDir <- "~/GitHub/FireSenseTesting4/"
dir.create(projectDir, recursive = TRUE, showWarnings = FALSE)
setwd(projectDir)

inSim <- SpaDES.project::setupProject(
  Restart = TRUE,
  useGit = "eliotmcintire",
  # functions = "~/GitHub/FireSenseTesting/R/functions.R",
  modules = c("PredictiveEcology/canClimateData@improveCache1",

              "PredictiveEcology/fireSense_dataPrepFit@development",
              "PredictiveEcology/fireSense_IgnitionFit@development",
              "PredictiveEcology/fireSense_SpreadFit@development",

              "PredictiveEcology/fireSense_dataPrepPredict@development", # prepares data for predictions
              "PredictiveEcology/fireSense_IgnitionPredict@development", # predicts ignitions & escapes
              "PredictiveEcology/fireSense_SpreadPredict@development", # predicts raster of spreadProb

              "PredictiveEcology/fireSense@development", # does burning

              "PredictiveEcology/Biomass_borealDataPrep@development",
              "PredictiveEcology/Biomass_speciesData@development",
              "PredictiveEcology/Biomass_regeneration@development",
              "PredictiveEcology/Biomass_core@development"

  ),
  packages = c("PredictiveEcology/reproducible@prepInputsWithTiles (>= 2.1.2.9076)", # (HEAD)", # (HEAD)",
               # "PredictiveEcology/SpaDES.core@box (>= 2.1.8.9002)", # (HEAD)", # needed for the functions in
               # "PredictiveEcology/scfmutils@development", # (HEAD)",
               # "PredictiveEcology/fireSenseUtils@development (>= 0.0.6.9003)", #
               # "PredictiveEcology/SHAPforxgboost (>= 0.1.3.9001)",
               "terra", # "leaflet", "tidyterra",
               "rvest" # needed for prepIgnitionFitData
  ), # for StudyArea visualization below
  times = list(start = 2011, end = 2081),
  options =
    options("~/googledriveAuthentication.R", # can get Google Auth here, if file exists: note: outside project
            repos = unique(c('https://dmlc.r-universe.dev', getOption("repos"))), # needed for xgboost
            reproducible.inputPaths = "~/data", # means I can share data from other projects
            reproducible.prepInputsUrlTiles = "https://drive.google.com/drive/folders/1IfeQ9rZ3-RIQwtcdo2T5Kn51NJJRWeox?usp=drive_link",
            reproducible.useMemoise = TRUE,
            Require.cloneFrom = Sys.getenv("R_LIBS_USER"),
            spades.moduleCodeChecks = FALSE,
            reproducible.memoisePersist = TRUE,
            spades.allowInitDuringSimInit = TRUE),
  params = list(.globals = list(.plots = c("png"),
                                .useCache = c(".inputObjects", "init")),
                fireSense = list(.plots = c("screen", "png"))),
  studyArea =
    terra::as.polygons(terra::ext(c(xmin = 5706900, xmax = 5971300, ymin = 2047900, ymax = 2263800)),
                       crs = "EPSG:3348"),
  rasterToMatch = terra::rast(studyArea, resolution = 250, val = 1),
  .climVars = c("CMD_sm", "CMD_sp"),
  climateVariables = climateData::climateLayers(.climVars, fun = quote(climateData::calcAsIs)),
  climateVariablesForFire = list(ignition = gsub("_", "", .climVars), # This must match a layer in climateVariables (without 'historical_')
                                 # only sm for spread
                                 spread = gsub("_", "", .climVars)) # This must match a layer in climateVariables (without 'historical_')
)
if (TRUE) {
  pkgload::load_all("~/GitHub/reproducible/");
  pkgload::load_all("~/GitHub/SpaDES.core/");
  # pkgload::load_all("~/GitHub/SpaDES.project/");
  # pkgload::load_all("~/GitHub/clusters/");
  pkgload::load_all("~/GitHub/LandR/");
  pkgload::load_all("~/GitHub/climateData/");
  #  pkgload::load_all("~/GitHub/scfmutils/");
  pkgload::load_all("~/GitHub/fireSenseUtils/");
}
# pkgload::load_all("~/GitHub/SpaDES.core/")
# options(
#   spades.debugModule = c("fireSense_dataPrepFit"), # "fireSense_IgnitionFit", "fireSense_SpreadFit")
#   spades.evalPostEvent = quote(print(.robustDigest(sim$climateVariablesForFire))))

outSim <- SpaDES.core::simInitAndSpades2(inSim)
