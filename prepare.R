# R 4.5, base packages. Supply the course CSV as the first argument.
args <- commandArgs(trailingOnly=TRUE)
d <- read.csv(args[1], colClasses="character", encoding="UTF-8", check.names=FALSE)
d <- subset(d,Country=="United States" & as.integer(Year)>=2020)
clean <- data.frame(School=trimws(d$Name),Edition=as.integer(d$Year),
 Students=as.integer(gsub(",","",d[["Student Population"]])),
 Ratio=as.numeric(d[["Students to Staff Ratio"]]),
 Intl=as.numeric(sub("%","",d[["International Students"]])))
stopifnot(nrow(clean)==1227, !anyDuplicated(clean[1:2]), !anyNA(clean), all(clean$Students>0),
 all(clean$Ratio>0),all(clean$Intl>=0 & clean$Intl<=100))
write.table(clean,"us.tsv",sep="\t",quote=FALSE,row.names=FALSE,fileEncoding="UTF-8")
