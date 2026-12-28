# Rebuild each comparison from the cleaned rows without SQL.
d <- read.delim("us.tsv",quote="",fileEncoding="UTF-8")
v <- read.csv("campus.csv",na.strings="")
keys <- unique(v[c("Focus","Base","Band")])
stopifnot(nrow(keys)==72)
check <- function(a,b) stopifnot(length(a)==length(b),all(abs(a-b)<1e-6))
for(i in seq_len(nrow(keys))) {
  k <- keys[i,]
  a <- subset(d,Edition==k$Base)
  f <- k$Focus
  size <- a$Students[a$School==f]
  a <- a[abs(a$Students/size-1)<=k$Band/100+1e-10,]
  b <- merge(a,subset(d,Edition==2026),by="School")
  z <- subset(v,Focus==f & Base==k$Base & Band==k$Band)
  m <- subset(z,View=="Comparison")
  stopifnot(setequal(b$School,m$School),nrow(b)==nrow(m))
  m <- m[match(b$School,m$School),]
  g <- 100*(b$Students.y/b$Students.x-1)
  s <- b$Ratio.y-b$Ratio.x
  j <- b$School==f
  check(m$Growth,g)
  check(m$Shift,s)
  check(m$Position,rank(-g,ties.method="min"))
  p <- subset(z,View=="Summary" & Grouping=="Peer median")
  check(p$Growth,median(g[!j]))
  check(p$Shift,median(s[!j]))
  check(p$IntlChange,median((b$Intl.y-b$Intl.x)[!j]))
  check(sum(z$IntlAdded[z$View=="Mix"]),b$Students.y[j]-size)
  for(y in k$Base:2026) {
    u <- merge(b[!j,c("School","Students.x")],subset(d,Edition==y),by="School")
    t <- subset(z,View=="Trend" & Edition==y & Grouping=="Peer median")
    check(t$CountPeers,nrow(u))
    check(t$Growth,median(100*(u$Students/u$Students.x-1)))
  }
  if(f=="Northeastern University, US" && k$Base==2020 && k$Band==20) {
    print(c(eligible=nrow(a)-1,matched=nrow(b)-1))
    print(b$School[g>g[j]])
  }
}
cat("Verified",nrow(keys),"scenarios\n")
