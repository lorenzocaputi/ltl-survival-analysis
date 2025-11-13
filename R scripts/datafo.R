library(readxl)
datafo = read_excel("/Users/lorenzocaputi/Library/CloudStorage/OneDrive-UniversitàCommercialeLuigiBocconi/BEMACS/2 SEMESTRE/STATS/project/data/LTL-diabetes-dataset.xlsx")
ltl = datafo$ltl
age = datafo$`Age (ANNI)`


# ------ ASSOCIATION BETWEEN LTL AND AGE

#1. ALL DATASET

# linear regression
model = lm(ltl ~ age)
summary(model)

# plot ltl and age
plot(age, ltl, main="ltl VS age (full dataset)")
abline(model, col="red")


# AFTER AGE n

n = 76
ltl_n = ltl[age>=n]
age_n = age[age>=n]

# linear regression
model_n = lm(ltl_n ~ age_n)
summary(model_n)

# plot
plot(age_n, ltl_n, main = "ltl vs age (76 years or older)")
abline(model_n, col="red")


#2. ONLY GOOD HEALTH

ltl_gh = ltl[datafo$T2DM==0]
age_gh = age[datafo$T2DM==0]

# linear regression
model_gh = lm(ltl_gh ~ age_gh)
summary(model_gh)
plot(age_gh, ltl_gh, main = "ltl vs age (no diabetes, all ages)")
abline(model_gh, col="red")

# ONLY GOOD HEALTH AFTER AGE n

n = 76
ltl_ghn = ltl_gh[age_gh>=n]
age_ghn = age_gh[age_gh>=n]

# linear regression
model_ghn = lm(ltl_ghn ~ age_ghn)
summary(model_ghn)

# plot
plot(age_ghn, ltl_ghn, main = "ltl vs age (no diabetes, after age 75)")
abline(model_ghn, col="red")


#3. ONLY DIABETES

ltl_d = ltl[datafo$T2DM==1]
age_d = age[datafo$T2DM==1]

# linear regression
model_d = lm(ltl_d ~ age_d)
summary(model_d)
plot(age_d, ltl_d, main="ltl vs age (diabetes, all ages)")
abline(model_d, col="red")

# ONLY DIABETES AFTER AGE n

n = 76
ltl_dn = ltl_d[age>=n]
age_dn = age_d[age>=n]

# linear regression
model_dn = lm(ltl_dn ~ age_dn)
summary(model_dn)

# plot
plot(age_dn, ltl_dn, main="ltl vs age (diabetes, after age 75)")
abline(model_dn, col="red")













