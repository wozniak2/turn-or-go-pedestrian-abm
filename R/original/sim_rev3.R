library(RNetLogo)
library(ggmap)
library(ggplot2)
library(ggmapstyles)
require(rgdal)
nl.path     <- "C:/Program Files/NetLogo 6.0.4/app"
model.path  <- "model/sim32rev3.nlogo"

# initialize NetLogo
NLStart(nl.path, gui=TRUE, nl.jarname="netlogo-6.0.4.jar")
NLLoadModel(model.path)


num.agents <- 25
no.repeated.sim <- 1
options(digits = 15) 
# an empty list to save the simulation results
df <- NULL
dfa <-NULL

NLCommand("set", "num-agen", num.agents)
# repeated simulations 
for (i in 1:no.repeated.sim)
{
  # create a random-seed for NetLogo from R, based on min/max of NetLogo's random seed
  
  NLCommand("setup")
  
  df <- NLDoReport(1, "repeat 300 [go]", "coordxy")
  
  
  NLCommand("ca")
  
}

lon <- NULL
lat <- NULL
dta <- NULL
dfa <- NULL


for (x in 1:num.agents) {
  
  temp <- df[[1]][[x]]
  
  for (i in 1:300) {
    
    lon[i] <- unlist(temp[[i]][[1]])
    lat[i] <- unlist(temp[[i]][[3]])
    
    
  }
  
  dta <- data.frame(lon=lon, lat=lat)
  
  dfa <- rbind(dfa, dta)
}
setwd("model/dane/")
write.csv(dfa, "dfb.csv")
