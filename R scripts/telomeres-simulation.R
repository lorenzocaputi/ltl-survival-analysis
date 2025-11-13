pop_size = 10000
#1. normal distribution of LTL at birth
ltl_birth = rnorm(pop_size, mean=9.50, sd=0.7)

#2. estimate the yearly rate with a gamma 
yearly_rate = rgamma(pop_size, shape=0.4, scale=75) / 1000

#3. each year, decrease the yearly rate from the birth LTL
year_change = function(ltl, rate) {
  yearly_rate = rgamma(pop_size, shape=0.4, scale=75) / 1000
  new_ltl = ltl - yearly_rate
  return(new_ltl)
}
year_change_const = function(ltl, rate) {
  yearly_rate = 30 / 1000
  new_ltl = ltl - yearly_rate
  return(new_ltl)
}

# SIMULATION

# apply for 100 years
surviving = c()
end_age = 350
results = c(ltl_birth)
for (i in 1:end_age) {
  results <- year_change_const(results)
  add = sum(results>5)
  surviving = c(surviving, add)
}

plot(surviving/pop_size, type="l")
plot(-log(surviving/pop_size), type="l")

