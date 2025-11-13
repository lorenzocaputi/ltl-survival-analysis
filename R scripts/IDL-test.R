idl_fra = read.csv("/Users/lorenzocaputi/Library/CloudStorage/OneDrive-UniversitàCommercialeLuigiBocconi/BEMACS/STATS/project/data/idl_fra_death_105.csv" ,sep=";")
idl = read.csv("/Users/lorenzocaputi/Library/CloudStorage/OneDrive-UniversitàCommercialeLuigiBocconi/BEMACS/STATS/project/data/idl_complete_death_105.csv", sep=";")
mean(idl$AGEYEARS)
median(idl$AGEYEARS)
mean(idl$AGEDAYS)/365.25
max(idl$AGEYEARS)
sum(idl$VALIDATION=="YES")/length(data$VALIDATION)

# USEFUL PLOTS
barplot(prop.table(table(data$AGEYEARS)), xlab="age of death", ylab="percentage", main = "relative frequency of age at death", col = "red") # probability of dying exponentially increases as you get older
barplot(prop.table(table(idl$BIRTH_YEAR)), xlab="birth year", ylab = "percentage", main = "percentage of (semi)supercentenarians per year", col="red") # number of people reaching 105 years of age is increasing a lot
# but it decreases a lot in the last years due to interval censoring

# Kaplan-Meier method to estimate the hazard

# I need to estimate the fraction of people still alive for every year

# and the number of people who died in that year
h = c()

for (i in 105:115) {
  d_t = sum(idl$AGEYEARS==i & idl$VALIDATION=="YES")
  r_t = sum(idl$AGEYEARS>=i & idl$VALIDATION=="YES")
  h = c(h, d_t/r_t)
}
plot(105:115, h, type="l", ylab = "hazard", xlab="age at death", main = "KM hazard validated", col="red")

surviving = c()
for (i in 105:122) {
  alive = sum(idl$AGEYEARS>=i & idl$VALIDATION=="YES")
  all = length(idl$AGEYEARS[idl$VALIDATION=="YES"])
  surviving = c(surviving, alive / all)
  
}
plot(105:122, surviving, type="l", xlab="age of death", ylab = "portion surviving", main="KM survival function", col="red")

sum(idl$AGEYEARS==105 & idl$VALIDATION=="YES")
sum(idl$AGEYEARS==105)
sum(idl$AGEYEARS>=105 & idl$VALIDATION == "YES")

##############
# DISTRIBUTIONS

# generalized Pareto distribution (gpd)






