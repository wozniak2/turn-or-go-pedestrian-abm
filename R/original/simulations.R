library(RNetLogo)
library(ggmap)
library(ggplot2)
library(ggmapstyles)
require(rgdal)
nl.path     <- "C:/Program Files/NetLogo 6.0.4/app"
model.path  <- "model/sim32rev2.nlogo"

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
    
    NLCommand("random-seed",runif(1,-2147483648,2147483647))    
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
write.csv(dfa, "dfa.csv")


# take starting point coordinates
start <- data.frame(dfa$lon[1], dfa$lat[1])
colnames(start) <- c("lon", "lat")


# convert to spatial points destination coordinates
targetx <- NLReport("destx")
targety <- NLReport("desty")
tar <- data.frame(lon=targetx, lat=targety)

# download the map
register_google(key = Sys.getenv("GOOGLE_MAPS_API_KEY"))
map1 <- get_googlemap(center = c(lon = 16.935059, lat = 52.431700), zoom=18, maptype = "hybrid",
                      style=c(feature = "all", element="labels",visibility="off"))

# nightvision map
map3 <- get_snazzymap(center = c(lon = 16.935059, lat = 52.431700), zoom=18, mapRef = "https://snazzymaps.com/style/138643/black-london",
                      maptype = "terrain")



####
####
hgA <- hist(dfa$lat, plot = FALSE)
hgB <- hist(dfb$lat, plot = FALSE)
hgA.dens <- density(dfa$lon)
hgB.dens <- density(dfb$lon)
hgC.dens <- density(dfc$lon)
black <- rgb(0,0,0,0.2)
red <- rgb(1,0,0,0.1)
green <- rgb(0,1,0,0.1)

####
####
par(mfrow=c(1,2))
par(mar=c(4,4,1,1))
plot(dfb$lon, dfb$lat, pch=1, cex=0.5, col="green", xlab="lon", ylab="lat", main = 'trajectories', cex.main = 1)
points(dfa$lon, dfa$lat, pch=1, cex=0.2, col="black")
points(dfc$lon, dfc$lat, pch =1, cex=0.2, col="red")
points(start$lon, start$lat, pch=17, cex = 2, col="darkviolet")
points(tar$lon, tar$lat, pch=17, cex = 2, col="darkgoldenrod1")
legend("topleft", legend=c("Scenario 1", "Scenario 2", "Scenario 3", "Start", "Destination"), 
       pch=c(16,16,16,17,17), col=c("black", "red", "green", "darkviolet","darkgoldenrod1"), cex = 0.9, bty = 'n')

####
####
plot(hgC.dens, xlab = 'lon', main = "density", cex.main = 1,
     panel.first = grid())
polygon(hgA.dens, density = -1, col = black)
polygon(hgB.dens, density = -1, col = green)
polygon(hgC.dens, density = -1, col = red)
legend("topleft", legend=c("Scenario 1", "Scenario 2", "Scenario 3"), fill = c(black, red, green), bty = 'n',
       border = NA)



########
############## PLOTS FOR 50 agents

plot1 <- ggmap(map1) + geom_point(aes(x = lon, y = lat), size=0.8, col = "yellow", alpha=0.2, data = dfa) + 
  geom_point(aes(x= start$lon[1], y=start$lat[1]), shape=19,col="blue", size=4) + 
  geom_point(aes(x= tar$lon, y=tar$lat), shape=19, col="green", size=4)

# remove the first few steps from data frame
dfb <- dfa[-c(5500:6250),]

plot4 <- ggmap(map3) + 
  stat_density2d(aes(x = lon, y = lat, fill = ..level..), show.legend = FALSE, size = 0.1, bins = 4, data = dfa, alpha=0.4, n=300, contour=T, geom = "polygon" ) + 
  scale_fill_gradient(low = "grey", high = "red") + 
  geom_point(aes(x= tar$lon, y=tar$lat), col="green", size=4) + 
  geom_point(aes(x= start$lon[1], y=start$lat[1]), col="blue", size=4)
NL########
########### PLOTS FOR 20 agents
plot3 <- ggmap(map1) + geom_point(aes(x = lon, y = lat, col=agent), size=0.8, col="yellow", alpha=0.3, data = dfb) + geom_point(aes(x= dfa$lon[1], y=dfa$lat[1]), col="blue", size=4) + 
  geom_point(aes(x= tar$lon, y=tar$lat), col="green", size=4)




plot3 <- plot3 + geom_polygon(data=constr, aes(x = long, y = lat, group = group), alpha=0.8, fill="black") +
  theme(legend.position = "none")  
plot4 <- plot4 + geom_polygon(data=constr, aes(x = long, y = lat, group = group), alpha=0.6, fill="orange") +
  theme(legend.position = "none")  
################################
#################################
plot5 <- ggmap(map1) + geom_point(aes(x = lon, y = lat, col=agent), size=0.8, col="yellow", alpha=0.2, data = dfa) + geom_point(aes(x= start$lon[1], y=start$lat[1]), col="blue", size=4) + 
  geom_point(aes(x= tar$lon, y=tar$lat), col="green", size=4)
plot5

plot6 <- ggmap(map3) + 
  stat_density2d(aes(x = lon, y = lat, fill = ..level..), show.legend = FALSE, size = 0.1, bins = 4, data = dfa, alpha=0.4, n=300, contour=T, geom = "polygon" ) + 
  scale_fill_gradient(low = "grey", high = "red") + 
  geom_point(aes(x= tar$lon, y=tar$lat), col="green", size=4) + geom_point(aes(x= start$lon[1], y=start$lat[1]), col="blue", size=4)


plot5 <- plot5 + geom_polygon(data=constr, aes(x = long, y = lat, group = group), alpha=0.6, fill="black") +
  theme(legend.position = "none")
plot6 <- plot6 + geom_polygon(data=constr, aes(x = long, y = lat, group = group), alpha=0.3, fill="orange") +
  theme(legend.position = "none")
plot6
require(gridExtra)
grid.arrange(plot1, plot4, ncol=2)

# frequency plot
ggmap(map1) + geom_point(aes(x = lng, y = lat, color = freq), alpha=0.5, shape=1, data = counts) + 
  scale_colour_gradient(low = "grey", high = "red", name=NULL)

plot2


###############################################################
# create data frame and count the frequencies for given coordinates
library(plyr)
dfc <- data.frame(x=dfa$lon, y=dfa$lat)
counts <- ddply(dfc, .(x,y), nrow)
colnames(counts) <- c("lng", "lat", "freq")
counts <- subset(counts, counts$freq<30)

df <- unique(pdfa, by=c("agent", "time"))



