# MAX LIKELIHOOD FITS
library(maxLik)

# normal distribution

x = rnorm(10000)

lik = function(par) {
  mu = par[1]
  s = par[2]
  lik_value = dnorm(x, mean=mu, sd=s, log=TRUE)
  sum(lik_value)
}

ml = maxLik(lik, start=c(2,3))

# exponential distribution

x = rexp(10000, 1.34)

llk_exp = function(par) {
  b = par[1]
  llk_value = dexp(x, rate=b, log = TRUE)
  sum(llk_value)
}

ml = maxLik(llk_exp, start=c(5))


# FIT AN EXPONENTIAL TO EXCESS LIFETIME OF IDL (above 105)

x = idl_s$AGEYEARS-110
x = idl$AGEYEARS-105
ml = maxLik(llk_exp, start=(1))

# plot the data and the exp

barplot(prop.table(table(idl_s$AGEYEARS)), ylim = 0:1)
lines(1 - (pexp(1:17, ml$estimate)), type="o", col="blue")


# FIT THE EXPONENTIAL CONSIDERING TRUNCATION

# look at IDL data only between 1980 and 1999

#1. subset the dataset
c1 = 1980; c2 = 2010
idl_s = idl[(idl$AGEYEARS>=110) & (idl$DEATH_YEAR < c2) & (idl$DEATH_YEAR >= c1),]

#2. define the variables
t = idl_s$AGEYEARS - 110
x = idl_s$BIRTH_YEAR + 110
C1 = pmax(0, c1 - x)
C2 = c2 - x

#3. likelihood functions

# EXP
llk_exp_trun = function(par) {
  b = par[1]
  llk_value = log((pexp(t + 1, rate=b) - pexp(t, rate=b)) / (pexp(C2, rate=b) - pexp(C1, rate=b)))
  sum(llk_value)
}

# GP
llk_gp_trun = function(par) {
  g = par[1]
  s = par[2]
  llk = log((pgpd(t + 1, shape=g, scale=s) - pgpd(t, shape=g, scale=s)) / (pgpd(C2, shape=g, scale=s) - pgpd(C1, shape=g, scale=s)))
  sum(llk)
}

#4. ml estimation

ml_exp = maxLik(llk_exp_trun, start=c(1)) #EXP
ml_gp = maxLik(llk_gp_trun, start=c(1, 1)) #GP


#5. plot

barplot(prop.table(table(idl_s$AGEYEARS)), ylim = 0:1)
lines((pexp(1:17, ml_exp$estimate) - pexp(0:16, ml_exp$estimate)), type="o", col="blue")
lines((pgpd(1:17, shape=ml_gp$estimate[1], scale=ml_gp$estimate[2]) - pgpd(0:16, shape=ml_gp$estimate[1], scale=ml_gp$estimate[2])), type="o", col="red")


# this analysis allows us to conclude that the Exponential is good enough (no need for Pareto)
# actually, I should do the hypothesis testing with the likelihood ratio test to confirm this

#################

# LIKELIHOOD RATIO TEST

# EXP
lik_exp_trun = function(par) {
  b = par[1]
  lik = (pexp(t + 1, rate=b) - pexp(t, rate=b)) / (pexp(C2, rate=b) - pexp(C1, rate=b))
  sum(lik)
}

# GP
lik_gp_trun = function(par) {
  g = par[1]
  s = par[2]
  lik = (pgpd(t + 1, shape=g, scale=s) - pgpd(t, shape=g, scale=s)) / (pgpd(C2, shape=g, scale=s) - pgpd(C1, shape=g, scale=s))
  sum(lik)
}

# likelihood ratio
ratio = lik_gp_trun(ml$estimate) / lik_exp_trun(c(ml_exp$estimate))

# the lambda which follows the chi squared distribution
lambda = -2 * log(ratio)

# the p-value: probability that such ratio is higher than the one observed (so that GP is even better relatively to exp)
p_value <- pchisq(lambda, 1, lower.tail = FALSE)

# since the p-value is higher (much higher) than 0.05 --> I cannot reject the NULL 
# HYPOTHESIS, thus I conclude that the models fit equally well
                 