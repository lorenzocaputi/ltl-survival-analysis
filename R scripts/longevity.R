library(longevity)
ewsim
fit1 = fit_elife(arguments = ewsim, export = TRUE, family = "exp")
plot(fit1)
summary(fit1)

?rexp

fit_idl = fit_elife(time = idl$AGEYEARS-105,arguments = idl, export = TRUE, family="exp")

# barplot of relative frequency of age at death with fitted exponential
barplot(prop.table(table(data$AGEYEARS)), xlab="age of death", ylab="percentage", main = "relative frequency of age at death", col = "red", ylim = c(0,1)) # probability of dying exponentially increases as you get older
lines((dexp(0:17, 1.2)), type="l", col="blue")

##########

# PARAMETERS OF THE PAPER
s = 1.34
n = 2974
nlog= 18717
n = 32473

# density of the record age
drecord = function(x, s, n) {
  x = x - 110
  dens = n*exp(-x/s)*(1-exp(-x/s))^(n-1)/s
  return (dens)
}
# ex
drecord(125, s, n)


# distribution function of the record age
precord <- function(x, s, n, RIGHT_TAIL=FALSE) {
  x = x-110
  distr = (1 - exp(-x / s))^n
  if (RIGHT_TAIL) {
      distr = 1 - distr
  }
  return(distr)
}
# ex
precord(119, s, n)


# quantile function of the record age
qrecord = function(p, s, n) {
  # condition: precord(x, s, n) == p
  # so:
  to_solve = function(x) {
    return(precord(x, s, n) - p)
  }
  root = uniroot(to_solve, c(110, 160))$root
  return(root)
}
# ex
qrecord(0.95, s, n)


# probability of the new world record in age (>12.45)
1 - precord(122.45, s, n)

# how many supercentenarians there should be in order for us to be almost sure
# that the record will be beaten?

# find the number of supercentenarians such that qrecord(p, s, n) == record
# so the probability of beating a specific record with a given confidence
n_best = function(conf, s, record) {
  conf = 1 - conf
  to_solve = function(n) {
    return(qrecord(conf, s, n) - record)
  }
  root = uniroot(to_solve, c(1, 100000))$root
  return(root)
  
}

n_best(0.95, s, 122.45)


######## FIND THE PARAMETERS FOR OUR ANALYSIS

# FIT AN EXPONENTIAL MODEL

idl = read.csv("/Users/lorenzocaputi/Library/CloudStorage/OneDrive-UniversitàCommercialeLuigiBocconi/BEMACS/2 SEMESTRE/STATS/project/data/idl_complete_death_105.csv", sep=";")
head(idl)

# define d: yearborn + 110 <= b and 1980 <= yeardeath <= 2000

# subset the dataset (only 110+ dead between 1980 and 2000)
b = 1980; e = 2000
idl_s = idl_s[(idl_s$AGEYEARS>=110) & (idl_s$DEATH_YEAR < e) & (idl_s$DEATH_YEAR >= b),]

# define variables
t = idl_s$BIRTH_YEAR + 110
x = idl_s$AGEYEARS-110

# divide into two groups
c1 = (t <= b) # reach 110 before 1980
c2 = (t > b) # reach 110 after 1980

# compute the NLL
s = 0.902
l = dexp(x, s) * (1/ (pexp(e-t,s) - pexp(b-t,s)))^c1 * (1 / pexp(e-t,s))^c2
nll = -sum(log(likelihood))
?pexp

# plot the NLL
nll = function(s) {
  l = dexp(x, s) * (1/ (pexp(e-t,s) - pexp(b-t,s)))^c1 * (1 / pexp(e-t,s))^c2
  nll = -sum(log(likelihood))
  return(nll)
}
?sapply
res = sapply(s, nll)
plot(s, res, type="l")


##### TRY WITH FIT_ELIFE

b = 1980; e = 2000
idl_s = idl_s[(idl_s$AGEYEARS>=110) & (idl_s$DEATH_YEAR < e) & (idl_s$DEATH_YEAR >= b),]

fit = fit_elife(time=idl_s$AGEYEARS-110, ltrunc = pmax(0,1980-t), rtrunc = e-t)





