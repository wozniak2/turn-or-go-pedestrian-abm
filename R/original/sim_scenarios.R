Sys.setenv(JAVA_HOME='C:/Program Files/Java/jre1.8.0_271')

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


parameter.values <- list(
  'num-agen'  = list(min = 10, max = 100, random.function="qunif")
)
parameter.names <- names(parameter.values)


num.agents <- 5
no.repeated.sim <- 1
ticks <- 300

# an empty list to save the simulation results
criteria <- NULL
dfc <- NULL
NLCommand("set", "num-agen", num.agents)
# repeated simulations 
for (i in 1:no.repeated.sim)
{
  # create a random-seed for NetLogo from R, based on min/max of NetLogo's random seed
  
  NLCommand("random-seed",runif(1,-2147483648,2147483647))    
  NLCommand("setup")

  criteria <- NLDoReport(ticks, "go", c("head", "visited-patches", "reached-destination", "mean-speed"), as.data.frame=T, 
                         df.col.names=c("heading","visits", "reached", "speed") )
  
  dfc <- rbind(dfc, criteria)
  NLCommand("ca")
  
}



scenario.1.25 <- data.frame(dfc$heading, dfc$visits, dfc$reached, dfc$speed)
scenario.1.50 <- data.frame(dfc$heading, dfc$visits, dfc$reached, dfc$speed)

scenario.2.25 <- data.frame(dfc$heading, dfc$visits, dfc$reached, dfc$speed)
scenario.2.50 <- data.frame(dfc$heading, dfc$visits, dfc$reached, dfc$speed)

scenario.3.25 <- data.frame(dfc$heading, dfc$visits, dfc$reached, dfc$speed)
scenario.3.50 <- data.frame(dfc$heading, dfc$visits, dfc$reached, dfc$speed)


mean(scenario.1.25$dfc.speed)
mean(scenario.1.50$dfc.speed)
mean(scenario.2.25$dfc.speed)
mean(scenario.2.50$dfc.speed)
mean(scenario.3.25$dfc.speed)
mean(scenario.3.50$dfc.speed)


sd(scenario.1.25$dfc.heading)
sd(scenario.1.50$dfc.heading)
sd(scenario.2.25$dfc.heading)
sd(scenario.2.50$dfc.heading)
sd(scenario.3.25$dfc.heading)
sd(scenario.3.50$dfc.heading)


mean(subset(scenario.1.25$dfc.reached, scenario.1.25$dfc.reached > 0.12))
mean(subset(scenario.1.50$dfc.reached, scenario.1.50$dfc.reached > 0.12))
mean(subset(scenario.2.25$dfc.reached, scenario.2.25$dfc.reached > 0.12))
mean(subset(scenario.2.50$dfc.reached, scenario.2.50$dfc.reached > 0.08))
mean(subset(scenario.3.25$dfc.reached, scenario.3.25$dfc.reached > 0.25))
mean(subset(scenario.3.50$dfc.reached, scenario.3.50$dfc.reached > 0.20))


mean(subset(scenario.1.25$dfc.visits, scenario.1.25$dfc.visits > 1500))
mean(subset(scenario.1.50$dfc.visits, scenario.1.50$dfc.visits > 1500))

mean(subset(scenario.2.25$dfc.visits, scenario.2.25$dfc.visits > 1500))
mean(subset(scenario.2.50$dfc.visits, scenario.2.50$dfc.visits > 1500))
mean(subset(scenario.3.25$dfc.visits, scenario.3.25$dfc.visits > 1500))
mean(subset(scenario.3.50$dfc.visits, scenario.3.50$dfc.visits > 1500))

dev.off()
par(mar=c(2,4,2,2), mfcol=c(4,2)) 

plot(scenario.1.25$dfc.heading[1:300], type="l", lwd=1.5, xlab="", ylab="", main="Incoherence")
lines(scenario.2.25$dfc.heading[1:300], col="red", lwd=1.5)
lines(scenario.3.25$dfc.heading[1:300], col="green", lwd=1.5)
#legend("bottom", legend=c("30 agents", "20 agents", "10 agents"), col=c("black", "red", "green"), lty=1, lwd=2 )

plot(scenario.1.25$dfc.visits[1:300], type="l", lwd=1.5, xlab="", ylab="", ylim=c(0, 2000), main="Coverage")
lines(scenario.2.25$dfc.visits[1:300], col="red", lwd=1.5)
lines(scenario.3.25$dfc.visits[1:300], col="green", lwd=1.5)

plot(scenario.1.25$dfc.speed[1:300], type="l", lwd=1.5, xlab="", ylab="", main="Pace")
lines(scenario.2.25$dfc.speed[1:300], col="red", lwd=1.5)
lines(scenario.3.25$dfc.speed[1:300], col="green", lwd=1.5)
#legend("topleft", legend=c("scenario 1", "scenario2", "scenario3"), col=c("black", "red", "green"), lty=1, lwd=2 )

plot(scenario.1.25$dfc.reached[301:600], type="l", lwd=1.5, xlab="", ylab="", ylim=c(0,0.35), main="Completion")
lines(scenario.2.25$dfc.reached[301:600], col="red", lwd=1.5)
lines(scenario.3.25$dfc.reached[301:600], col="green", lwd=1.5)
legend("topleft", legend=c("scenario 1 - 25 agents", "scenario 2 - 25 agents", "scenario 3 - 25 agents"), col=c("black", "red", "green"), lty=1, lwd=2 )
###############################################################################################################################

plot(scenario.1.50$dfc.heading[1:300], type="l", lwd=1.5, xlab="", ylab="", ylim=c(0,200), main="Incoherence")
lines(scenario.2.50$dfc.heading[1:300], col="red", lwd=1.5)
lines(scenario.3.50$dfc.heading[1:300], col="green", lwd=1.5)
#legend("bottom", legend=c("30 agents", "20 agents", "10 agents"), col=c("black", "red", "green"), lty=1, lwd=2 )

plot(scenario.1.50$dfc.visits[1:300], type="l", lwd=1.5, xlab="", ylab="", ylim=c(0, 2800), main="Coverage")
lines(scenario.2.50$dfc.visits[1:300], col="red", lwd=1.5)
lines(scenario.3.50$dfc.visits[1:300], col="green", lwd=1.5)

plot(scenario.1.50$dfc.speed[1:300], type="l", lwd=1.5, xlab="", ylab="", main="Pace")
lines(scenario.2.50$dfc.speed[1:300], col="red", lwd=1.5)
lines(scenario.3.50$dfc.speed[1:300], col="green", lwd=1.5)
#legend("topleft", legend=c("scenario 1", "scenario2", "scenario3"), col=c("black", "red", "green"), lty=1, lwd=2 )

plot(scenario.1.50$dfc.reached[901:1200], type="l", lwd=1.5, xlab="", ylab="", ylim=c(0,0.30), main="Completion")
lines(scenario.2.50$dfc.reached[901:1200], col="red", lwd=1.5)
lines(scenario.3.50$dfc.reached[901:1200], col="green", lwd=1.5)
legend("topleft", legend=c("scenario 1 - 50 agents", "scenario 2 - 50 agents", "scenario 3 - 50agents"), col=c("black", "red", "green"), lty=1, lwd=2 )


