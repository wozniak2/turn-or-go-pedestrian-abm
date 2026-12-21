library(plm)
library(ggmap)
library(ggplot2)
library(ggmapstyles)

setwd("model/dane/")

require(rgdal)
sp <- readOGR(".","bui")
foot <- readOGR(".","foot")
internal <- readOGR(".", "int")
constr <- readOGR(".", "constr2")


wilda <- readOGR(".","ww")
wilda.foot <- readOGR(".","wwf")

#sp <- fortify(sp)
#sp <- spTransform(sp, CRS("+proj=longlat +init=epsg:3857"))



# register in GoogleMaps with API
register_google(key = Sys.getenv("GOOGLE_MAPS_API_KEY"))

# download the map
map1 <- get_googlemap(center = c(lon = 16.935059, lat = 52.431700), zoom=18, maptype = "hybrid",
                      style=c(feature = "all", element="labels",visibility="off"))

map2 <- get_googlemap(center = c(lon = 16.9229605, lat = 52.3920633), zoom=17, maptype = "hybrid",
                      style=c(feature = "all", element="labels",visibility="off"))

ggmap(map2)

p1 <- ggmap(map1, show.legend = FALSE)  + 
  geom_path(data=foot,  aes(x = long, y = lat, group = group, alpha=0.3), col="black", size=2.5) + 
  geom_polygon(data=internal, aes(x = long, y = lat, group = group, alpha=0.3), fill="grey") +
  geom_polygon(data=sp, aes(x = long, y = lat, group = group, alpha=0.3), fill="red") +
  theme(legend.position = "none")  
#  ggtitle("Winogrady")
p1

p2 <- ggmap(map2, show.legend = FALSE) + geom_polygon(data=wilda, aes(x = long, y = lat, group = group, alpha=0.5), fill="yellow") + 
  geom_path(data=wilda.foot,  aes(x = long, y = lat, group = group, alpha=0.5), col="green", size=1.2) + theme(legend.position = "none") + ggtitle("Wilda")

p1
require(gridExtra)
grid.arrange(p1, p2, nrow = 1)



ggplot() + geom_polygon(data=sp, aes(x = long, y = lat, group = group)) + geom_line(data=foot,  aes(x = long, y = lat, group = group))
